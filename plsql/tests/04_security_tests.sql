-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI weekday, holiday and audit tests
-- Run as the schema owner. The weekend block below only runs on a real Saturday
-- or Sunday; to demonstrate it on a weekday a DBA can freeze SYSDATE for a few
-- minutes and reset it afterwards:
--   ALTER SYSTEM SET FIXED_DATE = '2026-12-12 09:00:00' SCOPE=MEMORY;
--   ... run this script ...
--   ALTER SYSTEM RESET FIXED_DATE;
SET SERVEROUTPUT ON
SET DEFINE OFF
SET ROLE FT_ADMIN;


DELETE FROM alerts WHERE message LIKE 'PHASE6 TEST%';
DELETE FROM holidays WHERE holiday_name LIKE 'PHASE6 TEST%';
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-19', 'PHASE6 TEST HOLIDAY');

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

INSERT INTO holidays (holiday_date, holiday_name)
SELECT TRUNC(SYSDATE), 'PHASE6 TEST TODAY' FROM dual
WHERE NOT EXISTS (SELECT 1 FROM holidays WHERE holiday_date = TRUNC(SYSDATE));

INSERT INTO alerts (alert_id, member_id, message)
VALUES (seq_alert_id.NEXTVAL, (SELECT MIN(member_id) FROM member), 'PHASE6 TEST PROBE');
COMMIT;

SET ROLE NONE;

-- 1. Weekday and holiday attempts are denied, and the audit rows survive the
--    rollback. -20010 is the rule's own error code.
DECLARE
  l_member member.member_id%TYPE;
  l_before PLS_INTEGER;
  l_after PLS_INTEGER;
BEGIN
  SELECT MIN(member_id) INTO l_member FROM member;

  BEGIN
    INSERT INTO alerts (alert_id, member_id, message)
    VALUES (seq_alert_id.NEXTVAL, l_member, 'PHASE6 TEST DENIED INSERT');
    RAISE_APPLICATION_ERROR(-20934, 'INSERT was not blocked.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20010 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: INSERT denied -> ' || SQLERRM);
  END;

  BEGIN
    UPDATE member SET primary_goal = primary_goal WHERE member_id = l_member;
    RAISE_APPLICATION_ERROR(-20935, 'UPDATE was not blocked.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20010 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: UPDATE denied.');
  END;

  BEGIN
    DELETE FROM alerts WHERE message = 'PHASE6 TEST PROBE';
    RAISE_APPLICATION_ERROR(-20936, 'DELETE was not blocked.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20010 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: DELETE denied.');
  END;

  BEGIN
    INSERT INTO attendance (checkin_id, member_id, checkin_time, workout_type, duration_minutes)
    SELECT 'P6D-' || LEVEL, l_member, SYSTIMESTAMP, 'Cardio', 30
    FROM dual CONNECT BY LEVEL <= 5;
    RAISE_APPLICATION_ERROR(-20937, 'Multi-row INSERT was not blocked.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20010 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: compound trigger denied a 5-row statement.');
  END;

  SELECT COUNT(*) INTO l_after FROM alerts WHERE message = 'PHASE6 TEST PROBE';
  IF l_after <> 1 THEN
    RAISE_APPLICATION_ERROR(-20938, 'Denied DELETE changed the probe row.');
  END IF;

  ROLLBACK;

  -- The denied attempts aborted their statements; their audit rows must remain.
  SELECT COUNT(*) INTO l_before
  FROM audit_log
  WHERE result = 'DENIED'
    AND changed_by = SYS_CONTEXT('USERENV','SESSION_USER');
  IF l_before < 4 THEN
    RAISE_APPLICATION_ERROR(-20939, 'Denied attempts are missing from AUDIT_LOG.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: ' || l_before || ' DENIED rows survived ROLLBACK.');
END;
/

-- 2. The same operations are allowed on a weekend that is not a holiday.
DELETE FROM holidays WHERE holiday_name = 'PHASE6 TEST TODAY';
COMMIT;

DECLARE
  l_member member.member_id%TYPE;
  l_count PLS_INTEGER;
BEGIN
  IF fn_day_is_locked(SYSDATE) <> 'N' THEN
    DBMS_OUTPUT.PUT_LINE('SKIP: today is not a weekend, the allowed path runs on Saturday or Sunday.');
    RETURN;
  END IF;

  SELECT MIN(member_id) INTO l_member FROM member;

  INSERT INTO alerts (alert_id, member_id, message)
  VALUES (seq_alert_id.NEXTVAL, l_member, 'PHASE6 TEST ALLOWED INSERT');
  UPDATE member SET primary_goal = primary_goal WHERE member_id = l_member;
  DELETE FROM alerts WHERE message = 'PHASE6 TEST PROBE';
  INSERT INTO attendance (checkin_id, member_id, checkin_time, workout_type, duration_minutes)
  SELECT 'P6E-' || LEVEL, l_member, SYSTIMESTAMP, 'Cardio', 30
  FROM dual CONNECT BY LEVEL <= 5;

  SELECT COUNT(*) INTO l_count FROM alerts WHERE message = 'PHASE6 TEST PROBE';
  IF l_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20940, 'Allowed DELETE did not remove the probe row.');
  END IF;

  SELECT COUNT(*) INTO l_count
  FROM audit_log
  WHERE result = 'ALLOWED'
    AND table_name = 'ATTENDANCE'
    AND message LIKE 'Allowed:%';
  IF l_count < 1 THEN
    RAISE_APPLICATION_ERROR(-20941, 'Allowed attempts are missing from AUDIT_LOG.');
  END IF;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('PASS: weekend INSERT, UPDATE and DELETE were allowed and audited.');
END;
/

-- 3. Clean the fixtures; keep the audit evidence.
SET ROLE FT_ADMIN;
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
FETCH FIRST 40 ROWS ONLY;
