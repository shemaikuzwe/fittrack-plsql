-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI privilege test (outsider)
-- Connect as ft_outsider before running: no role has been granted to this user.
-- Dynamic SQL is used so that the missing privileges surface at run time and
-- can be asserted, instead of failing the block at compile time.
SET SERVEROUTPUT ON
SET DEFINE OFF

DECLARE
  l_count PLS_INTEGER;
BEGIN
  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM elie_shema.member' INTO l_count;
    RAISE_APPLICATION_ERROR(-20950, 'ft_outsider was able to read MEMBER.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -942 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: SELECT on MEMBER denied (ORA-00942).');
  END;

  BEGIN
    EXECUTE IMMEDIATE
      'INSERT INTO elie_shema.alerts (alert_id, member_id, message)
       VALUES (1, ''MBR-000001'', ''O043'')';
    RAISE_APPLICATION_ERROR(-20951, 'ft_outsider was able to write ALERTS.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -942 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: INSERT on ALERTS denied (ORA-00942).');
  END;
END;
/
