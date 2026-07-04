-- ============================================================
-- BEHAVIOURAL COHORT SEGMENTATION
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Segments customers into 4 behavioural cohorts using recency
-- and frequency signals. Each cohort represents a distinct
-- engagement profile and maps to a different re-engagement
-- strategy.
--
-- Cohorts:
--   Champions  — recent and frequent buyers
--   Promising  — recent but infrequent, high growth potential
--   At Risk    — previously frequent, not buying recently
--   Dormant    — low recency and low frequency
-- ============================================================


WITH rfm_base AS (

  -- Step 1: Calculate recency, frequency, and spend per customer
  SELECT
    user_id,
    DATE_DIFF(CURRENT_DATE(), DATE(MAX(created_at)), DAY) AS days_since_last_order,
    COUNT(DISTINCT order_id)                               AS total_orders,
    ROUND(SUM(sale_price), 2)                              AS total_spend
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  WHERE status NOT IN ('Cancelled', 'Returned')
  GROUP BY user_id

),

rfm_scores AS (

  -- Step 2: Score recency and frequency into quartiles
  -- Higher score = better (recency scored in reverse: lower days = higher score)
  SELECT
    user_id,
    days_since_last_order,
    total_orders,
    total_spend,
    NTILE(4) OVER (ORDER BY days_since_last_order DESC) AS recency_score,
    NTILE(4) OVER (ORDER BY total_orders ASC)           AS frequency_score
  FROM rfm_base

),

cohort_assignment AS (

  -- Step 3: Assign cohort based on recency and frequency score combination
  SELECT
    user_id,
    days_since_last_order,
    total_orders,
    total_spend,
    recency_score,
    frequency_score,
    CASE
      WHEN recency_score >= 3 AND frequency_score >= 3 THEN 'Champions'
      WHEN recency_score >= 3 AND frequency_score <  3 THEN 'Promising'
      WHEN recency_score <  3 AND frequency_score >= 3 THEN 'At Risk'
      ELSE                                                   'Dormant'
    END AS cohort
  FROM rfm_scores

)

-- Final: cohort summary with size, behaviour profile, and revenue contribution
SELECT
  cohort,
  COUNT(user_id)                             AS customer_count,
  ROUND(AVG(days_since_last_order), 0)       AS avg_days_since_last_order,
  ROUND(AVG(total_orders), 1)                AS avg_orders,
  ROUND(AVG(total_spend), 2)                 AS avg_spend_per_customer,
  ROUND(SUM(total_spend), 2)                 AS total_cohort_revenue
FROM cohort_assignment
GROUP BY cohort
ORDER BY total_cohort_revenue DESC;
