-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI weekday, holiday and audit tests
-- Run as the schema owner (FT_ADMIN grant). Oracle hides role state inside
-- definer-rights triggers, so the bypass is decided by the FT_ADMIN grant, not
-- by SET ROLE; the employee denial path runs in 09_employee_denial.sql.
SET SERVEROUTPUT ON
SET DEFINE OFF

DELETE FROM alerts WHERE message LIKE 'PHASE6 TEST%';
DELETE FROM holidays WHERE holiday_name LIKE 'PHASE6 TEST%';
INSERT INTO holidays (holiday_date, holiday_name)
VALUES (DATE '2026-12-19', 'PHASE6 TEST HOLIDAY');

DECLARE
BEGIN
  IF fn_day_is_locked(DATE '2026-12-12') <> 'N' THEN
    RAISE_APPLICATION_ERROR(-20930, 'Saturday 12-DEC-2026 must be open.');
  END IF;
  IF fn_day_is_locked(DATE '2026-12-14') <> 'Y' THEN
    RAISE_APPLICATION_ERROR(-20931, 'Monday 14-DEC-2026 must be blocked.');
  END IF;
  IF fn_day_is_locked(DATE '2026-12-19') <> 'Y' THEN
    RAISE_APPLICATION_ERROR(-20932, 'Holiday Saturday 19-DEC-2026 must be blocked.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: day function opens a plain Saturday and blocks weekdays and holidays.');
END;
/

DECLARE
  l_member member.member_id%TYPE;
  l_count PLS_INTEGER;
BEGIN
  SELECT MIN(member_id) INTO l_member FROM member;

  INSERT INTO alerts (alert_id, member_id, message)
  VALUES (seq_alert_id.NEXTVAL, l_member, 'PHASE6 TEST ADMIN');

  SELECT COUNT(*) INTO l_count
  FROM audit_log
  WHERE result = 'ALLOWED'
    AND changed_by = SYS_CONTEXT('USERENV','SESSION_USER')
    AND message LIKE 'Allowed: FT_ADMIN bypass%';
  IF l_count < 1 THEN
    RAISE_APPLICATION_ERROR(-20933, 'FT_ADMIN bypass was not audited as ALLOWED.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: FT_ADMIN wrote on a weekday and the bypass was audited.');
END;
/

DELETE FROM alerts WHERE message LIKE 'PHASE6 TEST%';
DELETE FROM holidays WHERE holiday_name LIKE 'PHASE6 TEST%';
COMMIT;

COLUMN changed_by FORMAT A14
COLUMN table_name FORMAT A14
COLUMN result FORMAT A8
COLUMN action FORMAT A7
SELECT log_id, table_name, action, result, changed_by, changed_at
FROM audit_log
ORDER BY log_id DESC
FETCH FIRST 20 ROWS ONLY;
