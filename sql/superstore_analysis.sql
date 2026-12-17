-- =====================================================================
-- SUPERSTORE SALES ANALYSIS - MySQL 8.0+
-- Dataset : Sample Superstore (public retail dataset), 9,994 order lines,
--           2015-01-03 to 2018-12-30, US only. File: data/superstore.csv
-- Goal    : find where the business makes and loses money, and what to do.
-- Safe to re-run: derived tables are dropped and rebuilt.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS superstore_analytics;
USE superstore_analytics;

-- ---------------------------------------------------------------------
-- STEP 0: RAW TABLE + LOAD
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS superstore_raw (
    row_id        INT,
    order_id      VARCHAR(30),
    order_date    DATE,
    ship_date     DATE,
    ship_mode     VARCHAR(30),
    customer_id   VARCHAR(20),
    customer_name VARCHAR(100),
    segment       VARCHAR(30),
    country       VARCHAR(50),
    city          VARCHAR(100),
    state         VARCHAR(100),
    postal_code   VARCHAR(10),
    region        VARCHAR(30),
    product_id    VARCHAR(30),
    category      VARCHAR(50),
    sub_category  VARCHAR(50),
    product_name  VARCHAR(255),
    sales         DECIMAL(12,4),
    quantity      INT,
    discount      DECIMAL(5,2),
    profit        DECIMAL(12,4)
);

-- Load data/superstore.csv (dates are already yyyy-mm-dd, columns already in this order).
-- Option A: your client's import wizard (first row = header). Option B: the command below.
-- TRUNCATE TABLE superstore_raw;   -- run this first if you are re-loading
-- SET GLOBAL local_infile = 1;
-- LOAD DATA LOCAL INFILE '/full/path/to/superstore.csv'
-- INTO TABLE superstore_raw
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;

-- Expect 9994
SELECT COUNT(*) AS rows_loaded FROM superstore_raw;

-- ---------------------------------------------------------------------
-- STEP 1: DATA MODEL  customers 1--* orders 1--* order_lines
-- ---------------------------------------------------------------------

DROP TABLE IF EXISTS order_lines;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers AS
SELECT customer_id,
       MIN(customer_name) AS customer_name,
       MIN(segment)       AS segment
FROM superstore_raw
GROUP BY customer_id;
ALTER TABLE customers ADD PRIMARY KEY (customer_id);

CREATE TABLE orders AS
SELECT order_id,
       MIN(order_date)  AS order_date,
       MIN(ship_date)   AS ship_date,
       MIN(ship_mode)   AS ship_mode,
       MIN(customer_id) AS customer_id,
       MIN(city)        AS city,
       MIN(state)       AS state,
       MIN(region)      AS region
FROM superstore_raw
GROUP BY order_id;
ALTER TABLE orders ADD PRIMARY KEY (order_id);
CREATE INDEX idx_orders_customer ON orders (customer_id);

CREATE TABLE order_lines AS
SELECT row_id, order_id, product_id, product_name,
       category, sub_category, sales, quantity, discount, profit
FROM superstore_raw;
ALTER TABLE order_lines ADD PRIMARY KEY (row_id);
CREATE INDEX idx_lines_order ON order_lines (order_id);

-- ---------------------------------------------------------------------
-- STEP 2: DATA QUALITY CHECKS
-- ---------------------------------------------------------------------

-- Expect 9994 / 9994 (no duplicate lines)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT row_id) AS distinct_rows FROM superstore_raw;

-- Expect 0 / 0 / 0 (no nulls in key columns)
SELECT SUM(order_id IS NULL) AS null_orders,
       SUM(sales IS NULL)    AS null_sales,
       SUM(profit IS NULL)   AS null_profit
FROM superstore_raw;

-- Expect 0 / 0 (dates parsed, nothing shipped before it was ordered)
SELECT SUM(order_date IS NULL OR ship_date IS NULL) AS null_dates,
       SUM(ship_date < order_date)                  AS bad_dates
FROM orders;

-- Known gap: a few lines have no postal code (not used in this analysis)
SELECT COUNT(*) AS missing_postal_code FROM superstore_raw WHERE postal_code = '' OR postal_code IS NULL;

-- ---------------------------------------------------------------------
-- BUSINESS QUESTIONS
-- ---------------------------------------------------------------------

-- Q1. Overall KPIs
SELECT ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct,
       COUNT(DISTINCT order_id)                   AS total_orders
FROM order_lines;

-- Q2. Monthly sales with month-over-month growth (LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
           SUM(l.sales) AS sales
    FROM orders o
    JOIN order_lines l ON l.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT month,
       ROUND(sales, 2) AS sales,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY month))
             / LAG(sales) OVER (ORDER BY month), 2) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q3. Year-over-year sales and profit (LAG)
WITH yearly AS (
    SELECT YEAR(o.order_date) AS year,
           SUM(l.sales)  AS sales,
           SUM(l.profit) AS profit
    FROM orders o
    JOIN order_lines l ON l.order_id = o.order_id
    GROUP BY YEAR(o.order_date)
)
SELECT year,
       ROUND(sales, 2)  AS sales,
       ROUND(profit, 2) AS profit,
       ROUND(100.0 * profit / sales, 2) AS margin_pct,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY year))
             / LAG(sales) OVER (ORDER BY year), 2) AS sales_yoy_pct
FROM yearly
ORDER BY year;

-- Q4. Top 10 customers by sales (with rank)
SELECT RANK() OVER (ORDER BY SUM(l.sales) DESC) AS rnk,
       c.customer_name,
       c.segment,
       ROUND(SUM(l.sales), 2)  AS sales,
       ROUND(SUM(l.profit), 2) AS profit
FROM customers c
JOIN orders o      ON o.customer_id = c.customer_id
JOIN order_lines l ON l.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY sales DESC
LIMIT 10;

-- Q5. Which sub-categories lose money?
SELECT category, sub_category,
       ROUND(SUM(sales), 2)  AS sales,
       ROUND(SUM(profit), 2) AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS margin_pct
FROM order_lines
GROUP BY category, sub_category
HAVING SUM(profit) < 0
ORDER BY profit;

-- Q6. Does discounting hurt profit? (discount buckets)
SELECT CASE
           WHEN discount = 0    THEN '0%'
           WHEN discount <= 0.2 THEN '1-20%'
           WHEN discount <= 0.4 THEN '21-40%'
           ELSE '40%+'
       END AS discount_bucket,
       COUNT(*)              AS line_items,
       ROUND(SUM(sales), 2)  AS sales,
       ROUND(SUM(profit), 2) AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS margin_pct
FROM order_lines
GROUP BY discount_bucket
ORDER BY MIN(discount);

-- Q7. Region performance and share of total sales
SELECT o.region,
       ROUND(SUM(l.sales), 2)  AS sales,
       ROUND(SUM(l.profit), 2) AS profit,
       ROUND(100.0 * SUM(l.profit) / SUM(l.sales), 2) AS margin_pct,
       ROUND(100.0 * SUM(l.sales) / SUM(SUM(l.sales)) OVER (), 2) AS sales_share_pct
FROM orders o
JOIN order_lines l ON l.order_id = o.order_id
GROUP BY o.region
ORDER BY sales DESC;

-- Q8. Top 3 products by profit within each category (ROW_NUMBER + PARTITION)
WITH product_profit AS (
    SELECT category, product_name, SUM(profit) AS profit
    FROM order_lines
    GROUP BY category, product_name
),
ranked AS (
    SELECT category, product_name, ROUND(profit, 2) AS profit,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY profit DESC) AS rn
    FROM product_profit
)
SELECT category, product_name, profit
FROM ranked
WHERE rn <= 3
ORDER BY category, rn;

-- Q9. Repeat customer rate
WITH cust_orders AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS num_orders
    FROM orders
    GROUP BY customer_id
)
SELECT COUNT(*) AS total_customers,
       SUM(num_orders > 1) AS repeat_customers,
       ROUND(100.0 * SUM(num_orders > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM cust_orders;

-- Q10. Average delivery time by ship mode
SELECT ship_mode,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(ship_date, order_date)), 2) AS avg_delivery_days
FROM orders
GROUP BY ship_mode
ORDER BY avg_delivery_days;

-- Q11. Customer tiers by spend (NTILE)
WITH cust AS (
    SELECT c.customer_id,
           COUNT(DISTINCT o.order_id) AS orders,
           SUM(l.sales) AS spend,
           SUM(l.profit) AS profit
    FROM customers c
    JOIN orders o      ON o.customer_id = c.customer_id
    JOIN order_lines l ON l.order_id = o.order_id
    GROUP BY c.customer_id
),
tiered AS (
    SELECT customer_id, orders, spend, profit,
           NTILE(4) OVER (ORDER BY spend DESC) AS quartile
    FROM cust
)
SELECT CASE quartile
           WHEN 1 THEN 'Platinum'
           WHEN 2 THEN 'Gold'
           WHEN 3 THEN 'Silver'
           ELSE 'Bronze'
       END AS tier,
       COUNT(*) AS customers,
       ROUND(AVG(spend), 2)  AS avg_spend,
       ROUND(AVG(orders), 1) AS avg_orders,
       ROUND(100.0 * SUM(spend) / SUM(SUM(spend)) OVER (), 2) AS share_of_sales_pct,
       ROUND(100.0 * SUM(profit) / SUM(spend), 2) AS margin_pct
FROM tiered
GROUP BY quartile
ORDER BY quartile;

-- Q12. Year-over-year sales by category
SELECT YEAR(o.order_date) AS year,
       l.category,
       ROUND(SUM(l.sales), 2) AS sales
FROM orders o
JOIN order_lines l ON l.order_id = o.order_id
GROUP BY YEAR(o.order_date), l.category
ORDER BY l.category, year;

-- Q13. Ten biggest loss-making products
SELECT product_name, sub_category,
       COUNT(*)              AS line_items,
       ROUND(SUM(sales), 2)  AS sales,
       ROUND(SUM(profit), 2) AS profit
FROM order_lines
GROUP BY product_name, sub_category
ORDER BY SUM(profit)
LIMIT 10;

-- Q14. Loss-making lines: how many are heavily discounted?
SELECT CASE WHEN discount >= 0.3 THEN '30%+ discount' ELSE 'Under 30% discount' END AS discount_group,
       COUNT(*)                         AS loss_lines,
       ROUND(SUM(profit), 2)            AS total_loss
FROM order_lines
WHERE profit < 0
GROUP BY discount_group;

-- Q15. Customers who have not ordered in the final 12 months of data (churn risk)
WITH last_order AS (
    SELECT customer_id, MAX(order_date) AS last_date
    FROM orders
    GROUP BY customer_id
),
ref AS (
    SELECT MAX(order_date) AS max_date FROM orders
)
SELECT COUNT(*) AS total_customers,
       SUM(DATEDIFF(r.max_date, l.last_date) > 365) AS inactive_over_12m,
       ROUND(100.0 * SUM(DATEDIFF(r.max_date, l.last_date) > 365) / COUNT(*), 2) AS inactive_pct
FROM last_order l
CROSS JOIN ref r;
