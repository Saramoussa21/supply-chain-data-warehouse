-- ============================================
-- Advanced Task 2: Consolidated summary view of shipment and product performance
-- Including total quantities, average shipping times, and shipment patterns
-- ============================================

CREATE OR REPLACE VIEW shipment_performance_summary AS
SELECT 
    p.product_name,
    p.category,
    w.warehouse_name,
    w.location,
    
    -- Total quantities
    COUNT(s.shipment_id) AS total_shipments,
    SUM(s.quantity) AS total_quantity_shipped,
    AVG(s.quantity) AS avg_quantity_per_shipment,
    
    -- Average shipping times
    AVG(s.shipping_time_days) AS avg_shipping_time_days,
    MIN(s.shipping_time_days) AS min_shipping_time,
    MAX(s.shipping_time_days) AS max_shipping_time,
    
    -- Shipment patterns
    COUNT(CASE WHEN s.status = 'delivered' THEN 1 END) AS delivered_shipments,
    COUNT(CASE WHEN s.status = 'in_transit' THEN 1 END) AS in_transit_shipments,
    COUNT(CASE WHEN s.status = 'shipped' THEN 1 END) AS shipped_shipments,
    
    -- Performance metrics
    ROUND(
        COUNT(CASE WHEN s.status = 'delivered' THEN 1 END) * 100.0 / 
        NULLIF(COUNT(s.shipment_id), 0), 
        2
    ) AS delivery_success_rate_pct,
    
    -- Value metrics
    SUM(s.shipment_value) AS total_shipment_value,
    AVG(s.shipment_value) AS avg_shipment_value,
    
    -- Time patterns
    DATE_TRUNC('month', MIN(s.shipment_date)) AS first_shipment_month,
    DATE_TRUNC('month', MAX(s.shipment_date)) AS last_shipment_month
    
FROM 
    Products p
JOIN 
    Shipments s ON p.product_id = s.product_id
JOIN 
    Warehouses w ON s.warehouse_id = w.warehouse_id
GROUP BY 
    p.product_id, p.product_name, p.category, 
    w.warehouse_id, w.warehouse_name, w.location
ORDER BY 
    total_shipment_value DESC;

-- Query the view
-- SELECT * FROM shipment_performance_summary 
-- WHERE category = 'Electronics' 
-- ORDER BY avg_shipping_time_days ASC;