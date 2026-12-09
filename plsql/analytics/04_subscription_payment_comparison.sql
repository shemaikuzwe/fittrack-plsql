-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V analytics: payment comparison
-- Business question: Which subscriptions' collected payment differs from peers on the same plan?
WITH subscription_totals AS (
  SELECT s.subscription_id, s.plan_id, s.member_id, SUM(p.amount) AS total_paid
  FROM subscription s JOIN payment p ON p.subscription_id = s.subscription_id
  GROUP BY s.subscription_id, s.plan_id, s.member_id
)
SELECT subscription_id, plan_id, member_id, total_paid,
       AVG(total_paid) OVER (PARTITION BY plan_id) AS plan_average_paid,
       total_paid - AVG(total_paid) OVER (PARTITION BY plan_id) AS difference_from_plan_average
FROM subscription_totals
ORDER BY plan_id, total_paid DESC;
