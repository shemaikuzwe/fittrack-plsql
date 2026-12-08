OPTIONS (SKIP=1)
LOAD DATA
INFILE 'data/raw/gym_checkin_workout_logs.csv'
INTO TABLE STG_ATTENDANCE
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(checkin_id,member_id,branch_id,checkin_datetime,checkout_datetime,workout_type,trainer_id,duration_minutes)
