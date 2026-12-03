-- Query 03: Rank product categories by delivered revenue, order volume and average item price.
-- The translation table converts Portuguese category labels to English for readability.
WITH delivered_items AS (
    SELECT
        oi.order_id,
        oi.product_id,
        oi.price,
        p.product_category_name,
        t.product_category_name_english
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    LEFT JOIN products AS p
        ON p.product_id = oi.product_id
    LEFT JOIN product_category_translation AS t
        ON t.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
),
category_totals AS (
    SELECT
        COALESCE(product_category_name_english, product_category_name, 'unknown') AS category,
        COUNT(DISTINCT order_id) AS delivered_orders,
        COUNT(*) AS items_sold,
        ROUND(SUM(price), 2) AS merchandise_revenue,
        ROUND(AVG(price), 2) AS average_item_price
    FROM delivered_items
    GROUP BY category
),
ranked AS (
    SELECT
        category,
        delivered_orders,
        items_sold,
        merchandise_revenue,
        average_item_price,
        RANK() OVER (ORDER BY merchandise_revenue DESC) AS revenue_rank,
        ROUND(
            100.0 * merchandise_revenue / SUM(merchandise_revenue) OVER (),
            2
        ) AS revenue_share_pct
    FROM category_totals
    WHERE merchandise_revenue > 0
)
SELECT
    revenue_rank,
    category,
    delivered_orders,
    items_sold,
    merchandise_revenue,
    average_item_price,
    revenue_share_pct
FROM ranked
ORDER BY revenue_rank
LIMIT 20;
