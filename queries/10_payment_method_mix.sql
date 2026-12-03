-- Query 10: Compare payment methods by delivered-order value, order count and average payment size.
-- Payments are summed per order first because one order can have multiple payment rows.
WITH delivered_orders AS (
    SELECT order_id
    FROM orders
    WHERE order_status = 'delivered'
),
delivered_payments AS (
    SELECT
        p.order_id,
        p.payment_type,
        SUM(p.payment_value) AS payment_value
    FROM order_payments AS p
    JOIN delivered_orders AS d
        ON d.order_id = p.order_id
    GROUP BY p.order_id, p.payment_type
),
payment_totals AS (
    SELECT
        payment_type,
        COUNT(*) AS delivered_orders,
        ROUND(SUM(payment_value), 2) AS payment_value,
        ROUND(AVG(payment_value), 2) AS average_payment_value
    FROM delivered_payments
    GROUP BY payment_type
),
ranked AS (
    SELECT
        payment_type,
        delivered_orders,
        payment_value,
        average_payment_value,
        RANK() OVER (ORDER BY payment_value DESC) AS value_rank,
        ROUND(
            100.0 * payment_value / SUM(payment_value) OVER (),
            2
        ) AS value_share_pct
    FROM payment_totals
)
SELECT
    value_rank,
    payment_type,
    delivered_orders,
    payment_value,
    average_payment_value,
    value_share_pct
FROM ranked
ORDER BY value_rank;
