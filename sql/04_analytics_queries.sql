-- 04_analytics_queries.sql: Business KPIs, trends, CTEs, window functions & segmentation
USE ecommerce_analytics;

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM Orders
GROUP BY order_status
ORDER BY total_orders DESC;

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    SUM(amount) AS total_amount
FROM Payments
GROUP BY payment_status;

SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_date,
    o.order_status
FROM Orders o
JOIN Customers c
    ON o.customer_id = c.customer_id
ORDER BY o.order_date;

SELECT
    SUM(oi.quantity * oi.selling_price) AS total_revenue
FROM Orders o
JOIN Order_Items oi
    ON o.order_id = oi.order_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
AND p.payment_status = 'Successful';

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM Orders;

SELECT
    p.product_name,
    SUM(oi.quantity) AS total_units_sold
FROM Products p
JOIN Order_Items oi
    ON p.product_id = oi.product_id
JOIN Orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
GROUP BY p.product_id, p.product_name
ORDER BY total_units_sold DESC
LIMIT 10;

SELECT
    p.category,
    SUM(oi.quantity * oi.selling_price) AS category_revenue
FROM Products p
JOIN Order_Items oi
    ON p.product_id = oi.product_id
JOIN Orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
GROUP BY p.category
ORDER BY category_revenue DESC;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(oi.quantity * oi.selling_price) AS total_spending
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
JOIN Order_Items oi
    ON o.order_id = oi.order_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
AND p.payment_status = 'Successful'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spending DESC
LIMIT 10;

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity * oi.selling_price) AS monthly_revenue
FROM Orders o
JOIN Order_Items oi
    ON o.order_id = oi.order_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
AND p.payment_status = 'Successful'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

SELECT
    ROUND(AVG(order_total), 2) AS average_order_value
FROM (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.selling_price) AS order_total
    FROM Orders o
    JOIN Order_Items oi
        ON o.order_id = oi.order_id
    JOIN Payments p
        ON o.order_id = p.order_id
    WHERE o.order_status NOT IN ('Cancelled', 'Returned')
    AND p.payment_status = 'Successful'
    GROUP BY o.order_id
) AS order_summary;

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
FROM Customers c
LEFT JOIN Orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

SELECT
    p.category,
    SUM(
        oi.quantity * (oi.selling_price - p.cost)
    ) AS estimated_profit
FROM Products p
JOIN Order_Items oi
    ON p.product_id = oi.product_id
JOIN Orders o
    ON oi.order_id = o.order_id
JOIN Payments pay
    ON o.order_id = pay.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
AND pay.payment_status = 'Successful'
GROUP BY p.category
ORDER BY estimated_profit DESC;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;

WITH CustomerSales AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(oi.quantity * oi.selling_price) AS revenue
    FROM Customers c
    JOIN Orders o
        ON c.customer_id = o.customer_id
    JOIN Order_Items oi
        ON o.order_id = oi.order_id
    JOIN Payments p
        ON o.order_id = p.order_id
    WHERE o.order_status NOT IN ('Cancelled', 'Returned')
    AND p.payment_status = 'Successful'
    GROUP BY c.customer_id, c.first_name, c.last_name
)
SELECT
    customer_id,
    customer_name,
    revenue,
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS customer_rank
FROM CustomerSales;

WITH CustomerSales AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(oi.quantity * oi.selling_price) AS revenue
    FROM Customers c
    JOIN Orders o
        ON c.customer_id = o.customer_id
    JOIN Order_Items oi
        ON o.order_id = oi.order_id
    JOIN Payments p
        ON o.order_id = p.order_id
    WHERE o.order_status NOT IN ('Cancelled', 'Returned')
    AND p.payment_status = 'Successful'
    GROUP BY c.customer_id, c.first_name, c.last_name
)
SELECT
    customer_name,
    revenue,
    CASE
        WHEN revenue >= 50000 THEN 'High Value'
        WHEN revenue >= 20000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM CustomerSales
ORDER BY revenue DESC;
