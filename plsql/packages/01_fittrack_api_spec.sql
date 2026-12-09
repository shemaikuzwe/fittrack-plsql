-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V package specification
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE PACKAGE fittrack_api AS
  FUNCTION fn_is_active(p_member_id IN member.member_id%TYPE) RETURN CHAR;
  FUNCTION fn_member_visit_count(p_member_id IN member.member_id%TYPE) RETURN PLS_INTEGER;
  FUNCTION fn_subscription_balance(p_subscription_id IN subscription.subscription_id%TYPE) RETURN NUMBER;
  FUNCTION fn_plan_price(p_plan_id IN membership_plans.plan_id%TYPE) RETURN NUMBER;

  PROCEDURE prc_record_payment(
    p_subscription_id IN payment.subscription_id%TYPE,
    p_amount IN payment.amount%TYPE,
    p_method IN payment.method%TYPE,
    p_discount_pct IN payment.discount_pct%TYPE,
    p_pay_date IN payment.pay_date%TYPE DEFAULT SYSDATE,
    p_payment_id OUT payment.payment_id%TYPE
  );
  PROCEDURE prc_update_member_goal(
    p_member_id IN member.member_id%TYPE,
    p_primary_goal IN member.primary_goal%TYPE,
    p_updated_count OUT PLS_INTEGER
  );
  PROCEDURE prc_expiry_alerts(
    p_as_of IN DATE DEFAULT TRUNC(SYSDATE),
    p_days_ahead IN PLS_INTEGER DEFAULT 7,
    p_alert_count OUT PLS_INTEGER
  );
  PROCEDURE prc_member_activity_summary(
    p_from_date IN DATE,
    p_to_date IN DATE,
    p_rows OUT SYS_REFCURSOR
  );
  PROCEDURE prc_bulk_expiry_alerts(
    p_as_of IN DATE DEFAULT TRUNC(SYSDATE),
    p_days_ahead IN PLS_INTEGER DEFAULT 7,
    p_alert_count OUT PLS_INTEGER
  );
END fittrack_api;
/
