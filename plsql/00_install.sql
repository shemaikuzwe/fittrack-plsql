-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V install package in dependency order
SET ECHO ON
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE
@packages/01_fittrack_api_spec.sql
@packages/02_fittrack_api_body.sql
@functions/01_fn_member_is_active.sql
@functions/02_fn_member_visit_count.sql
@functions/03_fn_subscription_payment_total.sql
@functions/04_fn_plan_list_price.sql
@procedures/01_prc_record_payment.sql
@procedures/02_prc_update_member_goal.sql
@procedures/03_prc_expiry_alerts.sql
SHOW ERRORS PACKAGE fittrack_api
SHOW ERRORS PACKAGE BODY fittrack_api
SHOW ERRORS FUNCTION fn_member_is_active
SHOW ERRORS FUNCTION fn_member_visit_count
SHOW ERRORS FUNCTION fn_subscription_payment_total
SHOW ERRORS FUNCTION fn_plan_list_price
SHOW ERRORS PROCEDURE prc_record_payment
SHOW ERRORS PROCEDURE prc_update_member_goal
SHOW ERRORS PROCEDURE prc_expiry_alerts
