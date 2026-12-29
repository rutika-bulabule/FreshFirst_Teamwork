SELECT 'GATE 4 DATABASE REGRESSION AND RULE CHANGE TEST' AS test_title;
SELECT NOW() AS execution_time, DATABASE() AS database_name;

SELECT 'LIVE DATABASE COUNTS' AS section_name;
SELECT 'Products', COUNT(*) FROM products
UNION ALL SELECT 'Categories', COUNT(*) FROM categories
UNION ALL SELECT 'Users', COUNT(*) FROM users;

SET @test_product_id = (SELECT MIN(product_id) FROM products);
SET @test_category_id = (SELECT category_id FROM products WHERE product_id=@test_product_id);
SET @original_days = (SELECT near_expiry_days FROM categories WHERE category_id=@test_category_id);

SELECT 'REGRESSION TEST - ORIGINAL RULE RESULTS' AS section_name;
SELECT @test_product_id AS tested_product_id, @test_category_id AS tested_category_id;
CALL sp_product_rule_check_report(@test_product_id);

SELECT 'RULE CHANGE TEST - TEMPORARY PARAMETER UPDATE' AS section_name;
START TRANSACTION;
UPDATE categories
SET near_expiry_days = 36500
WHERE category_id = @test_category_id;

SELECT category_id, near_expiry_days AS temporary_rule_value
FROM categories WHERE category_id=@test_category_id;

CALL sp_product_rule_check_report(@test_product_id);
ROLLBACK;

SELECT category_id, near_expiry_days AS restored_rule_value,
       @original_days AS original_rule_value,
       IF(near_expiry_days=@original_days,'RESTORED','CHECK REQUIRED') AS rollback_status
FROM categories WHERE category_id=@test_category_id;

SELECT 'CURRENT RULE VIOLATION KPI' AS section_name;
SELECT rule_name, COUNT(*) AS failing_product_count
FROM (
    SELECT 'EXPIRY_DATE' AS rule_name
    FROM products WHERE expiry_date < CURRENT_DATE
    UNION ALL
    SELECT 'STORAGE_TEMPERATURE'
    FROM products p JOIN categories c ON c.category_id=p.category_id
    WHERE p.storage_temperature IS NULL
       OR p.storage_temperature < c.min_storage_temp
       OR p.storage_temperature > c.max_storage_temp
    UNION ALL
    SELECT 'NEAR_EXPIRY'
    FROM products p JOIN categories c ON c.category_id=p.category_id
    WHERE DATEDIFF(p.expiry_date,CURRENT_DATE) <= c.near_expiry_days
    UNION ALL
    SELECT 'POSITIVE_QUANTITY'
    FROM products WHERE quantity <= 0
) AS violations
GROUP BY rule_name
ORDER BY rule_name;

SELECT 'GATE 4 TEST SCRIPT FINISHED' AS final_status;
