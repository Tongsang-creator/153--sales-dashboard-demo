-- Revenue and customer count per Brazilian state
-- Demonstrates: 3-table JOIN, derived metric (revenue per customer)

SELECT
    c.customer_state                         AS state,
    COUNT(DISTINCT c.customer_unique_id)     AS unique_customers,
    COUNT(DISTINCT o.order_id)               AS orders,
    ROUND(SUM(oi.price), 2)                  AS revenue,
    ROUND(SUM(oi.price) * 1.0
          / COUNT(DISTINCT c.customer_unique_id), 2) AS revenue_per_customer
FROM customers c
JOIN orders o
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;
