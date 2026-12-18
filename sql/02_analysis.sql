
-- Olist E-commerce Analysis – Business Questions
-- Author: Arnold Tegoumtsop Piata
-- Database: MySQL 8.4

USE olist;

-- Q1. How do revenue and orders evolve month by month?

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,  -- DISTINCT: one order can have several items
    ROUND(SUM(i.price), 2) AS revenue
FROM orders AS o
JOIN items AS i ON o.order_id = i.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY month
ORDER BY month;

-- Check: which days of November 2017 had the most orders?
SELECT
    DATE(order_purchase_timestamp) AS day,
    COUNT(*) AS total_orders
FROM orders
WHERE order_purchase_timestamp >= '2017-11-01'
  AND order_purchase_timestamp < '2017-12-01'
GROUP BY day
ORDER BY total_orders DESC
LIMIT 5;

-- Insights:
-- Strong growth in 2017, with a peak of R$1,003,862 and 7,421 orders in November 2017.
-- Sales then stabilized in 2018, at around 6,000-7,000 orders per month.
-- The November 2017 peak was caused by Black Friday: 1,176 orders on 24 November 2017.
-- Orders increased by 63% but revenue only by 52%: the average order value
-- decreased (R$145 -> R$135) because of discounted prices.
-- Incomplete months (2016, September 2018) are excluded from the analysis.
-- There are no orders in November 2016.



-- Q2. Which product categories generate the most revenue?


-- Top 10 categories by revenue
SELECT
    p.product_category_name_english AS category,
    COUNT(*) AS items_sold,
    ROUND(SUM(i.price), 2) AS revenue,
    ROUND(AVG(i.price), 2) AS avg_price
FROM items AS i
JOIN orders AS o ON i.order_id = o.order_id
JOIN products AS p ON i.product_id = p.product_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- Share of total revenue for each category [(window function)]
SELECT
    p.product_category_name_english AS category,
    ROUND(SUM(i.price), 2) AS revenue,
    ROUND(100 * SUM(i.price) / SUM(SUM(i.price)) OVER (), 1) AS revenue_share_pct
FROM items AS i
JOIN orders AS o ON i.order_id = o.order_id
JOIN products AS p ON i.product_id = p.product_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- Insights:
-- (to be written) 2018) will be excluded from the analysis. There is also a gap: no orders in November 2016.  