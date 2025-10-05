CREATE TRIGGER trg_update_shipment_history
AFTER UPDATE ON Shipments
FOR EACH ROW
BEGIN
    INSERT INTO ShipmentHistory (shipment_id, product_id, quantity, shipment_date, action)
    VALUES (OLD.id, OLD.product_id, OLD.quantity, OLD.shipment_date, 'UPDATE');
END;

CREATE TRIGGER trg_delete_shipment_history
AFTER DELETE ON Shipments
FOR EACH ROW
BEGIN
    INSERT INTO ShipmentHistory (shipment_id, product_id, quantity, shipment_date, action)
    VALUES (OLD.id, OLD.product_id, OLD.quantity, OLD.shipment_date, 'DELETE');
END;