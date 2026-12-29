SELECT 'GATE 4 - LIVE DATABASE RCA' AS section;
SELECT NOW() AS execution_time, DATABASE() AS database_name;

SELECT
 p.product_id,
 p.product_name,
 p.expiry_date,
 DATEDIFF(p.expiry_date,CURRENT_DATE) AS days_to_expiry,
 p.storage_temperature,
 c.min_storage_temp,
 c.max_storage_temp,
 p.quantity,
 CASE WHEN p.expiry_date < CURRENT_DATE THEN 'EXPIRED' ELSE 'NOT_EXPIRED' END AS expiry_finding,
 CASE WHEN p.storage_temperature IS NULL
        OR p.storage_temperature < c.min_storage_temp
        OR p.storage_temperature > c.max_storage_temp
      THEN 'TEMPERATURE_VIOLATION' ELSE 'TEMPERATURE_OK' END AS temperature_finding,
 CASE WHEN p.quantity <= 0 THEN 'INVALID_QUANTITY' ELSE 'QUANTITY_OK' END AS quantity_finding
FROM products p
JOIN categories c ON c.category_id=p.category_id
ORDER BY p.product_id;

SELECT 'RCA SUMMARY COUNTS' AS section;
SELECT 'Expired products' AS finding, COUNT(*) AS affected_records
FROM products WHERE expiry_date < CURRENT_DATE
UNION ALL
SELECT 'Temperature violations', COUNT(*)
FROM products p JOIN categories c ON c.category_id=p.category_id
WHERE p.storage_temperature IS NULL
   OR p.storage_temperature < c.min_storage_temp
   OR p.storage_temperature > c.max_storage_temp
UNION ALL
SELECT 'Invalid quantities', COUNT(*)
FROM products WHERE quantity <= 0
UNION ALL
SELECT 'Near-expiry threshold matches (includes expired)', COUNT(*)
FROM products p JOIN categories c ON c.category_id=p.category_id
WHERE DATEDIFF(p.expiry_date,CURRENT_DATE) <= c.near_expiry_days;

SELECT 'REFERENTIAL INTEGRITY CHECKS' AS section;
SELECT 'Products without category' AS check_name, COUNT(*) AS issue_count
FROM products p LEFT JOIN categories c ON c.category_id=p.category_id
WHERE c.category_id IS NULL
UNION ALL
SELECT 'Sales without creator', COUNT(*)
FROM sales s LEFT JOIN users u ON u.user_id=s.created_by
WHERE u.user_id IS NULL
UNION ALL
SELECT 'Sale items without sale', COUNT(*)
FROM sale_items si LEFT JOIN sales s ON s.sale_id=si.sale_id
WHERE s.sale_id IS NULL;

SELECT 'RCA QUERY COMPLETED' AS final_status;
