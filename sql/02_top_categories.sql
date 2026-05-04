-- Top 10 product categories by revenue (delivered orders)
-- Demonstrates: multi-table JOIN, LEFT JOIN for translation fallback, LIMIT

SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(DISTINCT oi.order_id)        AS orders,
    SUM(oi.order_item_id)              AS items_sold,
    ROUND(SUM(oi.price), 2)            AS revenue,
    ROUND(AVG(oi.price), 2)            AS avg_price
FROM order_items oi
JOIN orders o
    ON o.order_id = oi.order_id
JOIN products p
    ON p.product_id = oi.product_id
LEFT JOIN category_translation t
    ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;
