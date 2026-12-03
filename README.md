# E-Commerce SQL Analytics

A SQL case study on the Olist Brazilian e-commerce dataset. The project loads the source CSVs into SQLite, runs 15 business queries built with CTEs and window functions, and documents the revenue, retention and delivery signals behind the results.

## Research question

What are the top revenue, retention and delivery drivers in an e-commerce business?

## Data at a glance

| Metric | Value |
|---|---:|
| Delivered orders | 96,478 |
| Delivered merchandise revenue | R$13.22m |
| Unique customers | 93,358 |
| Average order value | R$137.04 |
| Analysis window | Jan 2017-Aug 2018 |
| States in the data | 27 |
| Sellers | 3,095 |

The dataset covers September 2016 to October 2018. The analysis focuses on January 2017 to August 2018 because the first and last months are too sparse for stable comparisons. Revenue is merchandise value from delivered orders; freight is reported separately.

## Bottom line

Revenue is concentrated in Sao Paulo and a small set of categories, but repeat purchase is structurally weak: 97% of customers appear only once, and month-1 cohort retention is below 1%. Delivery is the clearest service signal associated with satisfaction: late orders average a 2.27 review score versus 4.29 for early orders. The practical read is to protect the core SP/RJ/MG and health-beauty/watches demand while fixing delivery reliability in slower states, rather than assuming repeat purchase will carry growth.

## Key findings

### Revenue drivers

- **Geography is concentrated.** Sao Paulo (38.3%), Rio de Janeiro (13.3%) and Minas Gerais (11.7%) account for **63.4%** of delivered merchandise revenue.
- **Category demand is broad but led by a few groups.** Health and beauty (9.3%), watches and gifts (8.8%), bed and bath (7.7%), sports and leisure (7.2%) and computers and accessories (6.7%) make up **39.8%** of revenue.
- **November 2017 was the highest-revenue month** at R$987.8k, followed by May 2018 at R$977.5k.
- **Growth is concentrated in the same categories.** From January-August 2017 to January-August 2018, health and beauty added R$512.2k (+210%), watches and gifts added R$486.7k (+242%) and sports and leisure added R$300.4k (+139%).
- **Assortment has a long tail.** The top 20 products generate only **5.45%** of revenue; 8,352 of 32,216 sold products are needed to reach 80% of revenue.

### Retention

- **97.0% of customers are one-time buyers.** Only 2.8% buy twice and 0.2% buy three or more times.
- **Repeat customers contribute 5.5% of revenue** (4.8% from two orders and 0.7% from three or more).
- **Cohort retention is very low.** Weighted month-1 retention is **0.48%**, falling to 0.23% by month 6.
- **RFM confirms the one-time pattern.** 48% of customers are recent one-time buyers, 50% sit in at-risk or hibernating groups, and loyal or champion segments are only 1.65% of customers.
- Retention is therefore an opportunity in this dataset, not an existing growth driver.

### Delivery and service

- **Most deliveries beat the estimate.** 91.9% arrive early, 1.3% arrive on the estimated date and **6.8% arrive late**.
- **Late delivery is associated with much lower review scores.** Late orders average **2.27** versus **4.29** for early orders. The late group also has a slightly higher average order value (R$150.89 vs R$136.06), so the satisfaction gap is not explained by cheaper orders.
- **The slowest states are mostly in the North and Northeast.** Average delivery time is 29.4 days in RR, 27.2 in AP, 26.4 in AM, 24.5 in AL and 23.8 in PA.
- **Late delivery spikes are visible.** The late rate reached 19.0% in March 2018, 14.1% in February 2018 and 12.4% in November 2017.
- **Payment mix is card-heavy.** Credit cards account for **78.5%** of delivered-order payment value, followed by boleto at 18.0%, vouchers at 2.2% and debit cards at 1.4%.
- **Seller quality varies among revenue leaders.** Some top-10 sellers have late-delivery rates near 10%, so revenue rank alone is not a service-quality signal.

## ERD

The full entity relationship diagram is in [`docs/erd.md`](docs/erd.md).

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    ORDERS ||--o{ ORDER_PAYMENTS : paid_by
    ORDERS ||--o{ ORDER_REVIEWS : receives
    PRODUCTS ||--o{ ORDER_ITEMS : appears_in
    SELLERS ||--o{ ORDER_ITEMS : fulfills
    PRODUCT_CATEGORY_TRANSLATION ||--o{ PRODUCTS : translates
```

## Query catalog

Each query is in [`queries/`](queries/) and writes a CSV to [`reports/query_outputs/`](reports/query_outputs/). The generated preview is in [`reports/query_results.md`](reports/query_results.md).

| # | Business question | SQL technique | Query |
|---:|---|---|---|
| 01 | How did monthly merchandise revenue grow? | `LAG()` for month-over-month growth | [`01_monthly_revenue_growth.sql`](queries/01_monthly_revenue_growth.sql) |
| 02 | Which states generate the most revenue? | `RANK()` and window share | [`02_revenue_by_state.sql`](queries/02_revenue_by_state.sql) |
| 03 | Which categories lead on revenue and order volume? | CTEs, aggregation, `RANK()` | [`03_category_performance.sql`](queries/03_category_performance.sql) |
| 04 | How much do repeat customers matter? | Customer-level aggregation and window shares | [`04_repeat_customer_rate.sql`](queries/04_repeat_customer_rate.sql) |
| 05 | How well do acquisition cohorts retain customers? | Cohort CTEs and month-index logic | [`05_cohort_retention.sql`](queries/05_cohort_retention.sql) |
| 06 | Which states have the slowest deliveries? | Date arithmetic and `RANK()` | [`06_delivery_time_by_state.sql`](queries/06_delivery_time_by_state.sql) |
| 07 | How is the late-delivery rate trending? | Rolling 3-month `AVG()` window | [`07_late_delivery_trend.sql`](queries/07_late_delivery_trend.sql) |
| 08 | How does delivery timing relate to reviews and order value? | Bucketed CTEs and window share | [`08_delivery_review_impact.sql`](queries/08_delivery_review_impact.sql) |
| 09 | Which sellers combine revenue with good service? | Multi-CTE seller aggregation and `RANK()` | [`09_seller_performance.sql`](queries/09_seller_performance.sql) |
| 10 | What is the payment-method mix? | Order-level payment aggregation and `RANK()` | [`10_payment_method_mix.sql`](queries/10_payment_method_mix.sql) |
| 11 | Which customer value segments exist? | `NTILE(4)` RFM scoring | [`11_rfm_segmentation.sql`](queries/11_rfm_segmentation.sql) |
| 12 | How concentrated is product revenue? | Cumulative `SUM()` window | [`12_product_revenue_concentration.sql`](queries/12_product_revenue_concentration.sql) |
| 13 | Which categories grew most year over year? | Matched-period CTEs and `RANK()` | [`13_category_yoy_growth.sql`](queries/13_category_yoy_growth.sql) |
| 14 | How are cancellations and unavailable orders trending? | Monthly rates and rolling window | [`14_cancellation_trend.sql`](queries/14_cancellation_trend.sql) |
| 15 | What is observed customer value by state? | Customer-level CTEs and `RANK()` | [`15_state_customer_value.sql`](queries/15_state_customer_value.sql) |

## Quick start

```bash
py -3 -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
py -3 scripts/download_data.py
py -3 scripts/build_database.py
py -3 scripts/run_queries.py
```

`download_data.py` downloads the Olist dataset from the Kaggle API endpoint. If that endpoint is unavailable, download the dataset manually and place the nine CSVs in `data/raw/`, then run the build and query scripts.

The raw CSVs and the local SQLite database are ignored by git; the download and build scripts reproduce them. The generated query CSVs and the preview report are committed for review.

## Repository contents

| Path | Purpose |
|---|---|
| `data/raw/` | Downloaded Olist CSVs (ignored by git). |
| `data/olist.sqlite` | Local SQLite database (ignored by git). |
| `queries/` | 15 business queries with one-line explanations. |
| `scripts/download_data.py` | Downloads and extracts the Kaggle dataset. |
| `scripts/build_database.py` | Loads CSVs into SQLite and creates indexes. |
| `scripts/run_queries.py` | Runs every query and writes result CSVs. |
| `reports/query_results.md` | Query previews and row counts. |
| `reports/query_outputs/` | Full CSV output for each query. |
| `docs/erd.md` | Entity relationship diagram and relationship notes. |
| `docs/analysis-notes.md` | Revenue definitions, assumptions and limitations. |

## Data source

Olist Brazilian E-Commerce Public Dataset: `https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce`.

## Limitations

- The analysis is observational; the findings are associations, not causal effects.
- The dataset ends in 2018 and should not be read as a current market estimate.
- Repeat-purchase and cohort results are sparse because Olist customers mostly buy once.
- Later cohorts have less time to generate repeat orders.
- Multiple reviews per order are averaged to one score per order before joining.
- Revenue uses item price, not payment value; payment-mix findings use payment value separately.
