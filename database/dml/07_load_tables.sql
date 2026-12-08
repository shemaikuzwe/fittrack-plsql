-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV target-table loading
SET ECHO ON
SET DEFINE OFF

INSERT INTO branch(branch_id, city, city_tier, state)
SELECT gym_branch_id, MAX(city), MAX(city_tier), MAX(state)
FROM stg_members GROUP BY gym_branch_id;

INSERT INTO membership_plans(plan_id, billing_cycle, duration_days, list_price)
SELECT 'P-M','Monthly',30,5000 FROM dual UNION ALL
SELECT 'P-Q','Quarterly',91,14000 FROM dual UNION ALL
SELECT 'P-H','Half-Yearly',182,26000 FROM dual UNION ALL
SELECT 'P-A','Annual',365,48000 FROM dual;

INSERT INTO trainers(trainer_id, full_name, specialty)
SELECT DISTINCT trainer_id, 'Trainer ' || trainer_id, 'General Fitness'
FROM stg_attendance WHERE trainer_id IS NOT NULL;

INSERT INTO member(member_id, full_name, gender, date_of_birth, occupation, marital_status,
 membership_tier, join_date, referral_source, preferred_workout_time, has_personal_trainer,
 primary_goal, signup_channel, branch_id)
SELECT member_id, TRIM(full_name), gender,
 CASE WHEN TRIM(date_of_birth) IS NULL THEN NULL
      WHEN INSTR(date_of_birth,'/') > 0 THEN TO_DATE(date_of_birth,'YYYY/MM/DD')
      ELSE TO_DATE(date_of_birth,'DD-MM-YYYY') END,
 occupation, marital_status, membership_type,
 CASE WHEN INSTR(join_date,'/') > 0 THEN TO_DATE(join_date,'YYYY/MM/DD') ELSE TO_DATE(join_date,'DD-MM-YYYY') END,
 referral_source, preferred_workout_time,
 CASE has_personal_trainer WHEN 'True' THEN 'Y' ELSE 'N' END,
 primary_goal, signup_channel, gym_branch_id FROM stg_members;

-- Retain one subscription per renewal ID. Retry rows remain independent PAYMENT rows.
INSERT INTO subscription(subscription_id, member_id, plan_id, start_date, end_date, status,
 days_before_expiry, renewal_channel, corporate_tie_up)
SELECT renewal_id, MAX(member_id), MAX(CASE plan_type WHEN 'Monthly' THEN 'P-M' WHEN 'Quarterly' THEN 'P-Q'
 WHEN 'Half-Yearly' THEN 'P-H' ELSE 'P-A' END),
 TO_DATE(MAX(billing_cycle_start),'YYYY-MM-DD'), TO_DATE(MAX(billing_cycle_end),'YYYY-MM-DD'),
 MAX(renewal_status), TO_NUMBER(MAX(days_before_expiry_renewed)), MAX(renewal_channel),
 CASE MAX(corporate_tie_up_flag) WHEN 'True' THEN 'Y' ELSE 'N' END
FROM stg_subscriptions GROUP BY renewal_id;

INSERT INTO payment(payment_id, subscription_id, pay_date, amount, method, discount_pct)
SELECT seq_payment_id.NEXTVAL, renewal_id, TO_DATE(billing_cycle_start,'YYYY-MM-DD'),
 TO_NUMBER(amount_paid_inr), payment_method, TO_NUMBER(discount_pct)
FROM stg_subscriptions;

INSERT INTO attendance(checkin_id, member_id, branch_id, trainer_id, checkin_time, checkout_time, workout_type, duration_minutes)
SELECT checkin_id, member_id, branch_id, NULLIF(trainer_id,''), TO_TIMESTAMP(checkin_datetime,'YYYY-MM-DD HH24:MI:SS'),
 CASE WHEN checkout_datetime IS NULL THEN NULL ELSE TO_TIMESTAMP(checkout_datetime,'YYYY-MM-DD HH24:MI:SS') END,
 workout_type, TO_NUMBER(duration_minutes) FROM stg_attendance;

COMMIT;
