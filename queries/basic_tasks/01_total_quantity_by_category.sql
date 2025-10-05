-- ============================================
-- Task 1: Total quantity shipped for each product category
-- ============================================

SELECT 
    p.category,
    SUM(s.quantity) AS total_quantity_shipped
FROM 
    Shipments s
JOIN 
    Products p ON s.product_id = p.product_id
GROUP BY 
    p.category
ORDER BY 
    total_quantity_shipped DESC;