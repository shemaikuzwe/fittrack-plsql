-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI privilege test (employee)
-- Connect as ft_clerk before running (FT_EMPLOYEE role only).
SET SERVEROUTPUT ON
DECLARE
  l_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO l_count FROM elie_shema.member;
  DBMS_OUTPUT.PUT_LINE('PASS: ft_clerk can read MEMBER (' || l_count || ' rows).');

  BEGIN
    SELECT COUNT(*) INTO l_count FROM elie_shema.audit_log;
    RAISE_APPLICATION_ERROR(-20952, 'ft_clerk can read AUDIT_LOG.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -942 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: AUDIT_LOG read denied (ORA-00942).');
  END;

  BEGIN
    INSERT INTO elie_shema.holidays (holiday_date, holiday_name)
    VALUES (DATE '2027-05-02', 'O044');
    RAISE_APPLICATION_ERROR(-20953, 'ft_clerk can write HOLIDAYS.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -942 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: HOLIDAYS write denied (ORA-00942).');
  END;
END;
/
