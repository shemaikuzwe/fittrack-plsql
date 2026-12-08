-- Student: [YOUR NAME] | Student ID: [YOUR ID] | Group: [YOUR GROUP]
-- Project: FitTrack Gym Operations | Phase IV referential-action tests
SET ECHO ON
-- Use disposable test rows only. Cascades: payment rows follow their subscription;
-- alerts follow their member. Set-null: attendance trainer/branch references.
SAVEPOINT before_ref_action_tests;
INSERT INTO branch VALUES ('BR-TST','Test City','Tier1','Test State');
INSERT INTO member(member_id,full_name,gender,occupation,marital_status,membership_tier,join_date,referral_source,preferred_workout_time,has_personal_trainer,primary_goal,signup_channel,branch_id)
VALUES('MBR-TST','Test Member','Other','Other','Other','Basic',DATE '2026-01-01','Other','Morning','N','Health','Website','BR-TST');
INSERT INTO subscription VALUES ('REN-TST','MBR-TST','P-M',DATE '2026-01-01',DATE '2026-01-30','Renewed',0,'App','N');
INSERT INTO payment VALUES (seq_payment_id.NEXTVAL,'REN-TST',DATE '2026-01-01',100,'Cash',0);
INSERT INTO alerts(alert_id,member_id,message) VALUES(seq_alert_id.NEXTVAL,'MBR-TST','Test');
DELETE FROM subscription WHERE subscription_id='REN-TST';
SELECT COUNT(*) payment_rows_after_cascade FROM payment WHERE subscription_id='REN-TST';
-- NO ACTION test: parent deletion is rejected while a member child row exists.
BEGIN DELETE FROM branch WHERE branch_id='BR-TST'; EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM); END;
/
-- ON DELETE CASCADE member->alerts; after removing subscription then member, alert is removed.
DELETE FROM member WHERE member_id='MBR-TST';
SELECT COUNT(*) alert_rows_after_cascade FROM alerts WHERE member_id='MBR-TST';
DELETE FROM branch WHERE branch_id='BR-TST';
COMMIT;
