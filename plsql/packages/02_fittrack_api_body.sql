-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V package body
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY fittrack_api AS
  FUNCTION fn_is_active(p_member_id IN member.member_id%TYPE) RETURN CHAR IS
    l_count PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO l_count FROM subscription
    WHERE member_id = p_member_id AND end_date >= TRUNC(SYSDATE);
    RETURN CASE WHEN l_count > 0 THEN 'Y' ELSE 'N' END;
  EXCEPTION
    WHEN OTHERS THEN RAISE_APPLICATION_ERROR(-20001, 'Could not determine member activity: ' || SQLERRM);
  END fn_is_active;

  FUNCTION fn_member_visit_count(p_member_id IN member.member_id%TYPE) RETURN PLS_INTEGER IS
    l_count PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO l_count FROM attendance WHERE member_id = p_member_id;
    RETURN l_count;
  EXCEPTION
    WHEN OTHERS THEN RAISE_APPLICATION_ERROR(-20002, 'Could not count member visits: ' || SQLERRM);
  END fn_member_visit_count;

  FUNCTION fn_subscription_balance(p_subscription_id IN subscription.subscription_id%TYPE) RETURN NUMBER IS
    l_total payment.amount%TYPE;
  BEGIN
    SELECT NVL(SUM(amount), 0) INTO l_total FROM payment WHERE subscription_id = p_subscription_id;
    RETURN l_total;
  EXCEPTION
    WHEN OTHERS THEN RAISE_APPLICATION_ERROR(-20003, 'Could not calculate subscription payments: ' || SQLERRM);
  END fn_subscription_balance;

  FUNCTION fn_plan_price(p_plan_id IN membership_plans.plan_id%TYPE) RETURN NUMBER IS
    l_price membership_plans.list_price%TYPE;
  BEGIN
    SELECT list_price INTO l_price FROM membership_plans WHERE plan_id = p_plan_id;
    RETURN l_price;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20004, 'Membership plan was not found.');
    WHEN TOO_MANY_ROWS THEN RAISE_APPLICATION_ERROR(-20005, 'More than one membership plan matched.');
    WHEN OTHERS THEN RAISE_APPLICATION_ERROR(-20006, 'Could not look up plan price: ' || SQLERRM);
  END fn_plan_price;

  PROCEDURE prc_record_payment(
    p_subscription_id IN payment.subscription_id%TYPE,
    p_amount IN payment.amount%TYPE,
    p_method IN payment.method%TYPE,
    p_discount_pct IN payment.discount_pct%TYPE,
    p_pay_date IN payment.pay_date%TYPE,
    p_payment_id OUT payment.payment_id%TYPE
  ) IS
  BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
      RAISE_APPLICATION_ERROR(-20010, 'Payment amount must be greater than zero.');
    END IF;
    IF p_discount_pct IS NULL OR p_discount_pct NOT BETWEEN 0 AND 100 THEN
      RAISE_APPLICATION_ERROR(-20011, 'Discount must be between 0 and 100 percent.');
    END IF;
    IF p_method IS NULL OR p_method NOT IN ('UPI','Debit Card','Credit Card','Net Banking','Cash') THEN
      RAISE_APPLICATION_ERROR(-20012, 'Payment method is not supported.');
    END IF;
    p_payment_id := seq_payment_id.NEXTVAL;
    INSERT INTO payment(payment_id, subscription_id, pay_date, amount, method, discount_pct)
    VALUES(p_payment_id, p_subscription_id, NVL(p_pay_date, SYSDATE), p_amount, p_method, p_discount_pct);
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20013, 'Generated payment ID already exists.');
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20014, 'Payment was not recorded: ' || SQLERRM);
  END prc_record_payment;

  PROCEDURE prc_update_member_goal(
    p_member_id IN member.member_id%TYPE,
    p_primary_goal IN member.primary_goal%TYPE,
    p_updated_count OUT PLS_INTEGER
  ) IS
  BEGIN
    IF p_primary_goal IS NULL OR LENGTH(TRIM(p_primary_goal)) = 0 THEN
      RAISE_APPLICATION_ERROR(-20020, 'A primary goal is required.');
    END IF;
    UPDATE member SET primary_goal = TRIM(p_primary_goal) WHERE member_id = p_member_id;
    p_updated_count := SQL%ROWCOUNT;
    IF p_updated_count = 0 THEN RAISE_APPLICATION_ERROR(-20021, 'Member was not found.'); END IF;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20022, 'Member goal was not updated: ' || SQLERRM);
  END prc_update_member_goal;

  PROCEDURE prc_expiry_alerts(
    p_as_of IN DATE,
    p_days_ahead IN PLS_INTEGER,
    p_alert_count OUT PLS_INTEGER
  ) IS
  BEGIN
    IF p_as_of IS NULL OR p_days_ahead IS NULL OR p_days_ahead < 0 THEN
      RAISE_APPLICATION_ERROR(-20030, 'As-of date is required and days ahead cannot be negative.');
    END IF;
    INSERT INTO alerts(alert_id, member_id, message, created_at)
    SELECT seq_alert_id.NEXTVAL, s.member_id,
           'Subscription ' || s.subscription_id || ' expires on ' || TO_CHAR(s.end_date, 'YYYY-MM-DD'),
           SYSTIMESTAMP
    FROM subscription s
    WHERE s.end_date >= TRUNC(p_as_of)
      AND s.end_date < TRUNC(p_as_of) + p_days_ahead + 1
      AND NOT EXISTS (
        SELECT 1 FROM alerts a
        WHERE a.member_id = s.member_id
          AND a.message = 'Subscription ' || s.subscription_id || ' expires on ' || TO_CHAR(s.end_date, 'YYYY-MM-DD')
      );
    p_alert_count := SQL%ROWCOUNT;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20031, 'Expiry alerts could not be created: ' || SQLERRM);
  END prc_expiry_alerts;

  PROCEDURE prc_member_activity_summary(
    p_from_date IN DATE,
    p_to_date IN DATE,
    p_rows OUT SYS_REFCURSOR
  ) IS
  BEGIN
    IF p_from_date IS NULL OR p_to_date IS NULL OR p_from_date > p_to_date THEN
      RAISE_APPLICATION_ERROR(-20040, 'Valid activity date range is required.');
    END IF;
    OPEN p_rows FOR
      SELECT m.member_id, m.full_name, COUNT(a.checkin_id) visit_count,
             NVL(SUM(a.duration_minutes), 0) total_minutes
      FROM member m LEFT JOIN attendance a
        ON a.member_id = m.member_id
       AND a.checkin_time >= p_from_date
       AND a.checkin_time < p_to_date + 1
      GROUP BY m.member_id, m.full_name
      ORDER BY visit_count DESC, m.member_id;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20041, 'Activity summary could not be opened: ' || SQLERRM);
  END prc_member_activity_summary;

  PROCEDURE prc_bulk_expiry_alerts(
    p_as_of IN DATE,
    p_days_ahead IN PLS_INTEGER,
    p_alert_count OUT PLS_INTEGER
  ) IS
    CURSOR c_expiring IS
      SELECT s.member_id, s.subscription_id, s.end_date
      FROM subscription s
      WHERE s.end_date >= TRUNC(p_as_of)
        AND s.end_date < TRUNC(p_as_of) + p_days_ahead + 1
        AND NOT EXISTS (
          SELECT 1 FROM alerts a
          WHERE a.member_id = s.member_id
            AND a.message = 'Subscription ' || s.subscription_id || ' expires on ' || TO_CHAR(s.end_date, 'YYYY-MM-DD')
        );
    TYPE t_expiring_rows IS TABLE OF c_expiring%ROWTYPE;
    l_expiring t_expiring_rows;

    TYPE t_alert_rows IS TABLE OF alerts%ROWTYPE;

    l_alerts t_alert_rows := t_alert_rows();
    c_batch_size CONSTANT PLS_INTEGER := 500;

  BEGIN
    p_alert_count := 0;
    IF p_as_of IS NULL OR p_days_ahead IS NULL OR p_days_ahead < 0 THEN
      RAISE_APPLICATION_ERROR(-20050, 'As-of date is required and days ahead cannot be negative.');
    END IF;
    OPEN c_expiring;
    LOOP
      FETCH c_expiring BULK COLLECT INTO l_expiring LIMIT c_batch_size;
      EXIT WHEN l_expiring.COUNT = 0;
      l_alerts.DELETE;
      FOR i IN 1 .. l_expiring.COUNT LOOP
        l_alerts.EXTEND;
        l_alerts(l_alerts.LAST).alert_id := seq_alert_id.NEXTVAL;
        l_alerts(l_alerts.LAST).member_id := l_expiring(i).member_id;
        l_alerts(l_alerts.LAST).message := 'Subscription ' || l_expiring(i).subscription_id ||
          ' expires on ' || TO_CHAR(l_expiring(i).end_date, 'YYYY-MM-DD');
        l_alerts(l_alerts.LAST).created_at := SYSTIMESTAMP;
      END LOOP;

      FORALL i IN 1 .. l_alerts.COUNT
        INSERT INTO alerts(alert_id, member_id, message, created_at)
        VALUES(l_alerts(i).alert_id, l_alerts(i).member_id, l_alerts(i).message, l_alerts(i).created_at);
      p_alert_count := NVL(p_alert_count, 0) + SQL%ROWCOUNT;
    END LOOP;
    
    CLOSE c_expiring;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_expiring%ISOPEN THEN CLOSE c_expiring; END IF;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20051, 'Bulk expiry alerts could not be created: ' || SQLERRM);
  END prc_bulk_expiry_alerts;
END fittrack_api;
/
