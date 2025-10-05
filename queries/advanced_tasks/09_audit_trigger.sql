-- ============================================
-- Advanced Task 4: Trigger for historical tracking
-- Automatically updates historical tracking table when shipment record is modified or deleted
-- ============================================

-- Create trigger function for shipment updates
CREATE OR REPLACE FUNCTION track_shipment_changes()
RETURNS TRIGGER AS $$
BEGIN
    -- Handle UPDATE operations
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO Shipment_History (
            shipment_id,
            action_type,
            old_quantity,
            old_shipment_date,
            old_delivery_date,
            old_status,
            change_date,
            changed_by
        ) VALUES (
            OLD.shipment_id,
            'UPDATE',
            OLD.quantity,
            OLD.shipment_date,
            OLD.delivery_date,
            OLD.status,
            CURRENT_TIMESTAMP,
            COALESCE(current_setting('application_name', true), 'system')
        );
        RETURN NEW;
    END IF;
    
    -- Handle DELETE operations
    IF TG_OP = 'DELETE' THEN
        INSERT INTO Shipment_History (
            shipment_id,
            action_type,
            old_quantity,
            old_shipment_date,
            old_delivery_date,
            old_status,
            change_date,
            changed_by
        ) VALUES (
            OLD.shipment_id,
            'DELETE',
            OLD.quantity,
            OLD.shipment_date,
            OLD.delivery_date,
            OLD.status,
            CURRENT_TIMESTAMP,
            COALESCE(current_setting('application_name', true), 'system')
        );
        RETURN OLD;
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Create the trigger
DROP TRIGGER IF EXISTS shipment_audit_trigger ON Shipments;

CREATE TRIGGER shipment_audit_trigger
    AFTER UPDATE OR DELETE ON Shipments
    FOR EACH ROW
    EXECUTE FUNCTION track_shipment_changes();

-- Test the trigger functionality
-- Example usage:
-- UPDATE Shipments SET status = 'delivered' WHERE shipment_id = 1;
-- DELETE FROM Shipments WHERE shipment_id = 999;

-- Query to view audit trail:
-- SELECT * FROM Shipment_History ORDER BY change_date DESC LIMIT 10;