-- Query 15: Compare observed customer value by state using revenue per unique customer.
-- This is historical value per customer, not a predictive lifetime-value model.
WITH customer_value AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(oi.price) AS revenue
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_state
),
state_value AS (
    SELECT
        customer_state,
        COUNT(*) AS customers,
        SUM(orders) AS orders,
        ROUND(SUM(revenue), 2) AS merchandise_revenue,
        ROUND(AVG(orders), 2) AS average_orders_per_customer,
        ROUND(AVG(revenue), 2) AS observed_value_per_customer
    FROM customer_value
    GROUP BY customer_state
),
ranked AS (
    SELECT
        customer_state,
        customers,
        orders,
        merchandise_revenue,
        average_orders_per_customer,
        observed_value_per_customer,
        RANK() OVER (ORDER BY observed_value_per_customer DESC) AS value_rank
    FROM state_value
    WHERE customers >= 100
)
SELECT
    value_rank,
    customer_state,
    customers,
    orders,
    merchandise_revenue,
    average_orders_per_customer,
    observed_value_per_customer
FROM ranked
ORDER BY value_rank;
