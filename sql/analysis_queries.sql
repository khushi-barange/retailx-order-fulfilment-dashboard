-- =====================================================================
-- RetailX Order Fulfilment Dashboard — SQL Analysis Queries
-- =====================================================================
-- Business Question: Which Brazilian states have the weakest order
-- fulfilment performance (longest cycle times, most late deliveries),
-- and what measurable impact does late delivery have on customer
-- satisfaction (review scores)?
--
-- Database: MySQL 8.0
-- Table: cleaned_orders (99,441 rows)
-- =====================================================================


-- ---------------------------------------------------------------------
-- QUERY 1: Average Cycle Time by State (ranked slowest to fastest)
-- Answers: Which states wait longest for delivery, on average?
-- ---------------------------------------------------------------------
SELECT
    customer_state,
    COUNT(*) AS total_orders,
    ROUND(AVG(cycle_time_days), 1) AS avg_cycle_time_days
FROM cleaned_orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY customer_state
ORDER BY avg_cycle_time_days DESC;


-- ---------------------------------------------------------------------
-- QUERY 2: On-Time Delivery Rate by State (ranked worst to best)
-- Answers: Which states most often break the delivery promise?
-- ---------------------------------------------------------------------
SELECT
    customer_state,
    COUNT(*) AS total_delivered,
    SUM(on_time) AS on_time_orders,
    ROUND(SUM(on_time) / COUNT(*) * 100, 1) AS on_time_rate_pct
FROM cleaned_orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY customer_state
ORDER BY on_time_rate_pct ASC;


-- ---------------------------------------------------------------------
-- QUERY 3: Combined Worst-Performing States (cycle time + on-time rate)
-- Answers: The headline "priority states" list, filtered to exclude
-- low-volume states that would skew rankings with small sample sizes.
-- ---------------------------------------------------------------------
SELECT
    customer_state,
    COUNT(*) AS total_delivered,
    ROUND(AVG(cycle_time_days), 1) AS avg_cycle_time_days,
    ROUND(SUM(on_time) / COUNT(*) * 100, 1) AS on_time_rate_pct
FROM cleaned_orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY customer_state
HAVING total_delivered >= 50
ORDER BY on_time_rate_pct ASC, avg_cycle_time_days DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- QUERY 4: Review Score Impact — On-Time vs Late (overall)
-- Answers: Does lateness actually cost the business in satisfaction?
-- ---------------------------------------------------------------------
SELECT
    CASE WHEN on_time = 1 THEN 'On-Time' ELSE 'Late' END AS delivery_status,
    COUNT(*) AS order_count,
    ROUND(AVG(CAST(review_score AS DECIMAL(3,1))), 2) AS avg_review_score
FROM cleaned_orders
WHERE order_delivered_customer_date IS NOT NULL
  AND review_score REGEXP '^[0-9]+(\\.[0-9]+)?$'   -- excludes 'No Review' text rows
GROUP BY delivery_status;


-- ---------------------------------------------------------------------
-- QUERY 5: Review Score Impact by State (On-Time vs Late, per state)
-- Answers: Where does lateness hurt satisfaction most?
-- ---------------------------------------------------------------------
SELECT
    customer_state,
    ROUND(AVG(CASE WHEN on_time = 1 THEN CAST(review_score AS DECIMAL(3,1)) END), 2) AS avg_score_on_time,
    ROUND(AVG(CASE WHEN on_time = 0 THEN CAST(review_score AS DECIMAL(3,1)) END), 2) AS avg_score_late,
    ROUND(
      AVG(CASE WHEN on_time = 1 THEN CAST(review_score AS DECIMAL(3,1)) END) -
      AVG(CASE WHEN on_time = 0 THEN CAST(review_score AS DECIMAL(3,1)) END), 2
    ) AS score_gap
FROM cleaned_orders
WHERE order_delivered_customer_date IS NOT NULL
  AND review_score REGEXP '^[0-9]+(\\.[0-9]+)?$'
GROUP BY customer_state
ORDER BY score_gap DESC;


-- ---------------------------------------------------------------------
-- QUERY 6: Order Volume by State (business-weight context)
-- Answers: Which states actually matter by volume — used to avoid
-- misreading small, noisy states as investment priorities.
-- ---------------------------------------------------------------------
SELECT
    customer_state,
    COUNT(*) AS total_orders,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM cleaned_orders), 2) AS pct_of_total_orders
FROM cleaned_orders
GROUP BY customer_state
ORDER BY total_orders DESC;


-- ---------------------------------------------------------------------
-- QUERY 7: Fulfilment Trend Over Time (monthly)
-- Answers: Is fulfilment performance improving or declining over time?
-- ---------------------------------------------------------------------
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(*) AS total_delivered,
    ROUND(AVG(cycle_time_days), 1) AS avg_cycle_time_days,
    ROUND(SUM(on_time) / COUNT(*) * 100, 1) AS on_time_rate_pct
FROM cleaned_orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY order_month
ORDER BY order_month;


-- =====================================================================
-- KEY FINDINGS SUMMARY (from query results, dated 2026-08-01)
-- =====================================================================
-- - Priority states: RJ and BA — high order volume (12.9% and 3.4% of
--   total) combined with below-average on-time rates (86.5%, 86.0%)
--   and above-average cycle times (15.3, 19.3 days).
-- - SP is the benchmark state: 42% of all volume, 94.1% on-time,
--   8.7-day average cycle time.
-- - Late deliveries score 2.57 stars on average vs. 4.29 for on-time
--   deliveries — a 1.72-star gap, the strongest evidence that
--   fulfilment delays directly damage customer satisfaction.
-- - On-time rate trended upward through mid-2018 (peak ~98.6% in
--   Jun 2018) but declined again by August 2018 (89.6%) — recent
--   gains are not yet stable.
-- =====================================================================
