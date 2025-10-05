-- ============================================
-- Advanced Task 3: Supplier trend analysis
-- Identify suppliers with significant increase or decrease in shipment values
-- compared to the previous year
-- ============================================

WITH yearly_supplier_performance AS (
    SELECT 
        sup.supplier_id,
        sup.supplier_name,
        EXTRACT(YEAR FROM s.shipment_date) AS shipment_year,
        COUNT(s.shipment_id) AS total_shipments,
        SUM(s.shipment_value) AS total_shipment_value,
        AVG(s.shipment_value) AS avg_shipment_value
    FROM 
        Suppliers sup
    JOIN 
        Orders o ON sup.supplier_id = o.supplier_id
    JOIN 
        Shipments s ON o.order_id = s.order_id
    WHERE 
        EXTRACT(YEAR FROM s.shipment_date) IN (2023, 2024)
    GROUP BY 
        sup.supplier_id, sup.supplier_name, EXTRACT(YEAR FROM s.shipment_date)
),
supplier_comparison AS (
    SELECT 
        y2024.supplier_id,
        y2024.supplier_name,
        
        -- 2023 metrics
        COALESCE(y2023.total_shipments, 0) AS shipments_2023,
        COALESCE(y2023.total_shipment_value, 0) AS value_2023,
        
        -- 2024 metrics
        COALESCE(y2024.total_shipments, 0) AS shipments_2024,
        COALESCE(y2024.total_shipment_value, 0) AS value_2024,
        
        -- Calculate changes
        CASE 
            WHEN COALESCE(y2023.total_shipment_value, 0) = 0 THEN NULL
            ELSE ROUND(
                ((y2024.total_shipment_value - COALESCE(y2023.total_shipment_value, 0)) / 
                 COALESCE(y2023.total_shipment_value, 1)) * 100, 
                2
            )
        END AS value_change_percent,
        
        (y2024.total_shipment_value - COALESCE(y2023.total_shipment_value, 0)) AS value_change_absolute
        
    FROM 
        yearly_supplier_performance y2024
    LEFT JOIN 
        yearly_supplier_performance y2023 ON y2024.supplier_id = y2023.supplier_id 
        AND y2023.shipment_year = 2023
    WHERE 
        y2024.shipment_year = 2024
)
SELECT 
    supplier_name,
    value_2023,
    value_2024,
    value_change_absolute,
    value_change_percent,
    shipments_2023,
    shipments_2024,
    (shipments_2024 - shipments_2023) AS shipment_count_change,
    
    -- Classify the trend
    CASE 
        WHEN value_change_percent IS NULL THEN 'New Supplier (2024)'
        WHEN value_change_percent > 50 THEN 'Significant Increase (>50%)'
        WHEN value_change_percent > 20 THEN 'Moderate Increase (20-50%)'
        WHEN value_change_percent > 5 THEN 'Small Increase (5-20%)'
        WHEN value_change_percent > -5 THEN 'Stable (-5% to +5%)'
        WHEN value_change_percent > -20 THEN 'Small Decrease (-5% to -20%)'
        WHEN value_change_percent > -50 THEN 'Moderate Decrease (-20% to -50%)'
        ELSE 'Significant Decrease (>-50%)'
    END AS trend_category
    
FROM 
    supplier_comparison
ORDER BY 
    value_change_percent DESC NULLS LAST;