# Create Database
DROP DATABASE IF EXISTS maventoys;
CREATE DATABASE IF NOT EXISTS maventoys;
USE maventoys;


# Create Tables
CREATE TABLE stores (
    store_id INT,
    store_name VARCHAR(100),
    store_city VARCHAR(100),
    store_location VARCHAR(50),
    store_open_date DATE,
    PRIMARY KEY (store_id)
);

CREATE TABLE inventory (
    store_id INT,
    product_id INT,
    stock_on_hand INT
);

CREATE TABLE products (
    product_id INT,
    product_name VARCHAR(100),
    product_category VARCHAR(100),
    product_cost VARCHAR(10),
    product_price VARCHAR(10),
    PRIMARY KEY (product_id)
);

CREATE TABLE sales (
    sale_id INT,
    sale_date DATE,
    store_id INT,
    product_id INT,
    units INT,
    PRIMARY KEY (sale_id)
);


# Add Foreign Key Constraints
ALTER TABLE sales
ADD CONSTRAINT fk_store_id_s
FOREIGN KEY (store_id) REFERENCES stores(store_id);

ALTER TABLE sales
ADD CONSTRAINT fk_product_id_s
FOREIGN KEY (product_id) REFERENCES products(product_id);

ALTER TABLE inventory
ADD CONSTRAINT fk_store_id_i
FOREIGN KEY (store_id) REFERENCES stores(store_id);

ALTER TABLE inventory
ADD CONSTRAINT fk_product_id_i
FOREIGN KEY (product_id) REFERENCES products(product_id);


# Enable CSV Import
SET GLOBAL local_infile = TRUE;


# Import Stores Data
LOAD DATA LOCAL INFILE 'C:\\Users\\BHUMI\\OneDrive\\Desktop\\SQL Datasets\\Maven Toys\\stores.csv'
INTO TABLE stores
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS
(
    store_id,
    store_name,
    store_city,
    store_location,
    @store_open_date
)
SET store_open_date = STR_TO_DATE(@store_open_date, '%Y-%m-%d');


# Import Products Data
LOAD DATA LOCAL INFILE 'C:\\Users\\BHUMI\\OneDrive\\Desktop\\SQL Datasets\\Maven Toys\\products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    product_name,
    product_category,
    product_cost,
    product_price
);


# Clean product cost and price columns
DROP PROCEDURE IF EXISTS clean_product_data;

DELIMITER $$

CREATE PROCEDURE clean_product_data()
BEGIN

    # Remove '$' symbol
    UPDATE products
    SET product_cost = REPLACE(product_cost, '$', '');

    UPDATE products
    SET product_price = REPLACE(product_price, '$', '');

    # Remove extra spaces
    UPDATE products
    SET product_cost = TRIM(product_cost);

    UPDATE products
    SET product_price = TRIM(product_price);

    # Convert columns to DOUBLE
    ALTER TABLE products
    MODIFY COLUMN product_cost DOUBLE;

    ALTER TABLE products
    MODIFY COLUMN product_price DOUBLE;

END$$

DELIMITER ;

CALL clean_product_data();


# Import Sales Data
LOAD DATA LOCAL INFILE 'C:\\Users\\BHUMI\\OneDrive\\Desktop\\SQL Datasets\\Maven Toys\\sales.csv'
INTO TABLE sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS
(
    sale_id,
    @sale_date,
    store_id,
    product_id,
    units
)
SET sale_date = STR_TO_DATE(@sale_date, '%Y-%m-%d');


# Import Inventory Data
LOAD DATA LOCAL INFILE 'C:\\Users\\BHUMI\\OneDrive\\Desktop\\SQL Datasets\\Maven Toys\\inventory.csv'
INTO TABLE inventory
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS
(
    store_id,
    product_id,
    stock_on_hand
);


# Verify imported tables
SHOW TABLES;
