-- ============================================================
-- RETENTION COHORT ANALYSIS
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Assigns each customer to a monthly cohort based on their
-- first order, then tracks what percentage return in each
-- subsequent month. Output feeds a standard retention heatmap.
-- ============================================================


-- Cohort assignment: each customer's first order month
WITH customer_cohorts AS (
  SELECT
    user_id,
    DATE_TRUNC(MIN(created_at), MONTH) AS cohort_month
  FROM `bigquery-public-data.thelook_ecommerce.orders`
  WHERE status NOT IN ('Cancelled', 'Returned')
  GROUP BY user_id
),

-- All orders joined back to cohort month
customer_orders AS (
  SELECT
    o.user_id,
    c.cohort_month,
    DATE_TRUNC(o.created_at, MONTH) AS order_month
  FROM `bigquery-public-data.thelook_ecommerce.orders` o
  JOIN customer_cohorts c ON o.user_id = c.user_id
  WHERE o.status NOT IN ('Cancelled', 'Returned')
),

-- Number of months since first order (period 0 = acquisition month)
cohort_periods AS (
  SELECT
    user_id,
    cohort_month,
    order_month,
    DATE_DIFF(order_month, cohort_month, MONTH) AS period_number
  FROM customer_orders
),

-- Total customers in each cohort
cohort_size AS (
  SELECT
    cohort_month,
    COUNT(DISTINCT user_id) AS cohort_users
  FROM customer_cohorts
  GROUP BY cohort_month
),

-- Active customers per cohort per period
retention_counts AS (
  SELECT
    cohort_month,
    period_number,
    COUNT(DISTINCT user_id) AS retained_users
  FROM cohort_periods
  GROUP BY cohort_month, period_number
)

-- Final retention rate per cohort per period
SELECT
  r.cohort_month,
  r.period_number,
  r.retained_users,
  s.cohort_users,
  ROUND(100.0 * r.retained_users / s.cohort_users, 1) AS retention_rate_pct
FROM retention_counts r
JOIN cohort_size s ON r.cohort_month = s.cohort_month
ORDER BY r.cohort_month, r.period_number;
