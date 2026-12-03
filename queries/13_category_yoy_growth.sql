-- Query 13: Compare January-August 2017 and 2018 category revenue to find the largest absolute growth categories.
-- Matching months avoids the partial-year distortion from comparing full 2017 with a truncated 2018.
WITH delivered_items AS (
    SELECT
        CAST(substr(o.order_purchase_timestamp, 1, 4) AS INTEGER) AS order_year,
        CAST(substr(o.order_purchase_timestamp, 6, 2) AS INTEGER) AS order_month,
        COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
        oi.price
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    LEFT JOIN products AS p
        ON p.product_id = oi.product_id
    LEFT JOIN product_category_translation AS t
        ON t.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
      AND CAST(substr(o.order_purchase_timestamp, 6, 2) AS INTEGER) <= 8
      AND CAST(substr(o.order_purchase_timestamp, 1, 4) AS INTEGER) IN (2017, 2018)
),
category_year AS (
    SELECT
        category,
        order_year,
        SUM(price) AS revenue
    FROM delivered_items
    GROUP BY category, order_year
),
pivoted AS (
    SELECT
        category,
        SUM(CASE WHEN order_year = 2017 THEN revenue ELSE 0 END) AS revenue_2017,
        SUM(CASE WHEN order_year = 2018 THEN revenue ELSE 0 END) AS revenue_2018
    FROM category_year
    GROUP BY category
),
growth AS (
    SELECT
        category,
        ROUND(revenue_2017, 2) AS revenue_jan_aug_2017,
        ROUND(revenue_2018, 2) AS revenue_jan_aug_2018,
        ROUND(revenue_2018 - revenue_2017, 2) AS absolute_growth,
        ROUND(
            100.0 * (revenue_2018 - revenue_2017) / NULLIF(revenue_2017, 0),
            2
        ) AS yoy_growth_pct,
        RANK() OVER (ORDER BY (revenue_2018 - revenue_2017) DESC) AS absolute_growth_rank
    FROM pivoted
    WHERE revenue_2017 >= 1000 OR revenue_2018 >= 1000
)
SELECT
    absolute_growth_rank,
    category,
    revenue_jan_aug_2017,
    revenue_jan_aug_2018,
    absolute_growth,
    yoy_growth_pct
FROM growth
ORDER BY absolute_growth_rank
LIMIT 20;
