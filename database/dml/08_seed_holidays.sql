-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI public holiday seed
SET ECHO ON
SET DEFINE OFF

-- Fixed-date Rwandan public holidays for the 2026-2027 period. Movable feasts
-- (Eid, Umuganura, Good Friday) must be added for the year that is running;
-- the day check reads the table, so a missing row simply means "not a holiday".
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-01-02', 'Day after New Year');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-02-01', 'National Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-04-07', 'Genocide Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-05-01', 'Labour Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-07-04', 'Liberation Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-08-15', 'Assumption Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'National Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-04', 'Liberation Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-08-15', 'Assumption Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-12-26', 'Boxing Day');

COMMIT;

-- Holidays that belong to the upcoming calendar month. At a year end
-- ADD_MONTHS rolls December into January of the next year by itself.
SELECT holiday_date, holiday_name
FROM holidays
WHERE holiday_date BETWEEN ADD_MONTHS(TRUNC(SYSDATE,'MM'), 1)
                       AND LAST_DAY(ADD_MONTHS(TRUNC(SYSDATE,'MM'), 1))
ORDER BY holiday_date;
