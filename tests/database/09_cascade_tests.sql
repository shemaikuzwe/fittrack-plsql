-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV referential-action tests
-- Run as the schema owner. Uses disposable rows and removes them again.
SET SERVEROUTPUT ON
SET DEFINE OFF

INSERT INTO branch (branch_id, city, city_tier, state)
VALUES ('BR-TST', 'Test City', 'Tier1', 'Test State');
INSERT INTO member (member_id, full_name, gender, occupation, marital_status,
                    membership_tier, join_date, referral_source,
                    preferred_workout_time, has_personal_trainer, primary_goal,
                    signup_channel, branch_id)
VALUES ('MBR-TST', 'Test Member', 'Other', 'Other', 'Other', 'Basic',
        DATE '2026-01-01', 'Other', 'Morning', 'N', 'Health', 'Website', 'BR-TST');
INSERT INTO subscription (subscription_id, member_id, plan_id, start_date,
                          end_date, status, days_before_expiry, renewal_channel,
                          corporate_tie_up)
VALUES ('REN-TST', 'MBR-TST', 'P-M', DATE '2026-01-01', DATE '2026-01-30',
        'Renewed', 0, 'App', 'N');
INSERT INTO payment (payment_id, subscription_id, pay_date, amount, method, discount_pct)
VALUES (seq_payment_id.NEXTVAL, 'REN-TST', DATE '2026-01-01', 100, 'Cash', 0);
INSERT INTO alerts (alert_id, member_id, message)
VALUES (seq_alert_id.NEXTVAL, 'MBR-TST', 'Test');

DECLARE
  l_count PLS_INTEGER;
BEGIN
  DELETE FROM subscription WHERE subscription_id = 'REN-TST';
  SELECT COUNT(*) INTO l_count FROM payment WHERE subscription_id = 'REN-TST';
  IF l_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20970, 'Payment rows survived the subscription cascade.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: deleting a subscription cascaded to its payments.');

  BEGIN
    DELETE FROM branch WHERE branch_id = 'BR-TST';
    RAISE_APPLICATION_ERROR(-20971, 'Branch with a member was deleted.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -2292 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: NO ACTION blocked the branch delete (ORA-02292).');
  END;

  DELETE FROM member WHERE member_id = 'MBR-TST';
  SELECT COUNT(*) INTO l_count FROM alerts WHERE member_id = 'MBR-TST';
  IF l_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20972, 'Alert rows survived the member cascade.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: deleting a member cascaded to alerts.');

  DELETE FROM branch WHERE branch_id = 'BR-TST';
  DBMS_OUTPUT.PUT_LINE('PASS: the branch is removable once no child rows remain.');
END;
/

COMMIT;
