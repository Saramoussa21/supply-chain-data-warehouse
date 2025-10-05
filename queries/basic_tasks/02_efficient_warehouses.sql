-- ============================================
-- Task 2: Warehouses with most efficient shipping processes
-- Based on average shipping times
-- ============================================

SELECT 
    w.warehouse_name,
    w.location,
    COUNT(s.shipment_id) AS total_shipments,
    AVG(s.shipping_time_days) AS avg_shipping_time_days,
    MIN(s.shipping_time_days) AS min_shipping_time,
    MAX(s.shipping_time_days) AS max_shipping_time
FROM 
    Warehouses w
JOIN 
    Shipments s ON w.warehouse_id = s.warehouse_id
WHERE 
    s.shipping_time_days IS NOT NULL
GROUP BY 
    w.warehouse_id, w.warehouse_name, w.location
ORDER BY 
    avg_shipping_time_days ASC;