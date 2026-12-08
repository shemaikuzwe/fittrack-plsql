OPTIONS (SKIP=1)
LOAD DATA
INFILE 'data/raw/subscription_renewal_records.csv'
INTO TABLE STG_SUBSCRIPTIONS
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(renewal_id,member_id,plan_type,billing_cycle_start,billing_cycle_end,amount_paid_inr,payment_method,discount_applied,discount_pct,renewal_status,days_before_expiry_renewed,renewal_channel,corporate_tie_up_flag)
