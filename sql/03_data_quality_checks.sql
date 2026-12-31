-- 03_data_quality_checks.sql: Record counts, duplicate & NULL validation
USE ecommerce_analytics;

SELECT 'Customers' AS table_name, COUNT(*) AS total_records
FROM Customers

UNION ALL

SELECT 'Products', COUNT(*) FROM Products

UNION ALL

SELECT 'Orders', COUNT(*) FROM Orders

UNION ALL

SELECT 'Order_Items', COUNT(*) FROM Order_Items

UNION ALL

SELECT 'Payments', COUNT(*) FROM Payments;

SELECT email, COUNT(*) AS duplicate_count
FROM Customers
GROUP BY email
HAVING COUNT(*) > 1;

SELECT
    SUM(customer_id IS NULL) AS missing_customer_ids,
    SUM(first_name IS NULL) AS missing_first_names,
    SUM(email IS NULL) AS missing_emails
FROM Customers;
