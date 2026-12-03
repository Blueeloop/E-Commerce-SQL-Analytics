-- Query 07: Monthly late-delivery rate with a three-month rolling average.
-- A delivery is late when the customer delivery date is after the estimated delivery date.
WITH delivered AS (
    SELECT
        o.order_id,
        substr(o.order_purchase_timestamp, 1, 7) AS month,
        CASE
            WHEN date(o.order_delivered_customer_date)
                 > date(o.order_estimated_delivery_date) THEN 1
            ELSE 0
        END AS late_order
    FROM orders AS o
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
),
monthly AS (
    SELECT
        month,
        COUNT(*) AS delivered_orders,
        SUM(late_order) AS late_orders,
        ROUND(100.0 * SUM(late_order) / COUNT(*), 2) AS late_rate_pct
    FROM delivered
    WHERE month BETWEEN '2017-01' AND '2018-08'
    GROUP BY month
),
trend AS (
    SELECT
        month,
        delivered_orders,
        late_orders,
        late_rate_pct,
        ROUND(
            AVG(late_rate_pct) OVER (
                ORDER BY month
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ),
            2
        ) AS rolling_3m_late_rate_pct
    FROM monthly
)
SELECT
    month,
    delivered_orders,
    late_orders,
    late_rate_pct,
    rolling_3m_late_rate_pct
FROM trend
WHERE month BETWEEN '2017-01' AND '2018-08'
ORDER BY month;
