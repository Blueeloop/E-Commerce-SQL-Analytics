-- Query 05: Monthly acquisition cohorts and customer retention for the first six months.
-- Only cohorts with at least 100 customers are shown to keep the retention curve readable.
WITH customer_first_order AS (
    SELECT
        c.customer_unique_id,
        MIN(substr(o.order_purchase_timestamp, 1, 7)) AS cohort_month
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_months AS (
    SELECT DISTINCT
        c.customer_unique_id,
        substr(o.order_purchase_timestamp, 1, 7) AS order_month
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),
cohort_activity AS (
    SELECT
        f.cohort_month,
        (
            CAST(substr(m.order_month, 1, 4) AS INTEGER) * 12
            + CAST(substr(m.order_month, 6, 2) AS INTEGER)
        ) - (
            CAST(substr(f.cohort_month, 1, 4) AS INTEGER) * 12
            + CAST(substr(f.cohort_month, 6, 2) AS INTEGER)
        ) AS month_index,
        m.customer_unique_id
    FROM customer_first_order AS f
    JOIN customer_months AS m
        ON m.customer_unique_id = f.customer_unique_id
),
cohort_size AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_customers
    FROM customer_first_order
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    a.month_index,
    COUNT(DISTINCT a.customer_unique_id) AS active_customers,
    s.cohort_customers,
    ROUND(
        100.0 * COUNT(DISTINCT a.customer_unique_id) / s.cohort_customers,
        2
    ) AS retention_pct
FROM cohort_activity AS a
JOIN cohort_size AS s
    ON s.cohort_month = a.cohort_month
WHERE a.month_index BETWEEN 0 AND 6
  AND s.cohort_customers >= 100
GROUP BY a.cohort_month, a.month_index, s.cohort_customers
ORDER BY a.cohort_month, a.month_index;
