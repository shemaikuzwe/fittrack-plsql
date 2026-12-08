-- Student: [YOUR NAME] | Student ID: [YOUR ID] | Group: [YOUR GROUP]
-- Project: FitTrack Gym Operations | Phase IV constraint tests
SET ECHO ON
SET SERVEROUTPUT ON
-- Run each block separately; each intentionally violates a constraint and should raise ORA- error.
BEGIN INSERT INTO branch VALUES ('BR-033','Test','InvalidTier','Test State'); END;
/
BEGIN INSERT INTO member(member_id,full_name,gender,occupation,marital_status,membership_tier,join_date,referral_source,preferred_workout_time,has_personal_trainer,primary_goal,signup_channel,branch_id)
VALUES('BAD-MEMBER','Test','Male','Other','Single','Basic',SYSDATE,'Walk-in','Morning','N','Health','Website','NO-SUCH-BRANCH'); END;
/
BEGIN INSERT INTO membership_plans VALUES ('P-X','Monthly',30,1); END;
/
BEGIN UPDATE payment SET amount=-1 WHERE payment_id=(SELECT MIN(payment_id) FROM payment); END;
/
-- NOT NULL example
BEGIN UPDATE member SET full_name=NULL WHERE member_id=(SELECT MIN(member_id) FROM member); END;
/
