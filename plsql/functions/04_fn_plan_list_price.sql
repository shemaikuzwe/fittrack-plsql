-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone function
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE FUNCTION fn_plan_list_price(
  p_plan_id IN membership_plans.plan_id%TYPE
) RETURN membership_plans.list_price%TYPE IS
  l_price membership_plans.list_price%TYPE;
BEGIN
  SELECT list_price INTO l_price
  FROM membership_plans
  WHERE plan_id = p_plan_id;
  RETURN l_price;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20104, 'Membership plan was not found.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20105, 'More than one membership plan matched.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20106, 'Plan list price lookup failed: ' || SQLERRM);
END fn_plan_list_price;
/
