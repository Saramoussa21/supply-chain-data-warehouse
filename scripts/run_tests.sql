-- This file contains SQL commands to run tests against the database to validate data integrity and query performance.

-- Test for total quantity shipped for each product category
SELECT category, SUM(quantity) AS total_quantity
FROM Shipments
JOIN Products ON Shipments.product_id = Products.id
GROUP BY category;

-- Test for efficient warehouses based on average shipping times
SELECT warehouse_id, AVG(DATEDIFF(delivery_date, shipment_date)) AS average_shipping_time
FROM Shipments
GROUP BY warehouse_id
ORDER BY average_shipping_time ASC;

-- Test for total value of shipments for each supplier
SELECT supplier_id, SUM(quantity * price) AS total_value
FROM Shipments
JOIN Products ON Shipments.product_id = Products.id
GROUP BY supplier_id;

-- Test for top 5 products with the highest total shipment quantities
SELECT product_id, SUM(quantity) AS total_quantity
FROM Shipments
GROUP BY product_id
ORDER BY total_quantity DESC
LIMIT 5;

-- Test for distribution of shipment values for each product category
SELECT category, SUM(quantity * price) AS total_value
FROM Shipments
JOIN Products ON Shipments.product_id = Products.id
GROUP BY category;