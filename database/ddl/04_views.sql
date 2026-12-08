-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV reporting views
SET ECHO ON

CREATE OR REPLACE VIEW vw_member_activity AS
SELECT m.member_id, m.full_name, b.city AS home_city, a.checkin_time,
       a.workout_type, a.duration_minutes, t.full_name AS trainer_name
FROM member m
JOIN branch b ON b.branch_id = m.branch_id
LEFT JOIN attendance a ON a.member_id = m.member_id
LEFT JOIN trainers t ON t.trainer_id = a.trainer_id;

CREATE OR REPLACE VIEW vw_daily_attendance AS
SELECT TRUNC(CAST(checkin_time AS DATE)) AS attendance_day,
       COUNT(*) AS visit_count,
       COUNT(DISTINCT member_id) AS unique_members,
       AVG(duration_minutes) AS avg_duration_minutes
FROM attendance
GROUP BY TRUNC(CAST(checkin_time AS DATE));

CREATE OR REPLACE VIEW vw_branch_directory AS
SELECT branch_id, city, city_tier, state FROM branch WITH READ ONLY;

SELECT * FROM vw_member_activity WHERE ROWNUM <= 10;
SELECT * FROM vw_daily_attendance WHERE ROWNUM <= 10;
SELECT * FROM vw_branch_directory ORDER BY branch_id;
