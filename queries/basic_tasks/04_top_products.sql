-- ============================================
-- Task 4: Top 5 products with highest total shipment quantities
-- ============================================

SELECT 
    p.product_name,
    p.category,
    p.unit_price,
    SUM(s.quantity) AS total_shipment_quantity,
    COUNT(s.shipment_id) AS number_of_shipments,
    AVG(s.quantity) AS avg_quantity_per_shipment
FROM 
    Products p
JOIN 
    Shipments s ON p.product_id = s.product_id
GROUP BY 
    p.product_id, p.product_name, p.category, p.unit_price
ORDER BY 
    total_shipment_quantity DESC
LIMIT 5;