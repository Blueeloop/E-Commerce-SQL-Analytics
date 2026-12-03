# Analysis Notes and Assumptions

## Data source

- Dataset: Olist Brazilian E-Commerce Public Dataset.
- Source: `https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce`.
- Currency: Brazilian reais (BRL, `R$`). No currency conversion is applied.
- Coverage: orders from September 2016 to October 2018. The analysis window is January 2017 to August 2018 because 2016 and the final months are too sparse for stable comparisons.

## Revenue definition

- `merchandise_revenue` is the sum of `order_items.price` for delivered orders.
- Freight is reported separately as `freight_revenue` where relevant and is not added to merchandise revenue.
- Payment-method values use `order_payments.payment_value`, which is the amount paid rather than the item price.
- Cancelled, unavailable, shipped, invoiced, processing, created and approved orders are excluded from revenue and delivery metrics unless a query explicitly studies those statuses.

## Join and duplicate controls

- `order_items` can contain multiple rows per order, so revenue is summed at the intended grain before joining to other one-to-many tables.
- `order_payments` can contain multiple rows per order, so payment values are summed per order before aggregation.
- `order_reviews` can contain multiple rows per order, so review scores are averaged per order before joining to revenue.
- Seller metrics use distinct seller-order pairs for late-delivery and review calculations.
- State revenue is first aggregated per order-state, then summed by state.

## Customer definitions

- `customer_id` is an order-level identifier.
- `customer_unique_id` identifies the person across orders and is used for repeat-purchase, cohort and RFM analysis.
- Observed value per customer is historical delivered merchandise revenue divided by unique customers. It is not a predictive lifetime-value model.

## Delivery definitions

- A delivery is late when the calendar date of `order_delivered_customer_date` is after `order_estimated_delivery_date`.
- Delivery time is measured from `order_purchase_timestamp` to `order_delivered_customer_date`.
- Early means the delivery date is before the estimate; on time means the dates match; late means the delivery date is after the estimate.

## Limitations

- The data is observational. The results describe associations, not causal effects.
- Olist has very few repeat customers, so cohort retention and RFM segments are sparse by construction.
- Later acquisition cohorts have less time to generate repeat orders; cohort comparisons should account for observation window length.
- Review scores are aggregated per order because multiple review rows can exist.
- The dataset ends in 2018; conclusions should not be treated as current market estimates.
- Product-category labels are translated to English where a translation exists; missing categories remain `unknown`.
