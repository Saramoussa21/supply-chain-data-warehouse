-- ============================================
-- Task 3: Total value of shipments for each supplier
-- ============================================

SELECT 
    sup.supplier_name,
    sup.contact_email,
    COUNT(s.shipment_id) AS total_shipments,
    SUM(s.shipment_value) AS total_shipment_value,
    AVG(s.shipment_value) AS avg_shipment_value
FROM 
    Suppliers sup
JOIN 
    Orders o ON sup.supplier_id = o.supplier_id
JOIN 
    Shipments s ON o.order_id = s.order_id
GROUP BY 
    sup.supplier_id, sup.supplier_name, sup.contact_email
ORDER BY 
    total_shipment_value DESC;