-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V package tests
SET SERVEROUTPUT ON
SET DEFINE OFF

DECLARE
  l_member member.member_id%TYPE;
  l_subscription subscription.subscription_id%TYPE;
  l_plan membership_plans.plan_id%TYPE;
  l_expected PLS_INTEGER;
  l_actual PLS_INTEGER;
  l_amount NUMBER;
  l_expected_amount NUMBER;
  l_payment_id payment.payment_id%TYPE;
  l_rows SYS_REFCURSOR;
  l_id member.member_id%TYPE;
  l_name member.full_name%TYPE;
  l_visits NUMBER;
  l_minutes NUMBER;
  l_failed BOOLEAN := FALSE;
BEGIN
  SELECT member_id INTO l_member FROM member WHERE ROWNUM = 1;
  SELECT subscription_id, plan_id INTO l_subscription, l_plan
  FROM subscription WHERE ROWNUM = 1;

  SELECT COUNT(*) INTO l_expected FROM attendance WHERE member_id = l_member;
  l_actual := fittrack_api.fn_member_visit_count(l_member);
  IF l_actual != l_expected THEN RAISE_APPLICATION_ERROR(-20900, 'Visit count assertion failed.'); END IF;
  IF fittrack_api.fn_is_active(l_member) NOT IN ('Y','N') THEN
    RAISE_APPLICATION_ERROR(-20901, 'Activity function must return Y or N.');
  END IF;
  SELECT NVL(SUM(amount),0) INTO l_expected_amount FROM payment WHERE subscription_id = l_subscription;
  l_amount := fittrack_api.fn_subscription_balance(l_subscription);
  IF l_amount != l_expected_amount THEN RAISE_APPLICATION_ERROR(-20902, 'Payment total assertion failed.'); END IF;
  SELECT list_price INTO l_amount FROM membership_plans WHERE plan_id = l_plan;
  IF fittrack_api.fn_plan_price(l_plan) != l_amount THEN RAISE_APPLICATION_ERROR(-20903, 'Plan price assertion failed.'); END IF;

  SAVEPOINT before_package_tests;
  fittrack_api.prc_record_payment(l_subscription, 123, 'Cash', 0, SYSDATE, l_payment_id);
  IF l_payment_id IS NULL THEN RAISE_APPLICATION_ERROR(-20904, 'Payment ID was not returned.'); END IF;
  ROLLBACK TO before_package_tests;

  fittrack_api.prc_update_member_goal(l_member, 'Phase V test goal', l_actual);
  IF l_actual != 1 THEN RAISE_APPLICATION_ERROR(-20905, 'Member update count should be one.'); END IF;
  ROLLBACK TO before_package_tests;

  fittrack_api.prc_member_activity_summary(TRUNC(SYSDATE)-365, TRUNC(SYSDATE), l_rows);
  FETCH l_rows INTO l_id, l_name, l_visits, l_minutes;
  IF l_id IS NULL OR l_name IS NULL THEN RAISE_APPLICATION_ERROR(-20906, 'Activity summary returned no member.'); END IF;
  CLOSE l_rows;

  BEGIN
    fittrack_api.prc_record_payment(l_subscription, -1, 'Cash', 0, SYSDATE, l_payment_id);
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE != -20010 THEN RAISE; END IF;
    l_failed := TRUE;
  END;
  IF NOT l_failed THEN RAISE_APPLICATION_ERROR(-20907, 'Invalid payment amount was accepted.'); END IF;

  l_failed := FALSE;
  BEGIN
    l_amount := fittrack_api.fn_plan_price('NO-SUCH-PLAN');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE != -20004 THEN RAISE; END IF;
    l_failed := TRUE;
  END;
  IF NOT l_failed THEN RAISE_APPLICATION_ERROR(-20908, 'Missing plan was accepted.'); END IF;

  l_failed := FALSE;
  BEGIN
    fittrack_api.prc_expiry_alerts(TRUNC(SYSDATE), -1, l_actual);
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE != -20030 THEN RAISE; END IF;
    l_failed := TRUE;
  END;
  IF NOT l_failed THEN RAISE_APPLICATION_ERROR(-20909, 'Negative alert interval was accepted.'); END IF;

  DBMS_OUTPUT.PUT_LINE('PASS: functions, procedures, validation and caller-controlled rollback.');
  ROLLBACK;
END;
/
