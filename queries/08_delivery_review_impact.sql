-- Query 08: Measure how early, on-time and late delivery relate to order value and review scores.
-- Reviews are aggregated to one score per order before joining so multiple reviews cannot inflate revenue.
WITH delivered_orders AS (
    SELECT
        o.order_id,
        julianday(date(o.order_delivered_customer_date))
            - julianday(date(o.order_estimated_delivery_date)) AS days_vs_estimate
    FROM orders AS o
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
),
order_value AS (
    SELECT
        o.order_id,
        SUM(oi.price) AS merchandise_revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
),
review_scores AS (
    SELECT
        order_id,
        AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
),
bucketed AS (
    SELECT
        CASE
            WHEN d.days_vs_estimate < 0 THEN 'early'
            WHEN d.days_vs_estimate = 0 THEN 'on time'
            ELSE 'late'
        END AS delivery_bucket,
        COUNT(*) AS delivered_orders,
        ROUND(AVG(v.merchandise_revenue), 2) AS average_order_value,
        ROUND(AVG(r.review_score), 2) AS average_review_score
    FROM delivered_orders AS d
    JOIN order_value AS v
        ON v.order_id = d.order_id
    LEFT JOIN review_scores AS r
        ON r.order_id = d.order_id
    GROUP BY delivery_bucket
)
SELECT
    delivery_bucket,
    delivered_orders,
    average_order_value,
    average_review_score,
    ROUND(100.0 * delivered_orders / SUM(delivered_orders) OVER (), 2) AS order_share_pct
FROM bucketed
ORDER BY
    CASE delivery_bucket
        WHEN 'early' THEN 1
        WHEN 'on time' THEN 2
        ELSE 3
    END;
