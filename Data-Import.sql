# Enable CSV import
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
    @v_date
)
SET store_open_date = STR_TO_DATE(@v_date,'%Y-%m-%d');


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
    SET product_cost = REPLACE(product_cost,'$','');

    UPDATE products
    SET product_price = REPLACE(product_price,'$','');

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
    @v_sale_date,
    store_id,
    product_id,
    units
)
SET sale_date = STR_TO_DATE(@v_sale_date,'%Y-%m-%d');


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
