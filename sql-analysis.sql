USE maventoys;

# Create a temporary table to calculate Revenue and Profit
DROP TEMPORARY TABLE IF EXISTS sales_summary;

CREATE TEMPORARY TABLE sales_summary AS
SELECT
    s.sale_id,
    s.sale_date,
    s.store_id,
    s.product_id,
    s.units,
    p.product_cost,
    p.product_price,
    ROUND(s.units * p.product_cost,2) AS total_cost,
    ROUND(s.units * p.product_price,2) AS revenue,
    ROUND((s.units * p.product_price) - (s.units * p.product_cost),2) AS profit
FROM sales s
JOIN products p
ON s.product_id = p.product_id;


# Total Revenue
SELECT
    ROUND(SUM(revenue),2) AS total_revenue
FROM sales_summary;


# Total Profit
SELECT
    ROUND(SUM(profit),2) AS total_profit
FROM sales_summary;


# Profit Margin
SELECT
    ROUND((SUM(profit) / SUM(revenue)) * 100,2) AS profit_margin
FROM sales_summary;


# Total Units Sold
SELECT
    SUM(units) AS total_units_sold
FROM sales_summary;


# Revenue, Profit and Units Sold by Month
SELECT
    YEAR(sale_date) AS year,
    MONTHNAME(sale_date) AS month,
    ROUND(SUM(revenue),2) AS revenue,
    ROUND(SUM(profit),2) AS profit,
    SUM(units) AS units_sold
FROM sales_summary
GROUP BY
    YEAR(sale_date),
    MONTH(sale_date),
    MONTHNAME(sale_date)
ORDER BY
    YEAR(sale_date),
    MONTH(sale_date);


# Revenue by Year
SELECT
    YEAR(sale_date) AS year,
    ROUND(SUM(revenue),2) AS total_revenue,
    ROUND(SUM(profit),2) AS total_profit
FROM sales_summary
GROUP BY YEAR(sale_date)
ORDER BY YEAR(sale_date);


# Top 5 Revenue Months
SELECT
    YEAR(sale_date) AS year,
    MONTHNAME(sale_date) AS month,
    ROUND(SUM(revenue),2) AS total_revenue
FROM sales_summary
GROUP BY
    YEAR(sale_date),
    MONTH(sale_date),
    MONTHNAME(sale_date)
ORDER BY total_revenue DESC
LIMIT 5;


# Monthly Revenue Trend using CTE
WITH monthly_revenue AS
(
SELECT
    YEAR(sale_date) AS year,
    MONTH(sale_date) AS month,
    ROUND(SUM(revenue),2) AS total_revenue
FROM sales_summary
GROUP BY
    YEAR(sale_date),
    MONTH(sale_date)
)

SELECT *
FROM monthly_revenue
ORDER BY year, month;


# Running Revenue
SELECT
    sale_date,
    ROUND(SUM(revenue),2) AS daily_revenue,
    ROUND(
        SUM(SUM(revenue)) OVER(
            ORDER BY sale_date
        ),2
    ) AS running_revenue
FROM sales_summary
GROUP BY sale_date
ORDER BY sale_date;


# Average Revenue Per Transaction
SELECT
    ROUND(AVG(revenue),2) AS avg_transaction_value
FROM sales_summary;



# Store & Inventory Analysis

# Revenue, Profit and Units Sold by Store
SELECT
    st.store_name,
    st.store_city,
    ROUND(SUM(ss.revenue),2) AS total_revenue,
    ROUND(SUM(ss.profit),2) AS total_profit,
    SUM(ss.units) AS units_sold
FROM sales_summary ss
JOIN stores st
ON ss.store_id = st.store_id
GROUP BY
    st.store_id,
    st.store_name,
    st.store_city
ORDER BY total_revenue DESC;


# Top 10 Stores by Revenue
SELECT
    st.store_name,
    ROUND(SUM(ss.revenue),2) AS total_revenue
FROM sales_summary ss
JOIN stores st
ON ss.store_id = st.store_id
GROUP BY st.store_name
ORDER BY total_revenue DESC
LIMIT 10;


# Top 10 Stores by Profit
SELECT
    st.store_name,
    ROUND(SUM(ss.profit),2) AS total_profit
FROM sales_summary ss
JOIN stores st
ON ss.store_id = st.store_id
GROUP BY st.store_name
ORDER BY total_profit DESC
LIMIT 10;


# Store Ranking by Revenue
WITH store_sales AS
(
SELECT
    st.store_name,
    ROUND(SUM(ss.revenue),2) AS total_revenue
FROM sales_summary ss
JOIN stores st
ON ss.store_id = st.store_id
GROUP BY st.store_name
)

SELECT
    store_name,
    total_revenue,
    RANK() OVER(ORDER BY total_revenue DESC) AS store_rank
FROM store_sales;


# Inventory Value by Store
SELECT
    st.store_name,
    ROUND(SUM(i.stock_on_hand * p.product_cost),2) AS inventory_cost,
    ROUND(SUM(i.stock_on_hand * p.product_price),2) AS inventory_value
FROM inventory i
JOIN stores st
ON i.store_id = st.store_id
JOIN products p
ON i.product_id = p.product_id
GROUP BY st.store_name
ORDER BY inventory_value DESC;


# Stock Available by Store
SELECT
    st.store_name,
    SUM(i.stock_on_hand) AS stock_available
FROM inventory i
JOIN stores st
ON i.store_id = st.store_id
GROUP BY st.store_name
ORDER BY stock_available DESC;


# Inventory Value by Product Category
SELECT
    p.product_category,
    ROUND(SUM(i.stock_on_hand * p.product_price),2) AS inventory_value
FROM inventory i
JOIN products p
ON i.product_id = p.product_id
GROUP BY p.product_category
ORDER BY inventory_value DESC;


# Products with Low Stock
SELECT
    st.store_name,
    p.product_name,
    i.stock_on_hand
FROM inventory i
JOIN stores st
ON i.store_id = st.store_id
JOIN products p
ON i.product_id = p.product_id
WHERE i.stock_on_hand < 20
ORDER BY i.stock_on_hand;


# Products with Highest Stock
SELECT
    st.store_name,
    p.product_name,
    i.stock_on_hand
FROM inventory i
JOIN stores st
ON i.store_id = st.store_id
JOIN products p
ON i.product_id = p.product_id
ORDER BY i.stock_on_hand DESC
LIMIT 10;


# Average Inventory per Store
SELECT
    st.store_name,
    ROUND(AVG(i.stock_on_hand),2) AS avg_stock
FROM inventory i
JOIN stores st
ON i.store_id = st.store_id
GROUP BY st.store_name
ORDER BY avg_stock DESC;

