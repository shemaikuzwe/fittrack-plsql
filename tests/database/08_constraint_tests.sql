-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV constraint tests
-- Run as the schema owner. Every block below intentionally violates one
-- constraint, catches the expected Oracle error and rolls the statement back.
SET SERVEROUTPUT ON
SET DEFINE OFF

DECLARE
BEGIN
  BEGIN
    INSERT INTO branch (branch_id, city, city_tier, state)
    VALUES ('BR-033', 'Test', 'BadTier', 'Test State');
    RAISE_APPLICATION_ERROR(-20960, 'Invalid city tier was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -2290 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: CK_BRANCH_CITY_TIER rejected an invalid tier (ORA-02290).');
  END;

  BEGIN
    INSERT INTO member (member_id, full_name, gender, occupation, marital_status,
                        membership_tier, join_date, referral_source,
                        preferred_workout_time, has_personal_trainer, primary_goal,
                        signup_channel, branch_id)
    VALUES ('BAD-MEMBER', 'Test', 'Male', 'Other', 'Single', 'Basic', SYSDATE,
            'Walk-in', 'Morning', 'N', 'Health', 'Website', 'NO-BRANCH');
    RAISE_APPLICATION_ERROR(-20961, 'Member with a missing branch was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -2291 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: FK_MEMBER_BRANCH rejected an orphan member (ORA-02291).');
  END;

  BEGIN
    INSERT INTO membership_plans (plan_id, billing_cycle, duration_days, list_price)
    SELECT plan_id, billing_cycle, duration_days, list_price
    FROM membership_plans WHERE ROWNUM = 1;
    RAISE_APPLICATION_ERROR(-20962, 'Duplicate plan id was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -1 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: PK_MEMBERSHIP_PLANS rejected a duplicate id (ORA-00001).');
  END;

  BEGIN
    UPDATE payment SET amount = -1
    WHERE payment_id = (SELECT MIN(payment_id) FROM payment);
    RAISE_APPLICATION_ERROR(-20963, 'Negative payment amount was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -2290 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: CK_PAYMENT_AMOUNT rejected a negative amount (ORA-02290).');
  END;

  BEGIN
    UPDATE member SET full_name = NULL
    WHERE member_id = (SELECT MIN(member_id) FROM member);
    RAISE_APPLICATION_ERROR(-20964, 'NULL member name was accepted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE NOT IN (-1400, -1407) THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: NOT NULL on MEMBER.FULL_NAME rejected a blank name (ORA-' || (-SQLCODE) || ').');
  END;

  ROLLBACK;
END;
/
