-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone procedure
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE PROCEDURE prc_record_payment(
  p_subscription_id IN payment.subscription_id%TYPE,
  p_amount IN payment.amount%TYPE,
  p_method IN payment.method%TYPE,
  p_discount_pct IN payment.discount_pct%TYPE,
  p_pay_date IN payment.pay_date%TYPE,
  p_payment_id OUT payment.payment_id%TYPE
) IS
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(-20110, 'Payment amount must be greater than zero.');
  END IF;
  IF p_discount_pct IS NULL OR p_discount_pct NOT BETWEEN 0 AND 100 THEN
    RAISE_APPLICATION_ERROR(-20111, 'Discount must be between 0 and 100 percent.');
  END IF;
  IF p_method IS NULL OR p_method NOT IN ('UPI','Debit Card','Credit Card','Net Banking','Cash') THEN
    RAISE_APPLICATION_ERROR(-20112, 'Payment method is not supported.');
  END IF;
  p_payment_id := seq_payment_id.NEXTVAL;
  INSERT INTO payment(payment_id, subscription_id, pay_date, amount, method, discount_pct)
  VALUES(p_payment_id, p_subscription_id, NVL(p_pay_date, SYSDATE), p_amount, p_method, p_discount_pct);
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20199 AND -20100 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20113, 'Payment was not recorded: ' || SQLERRM);
END prc_record_payment;
/
