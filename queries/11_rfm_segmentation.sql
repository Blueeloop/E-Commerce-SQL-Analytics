-- Query 11: Build RFM scores and group customers into actionable value segments.
-- Recency, frequency and monetary scores use NTILE(4); 4 is the best score in each dimension.
WITH customer_value AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
reference AS (
    SELECT MAX(order_purchase_timestamp) AS max_purchase
    FROM orders
    WHERE order_status = 'delivered'
),
rfm AS (
    SELECT
        c.customer_unique_id,
        CAST(julianday(r.max_purchase) - julianday(c.last_purchase) AS INTEGER) AS recency_days,
        c.frequency,
        c.monetary,
        NTILE(4) OVER (ORDER BY julianday(c.last_purchase) ASC) AS recency_score,
        CASE
            WHEN c.frequency >= 4 THEN 4
            WHEN c.frequency = 3 THEN 3
            WHEN c.frequency = 2 THEN 2
            ELSE 1
        END AS frequency_score,
        NTILE(4) OVER (ORDER BY c.monetary DESC) AS monetary_score
    FROM customer_value AS c
    CROSS JOIN reference AS r
),
segmented AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        recency_score,
        frequency_score,
        monetary_score,
        CASE
            WHEN frequency_score >= 2 AND recency_score >= 3 AND monetary_score >= 3
                THEN 'Champions'
            WHEN frequency_score >= 2 AND recency_score >= 3
                THEN 'Loyal'
            WHEN frequency_score = 1 AND recency_score >= 3
                THEN 'New / promising'
            WHEN recency_score = 2
                THEN 'At risk'
            ELSE 'Hibernating'
        END AS rfm_segment
    FROM rfm
)
SELECT
    rfm_segment,
    COUNT(*) AS customers,
    ROUND(SUM(monetary), 2) AS merchandise_revenue,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS customer_share_pct,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 2) AS revenue_share_pct
FROM segmented
GROUP BY rfm_segment
ORDER BY merchandise_revenue DESC;
