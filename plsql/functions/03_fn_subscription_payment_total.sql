-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone function
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE FUNCTION fn_subscription_payment_total(
  p_subscription_id IN subscription.subscription_id%TYPE
) RETURN NUMBER IS
BEGIN
  RETURN fittrack_api.fn_subscription_balance(p_subscription_id);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20103, 'Subscription payment total lookup failed: ' || SQLERRM);
END fn_subscription_payment_total;
/
