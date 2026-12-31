CREATE DATABASE ecommerce_analytics;

USE ecommerce_analytics;

SHOW DATABASES;

SELECT DATABASE();

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    city VARCHAR(50),
    state VARCHAR(50),
    registration_date DATE NOT NULL
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    cost DECIMAL(10,2) NOT NULL,
    stock_quantity INT DEFAULT 0,

    CHECK (price >= 0),
    CHECK (cost >= 0),
    CHECK (stock_quantity >= 0)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) NOT NULL,

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id),

    CHECK (order_status IN (
        'Delivered',
        'Shipped',
        'Processing',
        'Cancelled',
        'Returned'
    ))
);
CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)
        REFERENCES Orders(order_id),

    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id)
        REFERENCES Products(product_id),

    CHECK (quantity > 0),
    CHECK (selling_price >= 0),

    UNIQUE (order_id, product_id)
);

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(30) NOT NULL,
    payment_date DATE,

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES Orders(order_id),

    CHECK (amount >= 0),

    CHECK (payment_method IN (
        'UPI',
        'Credit Card',
        'Debit Card',
        'Net Banking',
        'Cash on Delivery'
    )),

    CHECK (payment_status IN (
        'Successful',
        'Pending',
        'Failed',
        'Refunded'
    ))
);

SHOW TABLES;

DESCRIBE Customers;
DESCRIBE Products;
DESCRIBE Orders;
DESCRIBE Order_Items;
DESCRIBE Payments;

INSERT INTO Customers
(first_name, last_name, email, city, state, registration_date)
VALUES
('Rahul', 'Sharma', 'rahul@gmail.com', 'Delhi', 'Delhi', '2024-01-15'),
('Priya', 'Verma', 'priya@gmail.com', 'Mumbai', 'Maharashtra', '2024-02-10'),
('Amit', 'Kumar', 'amit@gmail.com', 'Patna', 'Bihar', '2024-03-05'),
('Sneha', 'Singh', 'sneha@gmail.com', 'Bangalore', 'Karnataka', '2024-03-20'),
('Rohan', 'Gupta', 'rohan@gmail.com', 'Jaipur', 'Rajasthan', '2024-04-12'),
('Neha', 'Agarwal', 'neha@gmail.com', 'Pune', 'Maharashtra', '2024-05-08'),
('Vikash', 'Yadav', 'vikash@gmail.com', 'Sonipat', 'Haryana', '2024-06-18'),
('Anjali', 'Mishra', 'anjali@gmail.com', 'Lucknow', 'Uttar Pradesh', '2024-07-22'),
('Karan', 'Mehta', 'karan@gmail.com', 'Chandigarh', 'Chandigarh', '2024-08-11'),
('Pooja', 'Das', 'pooja@gmail.com', 'Kolkata', 'West Bengal', '2024-09-14'),
('Arjun', 'Rao', 'arjun@gmail.com', 'Hyderabad', 'Telangana', '2024-10-01'),
('Meera', 'Joshi', 'meera@gmail.com', 'Indore', 'Madhya Pradesh', '2024-11-19');

INSERT INTO Products
(product_name, category, price, cost, stock_quantity)
VALUES
('Laptop', 'Electronics', 55000, 42000, 25),
('Smartphone', 'Electronics', 25000, 18000, 40),
('Headphones', 'Electronics', 2500, 1200, 100),
('Office Chair', 'Furniture', 8500, 5500, 30),
('Study Table', 'Furniture', 6500, 4000, 20),
('Running Shoes', 'Fashion', 3000, 1600, 60),
('T-Shirt', 'Fashion', 800, 350, 150),
('Washing Machine', 'Home Appliances', 22000, 17000, 15),
('Microwave Oven', 'Home Appliances', 12000, 8500, 20),
('Novel Book', 'Books', 500, 250, 200),
('Smart Watch', 'Electronics', 4500, 2800, 45),
('Backpack', 'Fashion', 1800, 900, 75);

INSERT INTO Orders
(customer_id, order_date, order_status)
VALUES
(1, '2025-01-05', 'Delivered'),
(2, '2025-01-12', 'Delivered'),
(3, '2025-02-03', 'Delivered'),
(4, '2025-02-15', 'Shipped'),
(5, '2025-03-08', 'Delivered'),
(6, '2025-03-20', 'Cancelled'),
(7, '2025-04-11', 'Delivered'),
(8, '2025-04-25', 'Processing'),
(9, '2025-05-06', 'Delivered'),
(10, '2025-05-18', 'Returned'),
(1, '2025-06-02', 'Delivered'),
(2, '2025-06-15', 'Delivered'),
(3, '2025-07-09', 'Delivered'),
(4, '2025-07-21', 'Delivered'),
(5, '2025-08-04', 'Processing'),
(6, '2025-08-19', 'Delivered'),
(7, '2025-09-10', 'Delivered'),
(8, '2025-10-02', 'Delivered'),
(9, '2025-11-14', 'Delivered'),
(10, '2025-12-05', 'Delivered'),
(11, '2026-01-08', 'Delivered'),
(12, '2026-01-20', 'Delivered'),
(1, '2026-02-11', 'Shipped'),
(2, '2026-03-03', 'Delivered'),
(3, '2026-03-17', 'Processing');

INSERT INTO Order_Items
(order_id, product_id, quantity, selling_price)
VALUES
(1, 1, 1, 55000),
(1, 3, 2, 2500),
(2, 2, 1, 25000),
(2, 7, 3, 800),
(3, 4, 1, 8500),
(3, 10, 2, 500),
(4, 5, 1, 6500),
(4, 12, 2, 1800),
(5, 6, 2, 3000),
(5, 11, 1, 4500),
(6, 2, 1, 25000),
(7, 8, 1, 22000),
(7, 9, 1, 12000),
(8, 10, 5, 500),
(8, 7, 2, 800),
(9, 1, 1, 55000),
(9, 11, 1, 4500),
(10, 3, 2, 2500),
(10, 12, 1, 1800),
(11, 2, 1, 25000),
(11, 3, 1, 2500),
(12, 4, 1, 8500),
(12, 6, 2, 3000),
(13, 5, 1, 6500),
(13, 10, 3, 500),
(14, 8, 1, 22000),
(14, 7, 2, 800),
(15, 9, 1, 12000),
(15, 11, 2, 4500),
(16, 6, 1, 3000),
(16, 12, 2, 1800),
(17, 1, 1, 55000),
(17, 10, 4, 500),
(18, 2, 1, 25000),
(18, 3, 2, 2500),
(19, 4, 1, 8500),
(19, 5, 1, 6500),
(20, 7, 5, 800),
(20, 10, 3, 500),
(21, 8, 1, 22000),
(21, 11, 1, 4500),
(22, 12, 2, 1800),
(22, 6, 1, 3000),
(23, 1, 1, 55000),
(23, 3, 1, 2500),
(24, 2, 1, 25000),
(24, 7, 2, 800),
(25, 9, 1, 12000),
(25, 10, 2, 500);

INSERT INTO Payments
(order_id, payment_method, amount, payment_status, payment_date)
VALUES
(1, 'UPI', 60000, 'Successful', '2025-01-05'),
(2, 'Credit Card', 27400, 'Successful', '2025-01-12'),
(3, 'Debit Card', 9500, 'Successful', '2025-02-03'),
(4, 'UPI', 10100, 'Successful', '2025-02-15'),
(5, 'Net Banking', 10500, 'Successful', '2025-03-08'),
(6, 'Credit Card', 25000, 'Failed', NULL),
(7, 'UPI', 34000, 'Successful', '2025-04-11'),
(8, 'Debit Card', 4100, 'Pending', NULL),
(9, 'Credit Card', 59500, 'Successful', '2025-05-06'),
(10, 'UPI', 6800, 'Refunded', '2025-05-18'),
(11, 'UPI', 27500, 'Successful', '2025-06-02'),
(12, 'Credit Card', 14500, 'Successful', '2025-06-15'),
(13, 'Debit Card', 8000, 'Successful', '2025-07-09'),
(14, 'UPI', 23600, 'Successful', '2025-07-21'),
(15, 'Net Banking', 21000, 'Pending', NULL),
(16, 'UPI', 6600, 'Successful', '2025-08-19'),
(17, 'Credit Card', 57000, 'Successful', '2025-09-10'),
(18, 'Debit Card', 30000, 'Successful', '2025-10-02'),
(19, 'UPI', 15000, 'Successful', '2025-11-14'),
(20, 'Cash on Delivery', 5500, 'Successful', '2025-12-05'),
(21, 'UPI', 26500, 'Successful', '2026-01-08'),
(22, 'Credit Card', 6600, 'Successful', '2026-01-20'),
(23, 'Net Banking', 57500, 'Successful', '2026-02-11'),
(24, 'UPI', 26600, 'Successful', '2026-03-03'),
(25, 'Debit Card', 13000, 'Pending', NULL);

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



CREATE VIEW Sales_Summary AS
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(oi.quantity * oi.selling_price) AS order_total
FROM Orders o
JOIN Customers c
    ON o.customer_id = c.customer_id
JOIN Order_Items oi
    ON o.order_id = oi.order_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
AND p.payment_status = 'Successful'
GROUP BY
    o.order_id,
    o.order_date,
    c.customer_id,
    c.first_name,
    c.last_name;


SELECT *
FROM Sales_Summary;

CREATE INDEX idx_orders_customer
ON Orders(customer_id);

CREATE INDEX idx_orders_date
ON Orders(order_date);

CREATE INDEX idx_orders_status
ON Orders(order_status);

CREATE INDEX idx_order_items_product
ON Order_Items(product_id);

CREATE INDEX idx_payments_status
ON Payments(payment_status);



EXPLAIN
SELECT *
FROM Orders
WHERE customer_id = 1;

DELIMITER //

CREATE PROCEDURE Get_Sales_By_Date(
    IN start_date DATE,
    IN end_date DATE
)
BEGIN
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity * oi.selling_price) AS revenue
    FROM Orders o
    JOIN Order_Items oi
        ON o.order_id = oi.order_id
    JOIN Payments p
        ON o.order_id = p.order_id
    WHERE o.order_date BETWEEN start_date AND end_date
      AND o.order_status NOT IN ('Cancelled', 'Returned')
      AND p.payment_status = 'Successful'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
    ORDER BY sales_month;
END //

DELIMITER ;

CALL Get_Sales_By_Date('2025-01-01', '2025-12-31');

DELIMITER //

CREATE TRIGGER Check_Product_Stock
BEFORE INSERT ON Order_Items
FOR EACH ROW
BEGIN
    DECLARE available_stock INT;

    SELECT stock_quantity
    INTO available_stock
    FROM Products
    WHERE product_id = NEW.product_id;

    IF available_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient product stock';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER Update_Product_Stock
AFTER INSERT ON Order_Items
FOR EACH ROW
BEGIN
    UPDATE Products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END //

DELIMITER ;

START TRANSACTION;

INSERT INTO Orders
(customer_id, order_date, order_status)
VALUES
(1, CURRENT_DATE(), 'Processing');

SET @new_order_id = LAST_INSERT_ID();

INSERT INTO Order_Items
(order_id, product_id, quantity, selling_price)
VALUES
(@new_order_id, 10, 2, 500);

INSERT INTO Payments
(order_id, payment_method, amount, payment_status, payment_date)
VALUES
(@new_order_id, 'UPI', 1000, 'Successful', CURRENT_DATE());

COMMIT;


