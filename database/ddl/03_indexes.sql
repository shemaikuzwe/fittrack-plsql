-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV indexes
SET ECHO ON

CREATE INDEX idx_member_branch_id ON member(branch_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_subscription_member_id ON subscription(member_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_subscription_plan_id ON subscription(plan_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_payment_subscription_id ON payment(subscription_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_attendance_member_id ON attendance(member_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_attendance_branch_id ON attendance(branch_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_attendance_trainer_id ON attendance(trainer_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_alerts_member_id ON alerts(member_id) TABLESPACE fittrack_idx;
CREATE INDEX idx_attendance_member_time ON attendance(member_id, checkin_time) TABLESPACE fittrack_idx;
CREATE INDEX idx_subscription_member_start ON subscription(member_id, start_date) TABLESPACE fittrack_idx;
-- Names are not unique identities; do not impose uniqueness on names or join dates.
CREATE INDEX idx_member_upper_name ON member(UPPER(full_name)) TABLESPACE fittrack_idx;

-- -- Demonstration query: compare DBMS_XPLAN output before/after indexes.
-- -- Run the SELECT, inspect plan with DBMS_XPLAN.DISPLAY_CURSOR, create indexes,
-- -- gather statistics, then rerun. Avoid EXPLAIN PLAN as a substitute for actual data.
-- SELECT /*+ gather_plan_statistics */ checkin_id, checkin_time
-- FROM attendance
-- WHERE member_id = 'MBR-005003'
-- ORDER BY checkin_time;
-- SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
