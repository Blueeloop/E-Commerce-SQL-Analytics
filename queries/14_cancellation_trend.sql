-- Query 14: Track monthly cancellation and unavailable-order rates with a three-month rolling average.
-- Rates use all orders in the month as the denominator, not only delivered orders.
WITH monthly_orders AS (
    SELECT
        substr(order_purchase_timestamp, 1, 7) AS month,
        COUNT(*) AS orders,
        SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS canceled_orders,
        SUM(CASE WHEN order_status = 'unavailable' THEN 1 ELSE 0 END) AS unavailable_orders
    FROM orders
    WHERE substr(order_purchase_timestamp, 1, 7) BETWEEN '2017-01' AND '2018-08'
    GROUP BY month
),
rates AS (
    SELECT
        month,
        orders,
        canceled_orders,
        unavailable_orders,
        ROUND(100.0 * canceled_orders / orders, 2) AS canceled_rate_pct,
        ROUND(100.0 * unavailable_orders / orders, 2) AS unavailable_rate_pct
    FROM monthly_orders
),
trend AS (
    SELECT
        month,
        orders,
        canceled_orders,
        unavailable_orders,
        canceled_rate_pct,
        unavailable_rate_pct,
        ROUND(
            AVG(canceled_rate_pct) OVER (
                ORDER BY month
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ),
            2
        ) AS rolling_3m_canceled_rate_pct
    FROM rates
)
SELECT
    month,
    orders,
    canceled_orders,
    canceled_rate_pct,
    unavailable_orders,
    unavailable_rate_pct,
    rolling_3m_canceled_rate_pct
FROM trend
WHERE month BETWEEN '2017-01' AND '2018-08'
ORDER BY month;
