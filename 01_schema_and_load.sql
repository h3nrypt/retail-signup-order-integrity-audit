-- ============================================================
-- SCHEMA + DATA LOAD
-- ============================================================

CREATE DATABASE IF NOT EXISTS sql_practice;
USE sql_practice;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id     VARCHAR(10)  PRIMARY KEY,
    gender          VARCHAR(10)  NOT NULL,
    age             TINYINT UNSIGNED NOT NULL,
    city            VARCHAR(100) NOT NULL,
    signup_date     DATE NOT NULL,
    loyalty_member  ENUM('Yes','No') NOT NULL
);

CREATE TABLE products (
    product_id      VARCHAR(10)  PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category        VARCHAR(50)  NOT NULL,
    price           DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id        VARCHAR(10)  PRIMARY KEY,
    customer_id     VARCHAR(10)  NOT NULL,
    product_id      VARCHAR(10)  NOT NULL,
    order_date      DATE NOT NULL,
    quantity        SMALLINT UNSIGNED NOT NULL,
    payment_method  ENUM('Card','Cash','Online') NOT NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_product  FOREIGN KEY (product_id)  REFERENCES products(product_id)
);

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

USE sql_practice;

LOAD DATA LOCAL INFILE 'D:/SQL DATESETS/SQL_Dataset/Customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, gender, age, city, signup_date, loyalty_member);

LOAD DATA LOCAL INFILE 'D:/SQL DATESETS/SQL_Dataset/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_name, category, price);

LOAD DATA LOCAL INFILE 'D:/SQL DATESETS/SQL_Dataset/Orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, product_id, order_date, quantity, payment_method);
