-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone function
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE FUNCTION fn_member_is_active(
  p_member_id IN member.member_id%TYPE
) RETURN CHAR IS
  l_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO l_count
  FROM subscription
  WHERE member_id = p_member_id
    AND end_date >= TRUNC(SYSDATE);
  RETURN CASE WHEN l_count > 0 THEN 'Y' ELSE 'N' END;
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20101, 'Member activity lookup failed: ' || SQLERRM);
END fn_member_is_active;
/
