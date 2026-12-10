-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI employee denial and audit survival
-- Connect as ft_app (FT_EMPLOYEE + FT_AUDITOR, no FT_ADMIN), the login used by
-- the web application. Dynamic SQL is used because PL/SQL does not consider
-- role-granted privileges when it compiles static statements; at run time the
-- roles are active. Denied statements roll back; their audit rows do not.
SET SERVEROUTPUT ON
SET DEFINE OFF

DECLARE
  l_member VARCHAR2(30);
  l_count PLS_INTEGER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT MIN(member_id) FROM elie_shema.member' INTO l_member;

  BEGIN
    EXECUTE IMMEDIATE
      'INSERT INTO elie_shema.attendance (checkin_id, member_id, checkin_time, workout_type, duration_minutes)
       VALUES (''P7T-1'', :1, SYSTIMESTAMP, ''Cardio'', 30)'
      USING l_member;
    RAISE_APPLICATION_ERROR(-21000, 'Employee INSERT on ATTENDANCE was allowed.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20010 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: employee INSERT denied -> ORA-20010.');
  END;

  BEGIN
    EXECUTE IMMEDIATE
      'UPDATE elie_shema.member SET primary_goal = primary_goal WHERE member_id = :1'
      USING l_member;
    RAISE_APPLICATION_ERROR(-21001, 'Employee UPDATE on MEMBER was allowed.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -20010 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: employee UPDATE denied -> ORA-20010.');
  END;

  EXECUTE IMMEDIATE
    'SELECT COUNT(*) FROM elie_shema.audit_log
      WHERE result = ''DENIED''
        AND changed_by = SYS_CONTEXT(''USERENV'',''SESSION_USER'')
        AND changed_at >= TRUNC(SYSDATE)'
    INTO l_count;
  IF l_count < 2 THEN
    RAISE_APPLICATION_ERROR(-21002, 'Denied attempts are missing from AUDIT_LOG.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: ' || l_count || ' DENIED rows survived the rollbacks.');
END;
/
