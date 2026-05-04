-- Flat fact view for Power BI import
-- One row per order item. Power BI connects here, builds visuals on top.
-- Demonstrates: CREATE VIEW, multi-table JOIN, LEFT JOIN to keep nullable dims

DROP VIEW IF EXISTS fact_sales;

CREATE VIEW fact_sales AS
SELECT
    oi.order_id,
    oi.order_item_id,
    o.order_purchase_timestamp,
    DATE(o.order_purchase_timestamp)                     AS order_date,
    strftime('%Y-%m', o.order_purchase_timestamp)        AS year_month,
    o.order_status,

    -- customer
    c.customer_unique_id,
    c.customer_state,
    c.customer_city,

    -- product
    oi.product_id,
    p.product_category_name,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_en,

    -- seller
    oi.seller_id,
    s.seller_state,

    -- money
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value)                        AS line_total,

    -- review (left join: not every order has review)
    r.review_score
FROM order_items oi
JOIN orders   o ON o.order_id = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
LEFT JOIN sellers s ON s.seller_id = oi.seller_id
LEFT JOIN order_reviews r ON r.order_id = oi.order_id
WHERE o.order_status = 'delivered';
