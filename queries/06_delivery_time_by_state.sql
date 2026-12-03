-- Query 06: Rank states by average delivery time from purchase to customer delivery.
-- Missing delivery timestamps and non-delivered statuses are excluded before averaging.
WITH delivered AS (
    SELECT
        o.order_id,
        c.customer_state,
        julianday(o.order_delivered_customer_date)
            - julianday(o.order_purchase_timestamp) AS delivery_days
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_purchase_timestamp IS NOT NULL
),
state_delivery AS (
    SELECT
        customer_state,
        COUNT(*) AS delivered_orders,
        ROUND(AVG(delivery_days), 1) AS average_delivery_days,
        ROUND(
            100.0 * SUM(CASE WHEN delivery_days > 30 THEN 1 ELSE 0 END) / COUNT(*),
            2
        ) AS over_30_days_pct
    FROM delivered
    GROUP BY customer_state
),
ranked AS (
    SELECT
        customer_state,
        delivered_orders,
        average_delivery_days,
        over_30_days_pct,
        RANK() OVER (ORDER BY average_delivery_days DESC) AS slowest_rank
    FROM state_delivery
)
SELECT
    slowest_rank,
    customer_state,
    delivered_orders,
    average_delivery_days,
    over_30_days_pct
FROM ranked
ORDER BY slowest_rank;
