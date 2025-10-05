CREATE VIEW vw_shipment_summary AS
SELECT 
    p.category AS product_category,
    SUM(s.quantity) AS total_quantity_shipped,
    AVG(DATEDIFF(s.shipment_date, o.order_date)) AS average_shipping_time,
    SUM(s.quantity * p.price) AS total_value_shipped,
    COUNT(DISTINCT s.supplier_id) AS total_suppliers
FROM 
    Shipments s
JOIN 
    Products p ON s.product_id = p.id
JOIN 
    Orders o ON s.order_id = o.id
GROUP BY 
    p.category;

CREATE VIEW vw_top_products AS
SELECT 
    p.id AS product_id,
    p.name AS product_name,
    SUM(s.quantity) AS total_quantity_shipped
FROM 
    Shipments s
JOIN 
    Products p ON s.product_id = p.id
GROUP BY 
    p.id, p.name
ORDER BY 
    total_quantity_shipped DESC
LIMIT 5;

CREATE VIEW vw_supplier_shipment_values AS
SELECT 
    sup.id AS supplier_id,
    sup.name AS supplier_name,
    SUM(s.quantity * p.price) AS total_value
FROM 
    Shipments s
JOIN 
    Products p ON s.product_id = p.id
JOIN 
    Suppliers sup ON s.supplier_id = sup.id
GROUP BY 
    sup.id, sup.name;