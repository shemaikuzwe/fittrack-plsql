-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV raw-text staging
-- Run once before SQL*Loader. Load each supplied CSV with its companion .ctl file.
SET ECHO ON

CREATE TABLE stg_members (
 member_id VARCHAR2(100), full_name VARCHAR2(200), gender VARCHAR2(100), date_of_birth VARCHAR2(100),
 city VARCHAR2(200), city_tier VARCHAR2(100), state VARCHAR2(200), occupation VARCHAR2(100),
 marital_status VARCHAR2(100), gym_branch_id VARCHAR2(100), join_date VARCHAR2(100), membership_type VARCHAR2(100),
 referral_source VARCHAR2(100), preferred_workout_time VARCHAR2(100), has_personal_trainer VARCHAR2(100),
 primary_goal VARCHAR2(100), signup_channel VARCHAR2(100)
) TABLESPACE fittrack_data;

CREATE TABLE stg_subscriptions (
 renewal_id VARCHAR2(100), member_id VARCHAR2(100), plan_type VARCHAR2(100), billing_cycle_start VARCHAR2(100),
 billing_cycle_end VARCHAR2(100), amount_paid_inr VARCHAR2(100), payment_method VARCHAR2(100),
 discount_applied VARCHAR2(100), discount_pct VARCHAR2(100), renewal_status VARCHAR2(100),
 days_before_expiry_renewed VARCHAR2(100), renewal_channel VARCHAR2(100), corporate_tie_up_flag VARCHAR2(100)
) TABLESPACE fittrack_data;

CREATE TABLE stg_attendance (
 checkin_id VARCHAR2(100), member_id VARCHAR2(100), branch_id VARCHAR2(100), checkin_datetime VARCHAR2(100),
 checkout_datetime VARCHAR2(100), workout_type VARCHAR2(100), trainer_id VARCHAR2(100), duration_minutes VARCHAR2(100)
) TABLESPACE fittrack_data;

-- SQL*Loader example (run from repository root):
-- sqlldr elie_shema@wed_28924_elie_fittrack_db control=database/dml/load_members.ctl
-- Repeat for load_subscriptions.ctl and load_attendance.ctl. Never use real credentials in committed files.
