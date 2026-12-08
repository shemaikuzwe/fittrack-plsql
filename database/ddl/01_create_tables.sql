-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV table creation
SET ECHO ON
SET DEFINE OFF

CREATE TABLE branch (
  branch_id VARCHAR2(10) CONSTRAINT pk_branch PRIMARY KEY,
  city VARCHAR2(60) NOT NULL,
  city_tier VARCHAR2(10) NOT NULL,
  state VARCHAR2(60) NOT NULL,
  CONSTRAINT ck_branch_city_tier CHECK (city_tier IN ('Tier1','Tier2','Tier3'))
) TABLESPACE fittrack_data;

CREATE TABLE membership_plans (
  plan_id VARCHAR2(5) CONSTRAINT pk_membership_plans PRIMARY KEY,
  billing_cycle VARCHAR2(20) NOT NULL,
  duration_days NUMBER(3) NOT NULL,
  list_price NUMBER(10,2) NOT NULL,
  CONSTRAINT ck_membership_plans_duration CHECK (duration_days > 0),
  CONSTRAINT ck_membership_plans_list_price CHECK (list_price > 0)
) TABLESPACE fittrack_data;

CREATE TABLE trainers (
  trainer_id VARCHAR2(10) CONSTRAINT pk_trainers PRIMARY KEY,
  full_name VARCHAR2(100) NOT NULL,
  specialty VARCHAR2(60) NOT NULL
) TABLESPACE fittrack_data;

CREATE TABLE member (
  member_id VARCHAR2(12) CONSTRAINT pk_member PRIMARY KEY,
  full_name VARCHAR2(120) NOT NULL,
  gender VARCHAR2(10) NOT NULL,
  date_of_birth DATE,
  occupation VARCHAR2(40) NOT NULL,
  marital_status VARCHAR2(20) NOT NULL,
  membership_tier VARCHAR2(20) NOT NULL,
  join_date DATE NOT NULL,
  referral_source VARCHAR2(40) NOT NULL,
  preferred_workout_time VARCHAR2(30) NOT NULL,
  has_personal_trainer CHAR(1) DEFAULT 'N' NOT NULL,
  primary_goal VARCHAR2(30) NOT NULL,
  signup_channel VARCHAR2(20) NOT NULL,
  branch_id VARCHAR2(10) NOT NULL,
  CONSTRAINT fk_member_branch FOREIGN KEY (branch_id) REFERENCES branch(branch_id),
  CONSTRAINT ck_member_gender CHECK (gender IN ('Male','Female','Other')),
  CONSTRAINT ck_member_has_personal_trainer CHECK (has_personal_trainer IN ('Y','N'))
) TABLESPACE fittrack_data;

CREATE TABLE subscription (
  subscription_id VARCHAR2(12) CONSTRAINT pk_subscription PRIMARY KEY,
  member_id VARCHAR2(12) NOT NULL,
  plan_id VARCHAR2(5) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status VARCHAR2(25) NOT NULL,
  days_before_expiry NUMBER(4),
  renewal_channel VARCHAR2(30) NOT NULL,
  corporate_tie_up CHAR(1) DEFAULT 'N' NOT NULL,
  CONSTRAINT fk_subscription_member FOREIGN KEY (member_id) REFERENCES member(member_id),
  CONSTRAINT fk_sub_plan FOREIGN KEY (plan_id) REFERENCES membership_plans(plan_id),
  CONSTRAINT ck_subscription_dates CHECK (end_date >= start_date),
  CONSTRAINT ck_subscription_corporate_tie_up CHECK (corporate_tie_up IN ('Y','N')),
  CONSTRAINT ck_subscription_status CHECK (status IN ('Renewed','Lapsed','Auto-Renew Failed','Upgraded','Downgraded'))
) TABLESPACE fittrack_data;

CREATE TABLE payment (
  payment_id NUMBER(10) CONSTRAINT pk_payment PRIMARY KEY,
  subscription_id VARCHAR2(12) NOT NULL,
  pay_date DATE NOT NULL,
  amount NUMBER(10,2) NOT NULL,
  method VARCHAR2(20) NOT NULL,
  discount_pct NUMBER(5,2) DEFAULT 0 NOT NULL,
  CONSTRAINT fk_payment_subscription FOREIGN KEY (subscription_id) REFERENCES subscription(subscription_id) ON DELETE CASCADE,
  CONSTRAINT ck_payment_amount CHECK (amount > 0),
  CONSTRAINT ck_payment_discount_pct CHECK (discount_pct BETWEEN 0 AND 100),
  CONSTRAINT ck_payment_method CHECK (method IN ('UPI','Debit Card','Credit Card','Net Banking','Cash'))
) TABLESPACE fittrack_data;

CREATE TABLE attendance (
  checkin_id VARCHAR2(12) CONSTRAINT pk_attendance PRIMARY KEY,
  member_id VARCHAR2(12) NOT NULL,
  branch_id VARCHAR2(10),
  trainer_id VARCHAR2(10),
  checkin_time TIMESTAMP NOT NULL,
  checkout_time TIMESTAMP,
  workout_type VARCHAR2(35) NOT NULL,
  duration_minutes NUMBER(3) NOT NULL,
  CONSTRAINT fk_attendance_member FOREIGN KEY (member_id) REFERENCES member(member_id),
  CONSTRAINT fk_attendance_branch FOREIGN KEY (branch_id) REFERENCES branch(branch_id) ON DELETE SET NULL,
  CONSTRAINT fk_attendance_trainers FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id) ON DELETE SET NULL,
  CONSTRAINT ck_attendance_duration_minutes CHECK (duration_minutes BETWEEN 1 AND 240),
  CONSTRAINT ck_attendance_workout_type CHECK (workout_type IN ('Cardio','Strength Training','Group Class','Personal Training Session')),
  CONSTRAINT ck_attendance_trainer_workout CHECK ((trainer_id IS NULL AND workout_type <> 'Personal Training Session') OR (trainer_id IS NOT NULL AND workout_type = 'Personal Training Session')),
  CONSTRAINT ck_attendance_checkout CHECK (checkout_time IS NULL OR checkout_time >= checkin_time)
) TABLESPACE fittrack_data;

CREATE TABLE alerts (
  alert_id NUMBER(10) CONSTRAINT pk_alerts PRIMARY KEY,
  member_id VARCHAR2(12) NOT NULL,
  message VARCHAR2(500) NOT NULL,
  created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT fk_alerts_member FOREIGN KEY (member_id) REFERENCES member(member_id) ON DELETE CASCADE
) TABLESPACE fittrack_data;

CREATE TABLE audit_log (
  log_id NUMBER(10) CONSTRAINT pk_audit_log PRIMARY KEY,
  table_name VARCHAR2(30) NOT NULL,
  action VARCHAR2(10) NOT NULL,
  changed_by VARCHAR2(128) DEFAULT USER NOT NULL,
  changed_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT ck_audit_log_action CHECK (action IN ('INSERT','UPDATE','DELETE'))
) TABLESPACE fittrack_data;

CREATE SEQUENCE seq_payment_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_alert_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit_log_id START WITH 1 INCREMENT BY 1 NOCACHE;
