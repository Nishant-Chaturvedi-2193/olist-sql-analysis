-- checks
-- Orders by status
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Delivered orders with no delivery date
SELECT COUNT(*) AS missing_delivery_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- Date range of the data
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- Products with no category
SELECT COUNT(*) AS no_category
FROM products
WHERE product_category_name IS NULL;

-- q1
WITH monthly AS (
    SELECT DATE_TRUNC('month', o.order_purchase_timestamp)::date AS month,
           COUNT(DISTINCT o.order_id) AS orders,
           SUM(i.price) AS revenue
    FROM orders o
    JOIN order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY 1
)
SELECT month, orders, revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 1)
             AS growth_pct
FROM monthly
ORDER BY month;

-- q2
SELECT COALESCE(t.product_category_name_english,
                p.product_category_name, 'unknown') AS category,
       SUM(i.price) AS revenue,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(100.0 * SUM(i.price) / SUM(SUM(i.price)) OVER (), 1)
             AS revenue_share_pct,
       RANK() OVER (ORDER BY SUM(i.price) DESC) AS revenue_rank
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN products p    ON p.product_id = i.product_id
LEFT JOIN category_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY revenue DESC
LIMIT 10;

-- q3
WITH per_customer AS (
    SELECT c.customer_unique_id, COUNT(*) AS orders
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers,
       COUNT(*) FILTER (WHERE orders > 1) AS repeat_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1)
             / COUNT(*), 2) AS repeat_rate_pct
FROM per_customer;

-- q4
WITH rfm AS (
    SELECT c.customer_unique_id,
           MAX(o.order_purchase_timestamp) AS last_order,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(i.price) AS monetary
    FROM customers c
    JOIN orders o      ON o.customer_id = c.customer_id
    JOIN order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS (
    SELECT *,
           NTILE(4) OVER (ORDER BY last_order) AS r_score,
           NTILE(4) OVER (ORDER BY monetary)   AS m_score
    FROM rfm
),
segmented AS (
    SELECT *,
        CASE
            WHEN frequency > 1                  THEN 'Repeat'
            WHEN r_score >= 3 AND m_score >= 3  THEN 'Recent big spender'
            WHEN r_score <= 2 AND m_score >= 3  THEN 'Lapsed big spender'
            WHEN r_score >= 3                   THEN 'Recent small spender'
            ELSE 'Lapsed small spender'
        END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*) AS customers,
       SUM(monetary) AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1)
             AS revenue_share_pct
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;

-- q5
WITH review AS (
    SELECT order_id, AVG(review_score) AS score
    FROM order_reviews
    GROUP BY order_id
)
SELECT CASE
           WHEN o.order_delivered_customer_date::date
                > o.order_estimated_delivery_date::date THEN 'Late'
           ELSE 'On time'
       END AS delivery,
       COUNT(*) AS orders,
       ROUND(AVG(r.score), 2) AS avg_review_score,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.score <= 2)
             / COUNT(*), 1) AS low_review_pct
FROM orders o
JOIN review r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
ORDER BY 1;
