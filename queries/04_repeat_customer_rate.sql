-- Query 04: Compare one-time and repeat customers by customer count, order volume and revenue share.
-- Uses customer_unique_id because customer_id changes from order to order for the same person.
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(oi.price) AS revenue
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_bands AS (
    SELECT
        CASE
            WHEN orders = 1 THEN 'one-time'
            WHEN orders = 2 THEN 'two orders'
            ELSE 'three or more'
        END AS order_band,
        COUNT(*) AS customers,
        SUM(orders) AS orders,
        ROUND(SUM(revenue), 2) AS merchandise_revenue
    FROM customer_orders
    GROUP BY order_band
)
SELECT
    order_band,
    customers,
    orders,
    merchandise_revenue,
    ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS customer_share_pct,
    ROUND(100.0 * merchandise_revenue / SUM(merchandise_revenue) OVER (), 2) AS revenue_share_pct
FROM customer_bands
ORDER BY
    CASE order_band
        WHEN 'one-time' THEN 1
        WHEN 'two orders' THEN 2
        ELSE 3
    END;
