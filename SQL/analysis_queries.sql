-- E-Commerce Delivery and Review Analysis (MySQL)

-- 1. Database setup
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- Needs OPT_LOCAL_INFILE=1 in the Workbench connection settings
SET GLOBAL local_infile = 1;

-- Warning: this deletes and re-creates the two tables
DROP TABLE IF EXISTS orders, reviews;

-- 2. Create tables
CREATE TABLE orders (
  order_id VARCHAR(32) PRIMARY KEY,
  customer_id VARCHAR(32),
  order_status VARCHAR(20),
  order_purchase_timestamp DATETIME,
  order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME,
  order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME
);

CREATE TABLE reviews (
  review_id VARCHAR(32),
  order_id VARCHAR(32),
  review_score INT,
  INDEX (order_id)
);

-- 3. Import CSV files (change the paths for your computer)
LOAD DATA LOCAL INFILE 'C:/Colist/olist_orders_dataset.csv/olist_orders_dataset.csv'
INTO TABLE orders CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, @a, @b, @c, @d, @e)
SET order_purchase_timestamp = NULLIF(@a,''),
    order_approved_at = NULLIF(@b,''),
    order_delivered_carrier_date = NULLIF(@c,''),
    order_delivered_customer_date = NULLIF(@d,''),
    order_estimated_delivery_date = NULLIF(TRIM(TRAILING '\r' FROM @e),'');

LOAD DATA LOCAL INFILE 'C:/Colist/olist_order_reviews_dataset.csv/olist_order_reviews_dataset.csv'
INTO TABLE reviews CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(review_id, order_id, review_score, @x, @x, @x, @x);

-- 4. Check the data
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM reviews;

-- 5. Orders per month
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(*) AS total_orders
FROM orders
GROUP BY month
ORDER BY month;

-- 6. Top 5 days in November 2017
SELECT DATE(order_purchase_timestamp) AS day, COUNT(*) AS total_orders
FROM orders
WHERE order_purchase_timestamp >= '2017-11-01'
  AND order_purchase_timestamp < '2017-12-01'
GROUP BY day
ORDER BY total_orders DESC
LIMIT 5;

-- 7. Late vs on-time delivery reviews
SELECT IF(DATE(o.order_delivered_customer_date) >
          DATE(o.order_estimated_delivery_date),
          'Late', 'On time') AS delivery,
       COUNT(*) AS total_reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100 * AVG(r.review_score <= 2), 1) AS bad_review_percent
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;