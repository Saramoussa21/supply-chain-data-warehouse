-- ============================================
-- Task 5: Distribution of shipment values for each product category
-- ============================================

SELECT 
    p.category,
    COUNT(s.shipment_id) AS number_of_shipments,
    SUM(s.shipment_value) AS total_shipment_value,
    AVG(s.shipment_value) AS avg_shipment_value,
    MIN(s.shipment_value) AS min_shipment_value,
    MAX(s.shipment_value) AS max_shipment_value,
    CASE 
        WHEN AVG(s.shipment_value) < 1000 THEN 'Low Value'
        WHEN AVG(s.shipment_value) < 5000 THEN 'Medium Value'
        ELSE 'High Value'
    END AS value_category
FROM 
    Products p
JOIN 
    Shipments s ON p.product_id = s.product_id
GROUP BY 
    p.category
ORDER BY 
    total_shipment_value DESC;