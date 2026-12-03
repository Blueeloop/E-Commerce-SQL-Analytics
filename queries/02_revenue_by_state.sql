-- Query 02: Rank customer states by delivered merchandise revenue and show each state's share.
-- One row per order-state before aggregation prevents item-level joins from double-counting orders.
WITH order_revenue AS (
    SELECT
        o.order_id,
        c.customer_state,
        SUM(oi.price) AS revenue
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id, c.customer_state
),
state_revenue AS (
    SELECT
        customer_state,
        COUNT(*) AS delivered_orders,
        ROUND(SUM(revenue), 2) AS merchandise_revenue
    FROM order_revenue
    GROUP BY customer_state
),
ranked AS (
    SELECT
        customer_state,
        delivered_orders,
        merchandise_revenue,
        RANK() OVER (ORDER BY merchandise_revenue DESC) AS revenue_rank,
        ROUND(
            100.0 * merchandise_revenue / SUM(merchandise_revenue) OVER (),
            2
        ) AS revenue_share_pct
    FROM state_revenue
)
SELECT
    revenue_rank,
    customer_state,
    delivered_orders,
    merchandise_revenue,
    revenue_share_pct
FROM ranked
ORDER BY revenue_rank;
