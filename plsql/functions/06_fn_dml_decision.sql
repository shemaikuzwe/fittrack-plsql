-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI decision for the current session
SET ECHO ON
SET DEFINE OFF

-- One answer used by every trigger: may this session change protected data now?
-- 'ALLOWED' - weekend day that is not a public holiday
-- 'ADMIN'   - FT_ADMIN role bypasses the rule
-- 'DENIED'  - weekday or public holiday
CREATE OR REPLACE FUNCTION fn_dml_decision(
  p_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 IS
  l_admin_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO l_admin_count
  FROM session_roles
  WHERE role = 'FT_ADMIN';

  IF l_admin_count > 0 THEN
    RETURN 'ADMIN';
  ELSIF fn_day_is_locked(p_date) = 'N' THEN
    RETURN 'ALLOWED';
  END IF;

  RETURN 'DENIED';
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20151, 'DML decision failed: ' || SQLERRM);
END fn_dml_decision;
/
