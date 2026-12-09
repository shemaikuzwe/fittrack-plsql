-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI trace 2: one set-based insert
-- Run as the schema owner with FT_ADMIN enabled (weekday rule bypassed).
SET SERVEROUTPUT ON
SET TIMING ON

ALTER SESSION SET SQL_TRACE = TRUE;

INSERT INTO attendance (checkin_id, member_id, checkin_time, workout_type, duration_minutes)
SELECT 'TRC2-' || LEVEL,
       (SELECT MIN(member_id) FROM member),
       SYSTIMESTAMP,
       'Cardio',
       30
FROM dual
CONNECT BY LEVEL <= 200;

ALTER SESSION SET SQL_TRACE = FALSE;

-- Copy this path and format it with TKPROF (see trace/README.md).
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';
ROLLBACK;
