-- Single-row KPI summary for dashboard cards
-- Demonstrates: CTE, scalar aggregation, cross-CTE arithmetic

WITH delivered_items AS (
    SELECT oi.order_id, oi.price, oi.freight_value
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
),
order_totals AS (
    SELECT order_id, SUM(price) AS order_revenue
    FROM delivered_items
    GROUP BY order_id
),
review_avg AS (
    SELECT AVG(review_score) AS avg_review
    FROM order_reviews r
    JOIN orders o ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    (SELECT COUNT(*) FROM order_totals)                  AS total_orders,
    ROUND((SELECT SUM(order_revenue) FROM order_totals), 2) AS total_revenue,
    ROUND((SELECT AVG(order_revenue) FROM order_totals), 2) AS avg_order_value,
    ROUND((SELECT avg_review FROM review_avg), 2)        AS avg_review_score;
