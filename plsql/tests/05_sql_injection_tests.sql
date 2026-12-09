-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI SQL injection tests
-- Run as the schema owner.
SET SERVEROUTPUT ON
SET DEFINE OFF

DECLARE
  l_payload VARCHAR2(60) := 'X'' OR ''1''=''1';
  l_count PLS_INTEGER;
  l_total PLS_INTEGER;
  l_table VARCHAR2(30);
BEGIN
  SELECT COUNT(*) INTO l_total FROM member;

  -- 1. Vulnerable pattern (demonstration only): caller input becomes SQL text.
  EXECUTE IMMEDIATE
    'SELECT COUNT(*) FROM member WHERE member_id = ''' || l_payload || ''''
    INTO l_count;
  DBMS_OUTPUT.PUT_LINE('Vulnerable concatenation returned ' || l_count || ' of ' || l_total || ' rows.');
  IF l_count <> l_total THEN
    RAISE_APPLICATION_ERROR(-20942, 'Injection demo did not bypass the predicate.');
  END IF;

  -- 2. Bind variable: the same input is data, so the predicate stays intact.
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM member WHERE member_id = :1'
    INTO l_count USING l_payload;
  IF l_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20943, 'Bind variable did not neutralise the payload.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: bind variable returned 0 rows for the payload.');

  -- 3. The package APIs use static SQL, so the payload is only ever a value.
  IF fittrack_api.fn_is_active(l_payload) <> 'N' THEN
    RAISE_APPLICATION_ERROR(-20944, 'Package API accepted the injected member id.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: package API treated the payload as data.');

  -- 4. Identifiers cannot be bound, so they are validated before use.
  l_table := DBMS_ASSERT.SIMPLE_SQL_NAME('MEMBER');
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || l_table INTO l_count;
  DBMS_OUTPUT.PUT_LINE('PASS: validated identifier selected ' || l_count || ' rows.');

  BEGIN
    l_table := DBMS_ASSERT.SIMPLE_SQL_NAME('MEMBER WHERE 1=1');
    RAISE_APPLICATION_ERROR(-20945, 'DBMS_ASSERT accepted an unsafe identifier.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE <> -44003 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS: DBMS_ASSERT rejected ORA-44003 for an unsafe identifier.');
  END;
END;
/
