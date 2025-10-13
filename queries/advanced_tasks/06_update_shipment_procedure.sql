-- ============================================
-- Advanced Task 1: Stored procedure to update shipment records
-- Allows adjustments based on factors like shipping delays
-- ============================================

CREATE OR REPLACE PROCEDURE update_shipment_record(
    p_shipment_id       INTEGER,
    p_new_delivery_date DATE DEFAULT NULL,
    p_new_status        VARCHAR(50) DEFAULT NULL,
    p_delay_reason      TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_old_quantity       INTEGER;
    v_old_ship_date      DATE;
    v_old_delivery_date  DATE;
    v_old_status         VARCHAR(50);
    v_order_id           INTEGER;
    v_product_id         INTEGER;

    v_new_delivery_date  DATE;
    v_new_status         VARCHAR(50);
    v_unit_price         DECIMAL(10,2);
BEGIN
    SELECT s.quantity,
           s.shipment_date,
           s.delivery_date,
           s.status,
           s.order_id,
           s.product_id
    INTO   v_old_quantity,
           v_old_ship_date,
           v_old_delivery_date,
           v_old_status,
           v_order_id,
           v_product_id
    FROM Shipments s
    WHERE s.shipment_id = p_shipment_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE NOTICE 'Shipment ID % not found', p_shipment_id;
        RETURN; 
    END IF;

    SELECT COALESCE(o.unit_price, p.unit_price)
    INTO v_unit_price
    FROM Orders o
    JOIN Products p ON p.product_id = v_product_id
    WHERE o.order_id = v_order_id;

    IF v_unit_price IS NULL THEN
        SELECT unit_price INTO v_unit_price FROM Products WHERE product_id = v_product_id;
    END IF;

    IF v_unit_price IS NULL THEN
        RAISE EXCEPTION 'Unit price not found (order_id %, product_id %)', v_order_id, v_product_id;
    END IF;

    v_new_delivery_date := COALESCE(p_new_delivery_date, v_old_delivery_date);
    v_new_status        := COALESCE(p_new_status, v_old_status);

    IF v_new_delivery_date IS NOT NULL AND v_new_delivery_date < v_old_ship_date THEN
        RAISE EXCEPTION 'New delivery date % cannot be earlier than shipment date %',
                        v_new_delivery_date, v_old_ship_date;
    END IF;

    UPDATE Shipments s
    SET
        delivery_date      = v_new_delivery_date,
        status             = v_new_status,
        shipping_time_days = CASE
                                WHEN v_new_delivery_date IS NOT NULL
                                  THEN GREATEST(1, (v_new_delivery_date - v_old_ship_date)::int)
                                ELSE shipping_time_days
                              END,
        shipment_value     = (v_old_quantity * v_unit_price)::DECIMAL(12,2)
    WHERE s.shipment_id = p_shipment_id;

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
        p_shipment_id,
        'UPDATE',
        v_old_quantity,
        v_old_ship_date,
        v_old_delivery_date,
        v_old_status,
        CURRENT_TIMESTAMP,
        'delay_adjustment: ' || COALESCE(p_delay_reason, 'no reason provided')
    );

    RAISE NOTICE 'Shipment % updated. New delivery_date=%, status=%',
                 p_shipment_id, v_new_delivery_date, v_new_status;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error updating shipment %: %', p_shipment_id, SQLERRM;
END;
$$;
