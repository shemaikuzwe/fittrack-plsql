-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV data cleaning
SET ECHO ON

-- Normalize text in staging; source tables remain unchanged. Record affected rows via SQL%ROWCOUNT.
UPDATE stg_members SET city = TRIM(city), city_tier = TRIM(city_tier), state = TRIM(state),
  full_name = TRIM(full_name), gender = TRIM(gender), occupation = TRIM(occupation),
  marital_status = TRIM(marital_status), membership_type = TRIM(membership_type),
  referral_source = TRIM(referral_source), preferred_workout_time = TRIM(preferred_workout_time),
  primary_goal = TRIM(primary_goal), signup_channel = TRIM(signup_channel);

UPDATE stg_members SET city = CASE WHEN LOWER(city) IN ('bangalore','bengaluru') THEN 'Bengaluru'
                                   WHEN LOWER(city) IN ('gurgaon','gurugram') THEN 'Gurugram' ELSE city END;

-- Resolve inconsistent city tiers per branch using the modal tier, with lexical tie-break.
UPDATE stg_members s SET city_tier = (
  SELECT city_tier FROM (
    SELECT TRIM(x.city_tier) city_tier, COUNT(*) n
    FROM stg_members x WHERE x.gym_branch_id = s.gym_branch_id
    GROUP BY TRIM(x.city_tier) ORDER BY COUNT(*) DESC, TRIM(x.city_tier)
  ) WHERE ROWNUM = 1
);

UPDATE stg_subscriptions SET renewal_id = TRIM(renewal_id), member_id = TRIM(member_id),
 plan_type = TRIM(plan_type), payment_method = TRIM(payment_method), renewal_status = TRIM(renewal_status),
 renewal_channel = TRIM(renewal_channel), corporate_tie_up_flag = TRIM(corporate_tie_up_flag);
UPDATE stg_attendance SET checkin_id = TRIM(checkin_id), member_id = TRIM(member_id),
 branch_id = TRIM(branch_id), workout_type = TRIM(workout_type), trainer_id = NULLIF(TRIM(trainer_id), '');

-- Counts of exact duplicate subscriptions, preserved as separate payment attempts:
SELECT COUNT(*) duplicate_payment_attempts FROM stg_subscriptions s
WHERE ROWID > (SELECT MIN(ROWID) FROM stg_subscriptions x WHERE x.renewal_id=s.renewal_id);
