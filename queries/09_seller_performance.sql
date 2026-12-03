-- Query 09: Rank sellers by delivered revenue and show review quality and late-delivery rates.
-- Seller-order and seller-review aggregates are built separately to avoid duplicating revenue.
WITH seller_orders AS (
    SELECT
        oi.seller_id,
        oi.order_id,
        SUM(oi.price) AS merchandise_revenue,
        SUM(oi.freight_value) AS freight_revenue,
        COUNT(*) AS items_sold
    FROM order_items AS oi
    JOIN orders AS o
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id, oi.order_id
),
seller_revenue AS (
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS delivered_orders,
        SUM(items_sold) AS items_sold,
        ROUND(SUM(merchandise_revenue), 2) AS merchandise_revenue,
        ROUND(SUM(freight_revenue), 2) AS freight_revenue
    FROM seller_orders
    GROUP BY seller_id
),
review_scores AS (
    SELECT
        order_id,
        AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
),
seller_reviews AS (
    SELECT
        so.seller_id,
        ROUND(AVG(r.review_score), 2) AS average_review_score,
        COUNT(r.review_score) AS reviewed_orders
    FROM (SELECT DISTINCT seller_id, order_id FROM seller_orders) AS so
    LEFT JOIN review_scores AS r
        ON r.order_id = so.order_id
    GROUP BY so.seller_id
),
seller_delivery AS (
    SELECT
        seller_id,
        ROUND(
            100.0 * SUM(is_late) / COUNT(*),
            2
        ) AS late_delivery_pct
    FROM (
        SELECT DISTINCT
            oi.seller_id,
            o.order_id,
            CASE
                WHEN date(o.order_delivered_customer_date)
                     > date(o.order_estimated_delivery_date) THEN 1
                ELSE 0
            END AS is_late
        FROM order_items AS oi
        JOIN orders AS o
            ON o.order_id = oi.order_id
        WHERE o.order_status = 'delivered'
          AND o.order_delivered_customer_date IS NOT NULL
          AND o.order_estimated_delivery_date IS NOT NULL
    )
    GROUP BY seller_id
),
ranked AS (
    SELECT
        r.seller_id,
        r.delivered_orders,
        r.items_sold,
        r.merchandise_revenue,
        rv.average_review_score,
        rv.reviewed_orders,
        d.late_delivery_pct,
        RANK() OVER (ORDER BY r.merchandise_revenue DESC) AS revenue_rank
    FROM seller_revenue AS r
    LEFT JOIN seller_reviews AS rv
        ON rv.seller_id = r.seller_id
    LEFT JOIN seller_delivery AS d
        ON d.seller_id = r.seller_id
)
SELECT
    revenue_rank,
    seller_id,
    delivered_orders,
    items_sold,
    merchandise_revenue,
    average_review_score,
    reviewed_orders,
    late_delivery_pct
FROM ranked
ORDER BY revenue_rank
LIMIT 20;
