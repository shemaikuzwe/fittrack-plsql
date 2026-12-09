-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V analytics: member visit ranking
-- Business question: Which members visited most often across all recorded attendance?
SELECT member_id, visit_count,
       RANK() OVER (ORDER BY visit_count DESC) AS visit_rank
FROM (
  SELECT member_id, COUNT(*) AS visit_count
  FROM attendance
  GROUP BY member_id
)
ORDER BY visit_rank, member_id;
