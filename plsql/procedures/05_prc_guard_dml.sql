-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI guard procedure for the triggers
SET ECHO ON
SET DEFINE OFF

-- Single entry point used by every trigger: decide, log the attempt, and raise
-- ORA-20010 when the day is blocked. There is no WHEN OTHERS wrapper on purpose:
-- the rule's own error must reach the employee unchanged.
CREATE OR REPLACE PROCEDURE prc_guard_dml(
  p_table_name IN audit_log.table_name%TYPE,
  p_action IN audit_log.action%TYPE
) IS
  l_decision VARCHAR2(7);
BEGIN
  l_decision := fn_dml_decision;

  IF l_decision = 'DENIED' THEN
    prc_log_attempt(p_table_name, p_action, 'DENIED', 'Blocked by the weekday and public-holiday rule');
    RAISE_APPLICATION_ERROR(
      -20010,
      'DENIED: ' || p_action || ' on ' || p_table_name || ' is blocked on '
      || TO_CHAR(SYSDATE, 'FMDay DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH')
      || ' (weekday or public holiday). Employees may change data on weekends only.'
    );
  END IF;

  prc_log_attempt(
    p_table_name, p_action, 'ALLOWED',
    CASE l_decision
      WHEN 'ADMIN' THEN 'Allowed: FT_ADMIN bypass'
      ELSE 'Allowed: weekend day that is not a public holiday'
    END
  );
END prc_guard_dml;
/
