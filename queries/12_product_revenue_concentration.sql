-- Query 12: Measure product revenue concentration with a Pareto-style cumulative revenue share.
-- The top 20 products are shown, but the cumulative share reveals how concentrated total revenue is.
WITH product_revenue AS (
    SELECT
        oi.product_id,
        COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
        COUNT(DISTINCT oi.order_id) AS delivered_orders,
        SUM(oi.price) AS merchandise_revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    LEFT JOIN products AS p
        ON p.product_id = oi.product_id
    LEFT JOIN product_category_translation AS t
        ON t.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY oi.product_id, category
),
ranked AS (
    SELECT
        product_id,
        category,
        delivered_orders,
        merchandise_revenue,
        ROW_NUMBER() OVER (ORDER BY merchandise_revenue DESC) AS revenue_rank,
        ROUND(
            100.0 * SUM(merchandise_revenue) OVER (
                ORDER BY merchandise_revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / SUM(merchandise_revenue) OVER (),
            2
        ) AS cumulative_revenue_share_pct
    FROM product_revenue
)
SELECT
    revenue_rank,
    product_id,
    category,
    delivered_orders,
    ROUND(merchandise_revenue, 2) AS merchandise_revenue,
    cumulative_revenue_share_pct
FROM ranked
WHERE revenue_rank <= 20
ORDER BY revenue_rank;
