# Customer Cohort Analysis

SQL-based cohort analysis on a public e-commerce dataset. Two analyses: a monthly retention cohort to track how customers return over time, and a behavioural segmentation that groups customers by engagement profile and maps each cohort to a re-engagement strategy.

Built in BigQuery using the `thelook_ecommerce` public dataset — free to run, no setup required beyond a Google account.

---

## What's in here

| File | What it does |
|---|---|
| `sql/01_retention_cohorts.sql` | Monthly cohort retention — tracks what % of each acquisition cohort returns in months 1, 2, 3... Output feeds a retention heatmap |
| `sql/02_behavioural_cohorts.sql` | Segments customers into 4 cohorts (Champions, Promising, At Risk, Dormant) using recency and frequency signals |
| `sql/03_cohort_strategy.sql` | Extends the behavioural cohort with a recommended re-engagement action per customer |

---

## How to run it

1. Go to [BigQuery Sandbox](https://console.cloud.google.com/bigquery) — free, just needs a Google account
2. Open a new query tab
3. Paste any of the SQL files and run

No data download needed. The dataset (`bigquery-public-data.thelook_ecommerce`) is already available in BigQuery's public data.

---

## The analyses

### Retention cohorts

Groups customers by the month they placed their first order. For each subsequent month, tracks how many customers from that cohort placed another order.

The result is a cohort x period matrix where each cell is a retention rate. Period 0 is always 100% (acquisition month). Period 1 is the 30-day return rate, and so on.

This tells you: of all the customers acquired in January, what percentage came back in February? In March? Six months later?

### Behavioural cohorts

Scores each customer on two dimensions — recency (how long since their last order) and frequency (how many orders total) — then places them into one of four cohorts:

| Cohort | Profile |
|---|---|
| **Champions** | Recent and frequent. Your best customers. Protect them. |
| **Promising** | Recent but only bought once or twice. High potential, need a second-purchase nudge. |
| **At Risk** | Used to buy frequently, haven't recently. Win-back window is closing. |
| **Dormant** | Low recency, low frequency. Low-cost touch or suppress from main sends. |

The third query (`03_cohort_strategy.sql`) outputs each customer with their cohort and a recommended action — the layer that turns segmentation into something a CRM or marketing team can use.

---

## Tools

BigQuery · SQL · `thelook_ecommerce` public dataset
