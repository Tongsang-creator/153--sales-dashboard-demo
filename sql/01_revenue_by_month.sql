-- Revenue by month (delivered orders only)
-- Demonstrates: JOIN, date parsing, aggregation, filtering by status

SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS year_month,
    COUNT(DISTINCT o.order_id)                    AS total_orders,
    ROUND(SUM(oi.price), 2)                       AS revenue,
    ROUND(SUM(oi.freight_value), 2)               AS freight,
    ROUND(AVG(oi.price), 2)                       AS avg_item_price
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp IS NOT NULL
GROUP BY year_month
ORDER BY year_month;
