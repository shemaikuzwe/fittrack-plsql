-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI install in dependency order
-- Prerequisite: database/ddl/06_phase6_security.sql has been run.
SET ECHO ON
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@functions/05_fn_day_is_locked.sql
@functions/06_fn_dml_decision.sql
@procedures/04_prc_log_attempt.sql
@procedures/05_prc_guard_dml.sql
@triggers/01_trg_guards.sql
@triggers/02_trg_attendance_compound.sql
SHOW ERRORS FUNCTION fn_day_is_locked
SHOW ERRORS FUNCTION fn_dml_decision
SHOW ERRORS PROCEDURE prc_log_attempt
SHOW ERRORS PROCEDURE prc_guard_dml
SHOW ERRORS TRIGGER trg_guard_member
SHOW ERRORS TRIGGER trg_guard_subscription
SHOW ERRORS TRIGGER trg_guard_payment
SHOW ERRORS TRIGGER trg_guard_alerts
SHOW ERRORS TRIGGER trg_guard_attendance
