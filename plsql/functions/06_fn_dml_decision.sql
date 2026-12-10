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
  -- Roles are disabled inside a trigger's definer-rights context, so
  -- SESSION_ROLES and IS_ROLE_ENABLED both report nothing there. Look up the
  -- login's default roles instead; FT_APP_ADMIN and the schema owner get the
  -- bypass, employees do not.
  SELECT COUNT(*) INTO l_admin_count
  FROM dba_role_privs
  WHERE grantee = SYS_CONTEXT('USERENV', 'SESSION_USER')
    AND granted_role = 'FT_ADMIN'
    AND default_role = 'YES';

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
