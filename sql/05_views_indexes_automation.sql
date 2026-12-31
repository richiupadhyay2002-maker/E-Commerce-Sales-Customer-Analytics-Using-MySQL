-- 05_views_indexes_automation.sql: View, indexes, EXPLAIN, stored procedure, triggers & ACID transaction
USE ecommerce_analytics;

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
