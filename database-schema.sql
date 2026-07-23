# Create Database
DROP DATABASE IF EXISTS maventoys;
CREATE DATABASE IF NOT EXISTS maventoys;
USE maventoys;


# Create Stores Table
CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    store_city VARCHAR(100),
    store_location VARCHAR(50),
    store_open_date DATE
);


# Create Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    product_category VARCHAR(100),
    product_cost VARCHAR(10),
    product_price VARCHAR(10)
);


# Create Sales Table
CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    sale_date DATE,
    store_id INT,
    product_id INT,
    units INT
);


# Create Inventory Table
CREATE TABLE inventory (
    store_id INT,
    product_id INT,
    stock_on_hand INT
);


# Add Foreign Key Constraints
ALTER TABLE sales
ADD CONSTRAINT fk_sales_store
FOREIGN KEY (store_id)
REFERENCES stores(store_id);

ALTER TABLE sales
ADD CONSTRAINT fk_sales_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE inventory
ADD CONSTRAINT fk_inventory_store
FOREIGN KEY (store_id)
REFERENCES stores(store_id);

ALTER TABLE inventory
ADD CONSTRAINT fk_inventory_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);


# Verify Tables
SHOW TABLES;
