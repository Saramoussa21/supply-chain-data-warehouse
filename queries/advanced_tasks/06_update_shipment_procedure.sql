-- ============================================
-- Advanced Task 1: Stored procedure to update shipment records
-- Allows adjustments based on factors like shipping delays
-- ============================================

CREATE OR REPLACE FUNCTION update_shipment_record(
    p_shipment_id INTEGER,
    p_new_delivery_date DATE DEFAULT NULL,
    p_new_status VARCHAR(50) DEFAULT NULL,
    p_delay_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    old_delivery_date DATE;
    old_status VARCHAR(50);
    shipment_exists BOOLEAN;
BEGIN
    -- Check if shipment exists
    SELECT delivery_date, status INTO old_delivery_date, old_status
    FROM Shipments 
    WHERE shipment_id = p_shipment_id;
        
    IF NOT FOUND THEN
        RAISE NOTICE 'Shipment ID % not found', p_shipment_id;
        RETURN FALSE;
    END IF;
    
    -- Update shipment record
    UPDATE Shipments 
    SET 
        delivery_date = COALESCE(p_new_delivery_date, delivery_date),
        status = COALESCE(p_new_status, status),
        shipping_time_days = CASE 
            WHEN p_new_delivery_date IS NOT NULL 
            THEN EXTRACT(days FROM p_new_delivery_date - shipment_date)
            ELSE shipping_time_days 
        END
    WHERE shipment_id = p_shipment_id;
    
    -- Log the change in history table
    INSERT INTO Shipment_History (
        shipment_id, 
        action_type, 
        old_delivery_date, 
        old_status,
        change_date,
        changed_by
    ) VALUES (
        p_shipment_id, 
        'UPDATE', 
        old_delivery_date, 
        old_status,
        CURRENT_TIMESTAMP,
        CONCAT('delay_adjustment: ', COALESCE(p_delay_reason, 'no reason provided'))
    );
    
    RAISE NOTICE 'Shipment % updated successfully', p_shipment_id;
    RETURN TRUE;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error updating shipment %: %', p_shipment_id, SQLERRM;
        RETURN FALSE;
END;
$$ LANGUAGE plpgsql;
