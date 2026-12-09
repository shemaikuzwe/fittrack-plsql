-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI audit-log queries
SET LINESIZE 200
SET PAGESIZE 100
COLUMN table_name FORMAT A14
COLUMN action FORMAT A7
COLUMN result FORMAT A8
COLUMN changed_by FORMAT A16
COLUMN message FORMAT A46

PROMPT 1. Every attempt, newest first

SELECT log_id, table_name, action, result, changed_by, changed_at, message
FROM audit_log
ORDER BY log_id DESC
FETCH FIRST 50 ROWS ONLY;

PROMPT 2. Denied attempts only

SELECT log_id, table_name, action, result, changed_by, changed_at
FROM audit_log
WHERE result = 'DENIED'
ORDER BY log_id DESC;

PROMPT 3. Attempts per user and decision

SELECT changed_by, result, COUNT(*) AS attempts
FROM audit_log
GROUP BY changed_by, result
ORDER BY changed_by, result;

PROMPT 4. Attempts per table and decision

SELECT table_name, result, COUNT(*) AS attempts
FROM audit_log
GROUP BY table_name, result
ORDER BY table_name, result;

PROMPT 5. Today's attempts

SELECT table_name, action, result, changed_by, changed_at
FROM audit_log
WHERE changed_at >= TRUNC(SYSDATE)
ORDER BY log_id DESC;

PROMPT 6. Holidays of the upcoming calendar month

SELECT holiday_date, holiday_name
FROM holidays
WHERE holiday_date BETWEEN ADD_MONTHS(TRUNC(SYSDATE,'MM'), 1)
                       AND LAST_DAY(ADD_MONTHS(TRUNC(SYSDATE,'MM'), 1))
ORDER BY holiday_date;

PROMPT 7. The decision for today

SELECT TO_CHAR(SYSDATE, 'FMDay DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') AS today,
       fn_day_is_locked(SYSDATE) AS is_locked
FROM dual;
