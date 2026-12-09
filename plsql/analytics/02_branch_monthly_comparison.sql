-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V analytics: monthly branch comparison
-- Business question: How does each branch's attendance compare with its prior month?
WITH monthly_visits AS (
  SELECT branch_id, TRUNC(CAST(checkin_time AS DATE), 'MM') AS month_start,
         COUNT(*) AS visit_count
  FROM attendance
  GROUP BY branch_id, TRUNC(CAST(checkin_time AS DATE), 'MM')
)
SELECT branch_id, month_start, visit_count,
       LAG(visit_count) OVER (PARTITION BY branch_id ORDER BY month_start) AS prior_month_visits,
       visit_count - LAG(visit_count) OVER (PARTITION BY branch_id ORDER BY month_start) AS change_from_prior_month
FROM monthly_visits
ORDER BY branch_id, month_start;
