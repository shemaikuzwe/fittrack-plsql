-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI audit-log queries

SELECT m.member_id,m.full_name,s.subscription_id,p.amount,p.method
FROM member m JOIN subscription s ON s.member_id=m.member_id JOIN payment p ON p.subscription_id=s.subscription_id
WHERE ROWNUM <= 25;
SELECT * FROM vw_daily_attendance ORDER BY attendance_day;
SELECT member_id,COUNT(*) visits FROM attendance GROUP BY member_id HAVING COUNT(*) >= 20 ORDER BY visits DESC;
SELECT m.member_id,m.full_name FROM member m WHERE EXISTS (SELECT 1 FROM attendance a WHERE a.member_id=m.member_id AND a.duration_minutes > 100);
SELECT * FROM vw_branch_directory ORDER BY city,branch_id;
