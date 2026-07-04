-- ============================================================
-- COHORT RE-ENGAGEMENT STRATEGY MAPPING
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Extends the behavioural cohort output with recommended
-- re-engagement actions per cohort. This is the layer that
-- turns the segmentation into something a marketing or CRM
-- team can act on.
-- ============================================================


WITH rfm_base AS (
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
  SELECT
    user_id,
    days_since_last_order,
    total_orders,
    total_spend,
    CASE
      WHEN recency_score >= 3 AND frequency_score >= 3 THEN 'Champions'
      WHEN recency_score >= 3 AND frequency_score <  3 THEN 'Promising'
      WHEN recency_score <  3 AND frequency_score >= 3 THEN 'At Risk'
      ELSE                                                   'Dormant'
    END AS cohort
  FROM rfm_scores
)

-- Customer-level output with cohort, profile, and recommended action
SELECT
  user_id,
  cohort,
  days_since_last_order,
  total_orders,
  total_spend,
  CASE cohort
    WHEN 'Champions' THEN 'Loyalty reward or early access offer — protect and grow this segment'
    WHEN 'Promising'  THEN 'Second purchase incentive — nudge toward repeat behaviour'
    WHEN 'At Risk'    THEN 'Win-back campaign — act before they fully lapse'
    WHEN 'Dormant'    THEN 'Low-cost reactivation touch or suppress from main sends'
  END AS recommended_action
FROM cohort_assignment
ORDER BY cohort, days_since_last_order;
