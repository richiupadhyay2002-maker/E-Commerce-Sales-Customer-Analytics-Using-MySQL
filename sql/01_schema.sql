-- 01_schema.sql: Database & normalized 5-table schema with constraints (MySQL 8.0+)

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
