-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V analytics: running attendance minutes
-- Business question: How do members accumulate training time over their visit history?
SELECT member_id, checkin_time, checkin_id, duration_minutes,
       SUM(duration_minutes) OVER (
         PARTITION BY member_id ORDER BY checkin_time, checkin_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_minutes
FROM attendance
ORDER BY member_id, checkin_time, checkin_id;
