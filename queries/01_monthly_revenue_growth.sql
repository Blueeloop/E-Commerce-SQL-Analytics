-- Query 01: Monthly merchandise revenue and month-over-month growth for delivered orders.
-- Revenue is item price only; freight is reported separately to avoid mixing merchandise and shipping.
WITH delivered_items AS (
    SELECT
        o.order_id,
        o.order_purchase_timestamp,
        oi.price,
        oi.freight_value
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
),
monthly AS (
    SELECT
        substr(order_purchase_timestamp, 1, 7) AS month,
        ROUND(SUM(price), 2) AS merchandise_revenue,
        ROUND(SUM(freight_value), 2) AS freight_revenue,
        COUNT(DISTINCT order_id) AS delivered_orders
    FROM delivered_items
    WHERE substr(order_purchase_timestamp, 1, 7) BETWEEN '2017-01' AND '2018-08'
    GROUP BY month
),
with_growth AS (
    SELECT
        month,
        merchandise_revenue,
        freight_revenue,
        delivered_orders,
        LAG(merchandise_revenue) OVER (ORDER BY month) AS previous_month_revenue
    FROM monthly
)
SELECT
    month,
    merchandise_revenue,
    freight_revenue,
    delivered_orders,
    ROUND(
        100.0 * (merchandise_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_pct
FROM with_growth
WHERE month BETWEEN '2017-01' AND '2018-08'
ORDER BY month;
