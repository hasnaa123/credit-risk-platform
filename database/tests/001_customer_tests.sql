
TRUNCATE customer RESTART IDENTITY;

-- ========== SUCCESS CASES ==========

-- SUCCESS 1: valid customer with email
INSERT INTO customer (national_id, full_name, email, birth_date, monthly_income)
VALUES ('CN000001', 'Sara Ahmed', 'sara@example.com', '1998-05-12', 8500.00);

-- SUCCESS 2: valid customer without email (BR-04: email is optional)
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000002', 'Youssef Karim', '2000-08-20', 6500.00);

-- SUCCESS 3: two customers with no email are allowed (BR-04, UNIQUE ignores NULLs)
INSERT INTO customer (national_id, full_name, birth_date, monthly_income, email)
VALUES ('CN000003', 'Customer One', '1995-05-10', 5000, NULL),
       ('CN000004', 'Customer Two', '1990-08-15', 6000, NULL);

-- SUCCESS 4: exactly 18 today is accepted (BR-02 boundary)
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000005', 'Exactly Eighteen', CURRENT_DATE - INTERVAL '18 years', 4000);

-- ========== FAIL CASES ==========

-- FAIL 1: BR-01 duplicate national ID
-- Expected: customer_national_id_key
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000001', 'Duplicate ID', '1995-03-10', 7000.00);

-- FAIL 2: BR-33 national ID too short (6 characters)
-- Expected: ck_customer_national_id_length
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN0001', 'Short ID', '1995-03-10', 7000.00);

-- FAIL 3: BR-33 national ID too long (10 characters)
-- Expected: ck_customer_national_id_length
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN00000000010', 'Long ID', '1995-03-10', 7000.00);

-- FAIL 4: BR-35 national ID is 9 spaces (passes the length check, so only the blank check can reject it)
-- Expected: ck_customer_national_id_notblank
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('         ', 'Blank National ID', '1995-03-10', 4000.00);

-- FAIL 5: BR-02 customer is 10 years old
-- Expected: ck_customer_adult
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000006', 'Minor Customer', CURRENT_DATE - INTERVAL '10 years', 3000.00);

-- FAIL 6: BR-02 customer turns 18 tomorrow
-- Expected: ck_customer_adult
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000007', 'Almost Eighteen',
        CURRENT_DATE - INTERVAL '18 years' + INTERVAL '1 day', 4000.00);

-- FAIL 7: BR-03 negative monthly income
-- Expected: ck_customer_income
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000008', 'Negative Income', '1995-03-10', -500.00);

-- FAIL 8: BR-04 duplicate email
-- Expected: customer_email_key
INSERT INTO customer (national_id, full_name, email, birth_date, monthly_income)
VALUES ('CN000009', 'Duplicate Email', 'sara@example.com', '1997-04-20', 5000.00);

-- FAIL 9: BR-34 invalid email format
-- Expected: ck_customer_email
INSERT INTO customer (national_id, full_name, email, birth_date, monthly_income)
VALUES ('CN000010', 'Invalid Email', 'invalid-email-format', '1995-03-10', 4000.00);

-- FAIL 10: BR-34 empty email (the pattern rejects '', so the format check fires)
-- Expected: ck_customer_email
INSERT INTO customer (national_id, full_name, email, birth_date, monthly_income)
VALUES ('CN000011', 'Empty Email', '', '1995-03-10', 4000.00);

-- FAIL 11: BR-35 empty full name
-- Expected: ck_customer_full_name_notblank
INSERT INTO customer (national_id, full_name, email, birth_date, monthly_income)
VALUES ('CN000012', '', 'name.blank@example.com', '1995-03-10', 4000.00);

-- FAIL 12: NULL in a required column
-- Expected: not-null constraint on full_name
INSERT INTO customer (national_id, full_name, birth_date, monthly_income)
VALUES ('CN000013', NULL, '1995-03-10', 4000.00);