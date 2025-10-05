CREATE OR REPLACE PROCEDURE update_shipment_record(
    p_shipment_id INT,
    p_product_id INT,
    p_quantity INT,
    p_shipment_date DATE,
    p_status VARCHAR(50)
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Shipments
    SET 
        product_id = p_product_id,
        quantity = p_quantity,
        shipment_date = p_shipment_date,
        status = p_status
    WHERE shipment_id = p_shipment_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Shipment ID % does not exist', p_shipment_id;
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE adjust_shipment_due_to_delay(
    p_shipment_id INT,
    p_delay_days INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_new_shipment_date DATE;
BEGIN
    SELECT shipment_date INTO v_new_shipment_date
    FROM Shipments
    WHERE shipment_id = p_shipment_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Shipment ID % does not exist', p_shipment_id;
    END IF;

    v_new_shipment_date := v_new_shipment_date + INTERVAL '1 day' * p_delay_days;

    UPDATE Shipments
    SET shipment_date = v_new_shipment_date
    WHERE shipment_id = p_shipment_id;
END;
$$;