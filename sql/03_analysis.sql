-- 03_analysis.sql
-- Business questions about the Olist e-commerce store, answered with SQL.
-- Revenue = item price + freight value from order_items, for delivered orders only.


-- Q1. Overview: how big is the business?
SELECT
    COUNT(DISTINCT o.order_id)                                   AS delivered_orders,
    COUNT(DISTINCT c.customer_unique_id)                         AS customers,
    ROUND(SUM(oi.price + oi.freight_value), 2)                   AS total_revenue,
    ROUND(SUM(oi.price + oi.freight_value)
          / COUNT(DISTINCT o.order_id), 2)                       AS avg_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN customers c    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered';


-- Q2. How did orders and revenue change month by month?
-- (Only full months with normal activity: January 2017 to August 2018.)
SELECT
    TO_CHAR(DATE_TRUNC('month', o.order_purchase_timestamp), 'YYYY-MM') AS month,
    COUNT(DISTINCT o.order_id)                                          AS orders,
    ROUND(SUM(oi.price + oi.freight_value), 2)                          AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY 1
ORDER BY 1;


-- Q3. Which product categories bring in the most revenue?
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(DISTINCT o.order_id)                                                    AS orders,
    ROUND(SUM(oi.price), 2)                                                       AS product_revenue
FROM orders o
JOIN order_items oi              ON oi.order_id = o.order_id
JOIN products p                  ON p.product_id = oi.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY product_revenue DESC
LIMIT 10;


-- Q4. How fast are orders delivered, and how many arrive late?
SELECT
    COUNT(*)                                                             AS delivered_orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date
                                  - order_purchase_timestamp)) / 86400), 1) AS avg_delivery_days,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
             THEN 1 ELSE 0 END)                                          AS late_orders,
    ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
                           THEN 1 ELSE 0 END) / COUNT(*), 1)             AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;


-- Q5. Do late deliveries get worse reviews?
SELECT
    CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
         THEN 'Late' ELSE 'On time' END            AS delivery,
    COUNT(*)                                       AS reviews,
    ROUND(AVG(r.review_score), 2)                  AS avg_review_score,
    ROUND(100.0 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)
          / COUNT(*), 1)                           AS pct_1_or_2_stars
FROM orders o
JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
ORDER BY 1;


-- Q6. Which states have the most customers, and how long do they wait?
SELECT
    c.customer_state                                              AS state,
    COUNT(*)                                                      AS orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date
                                  - o.order_purchase_timestamp)) / 86400), 1) AS avg_delivery_days
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
ORDER BY orders DESC
LIMIT 10;


-- Q7. How many customers come back for a second order?
WITH orders_per_customer AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*)                                                         AS customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)                 AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                             AS repeat_pct
FROM orders_per_customer;


-- Q8. How do customers pay?
SELECT
    p.payment_type,
    COUNT(DISTINCT p.order_id)                                      AS orders,
    ROUND(100.0 * SUM(p.payment_value)
          / (SELECT SUM(payment_value) FROM order_payments), 1)     AS pct_of_payment_value
FROM order_payments p
GROUP BY p.payment_type
ORDER BY pct_of_payment_value DESC;
