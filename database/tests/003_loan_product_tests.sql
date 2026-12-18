-- loan_product tests. Columns: type_id, name, min_amt, max_amt, min_term, max_term
DELETE FROM loan_product WHERE product_name LIKE 'TEST %';
DELETE FROM product_type WHERE type_code = 'test_type';
INSERT INTO product_type (type_code, type_name) VALUES ('test_type', 'Test Type');

-- Helper: one-line insert for tests
PREPARE p (text, numeric, numeric, int, int) AS
  INSERT INTO loan_product (type_id, product_name, minimum_amount,
         maximum_amount, minimum_term_months, maximum_term_months)
  SELECT type_id, $1, $2, $3, $4, $5 FROM product_type WHERE type_code = 'test_type';

-- OK: min = max (boundary, BR-06)
EXECUTE p ('TEST Boundary', 10000, 10000, 12, 12);

-- FAIL: min amount > max -> ck_loan_product_amounts
EXECUTE p ('TEST A', 50000, 10000, 6, 60);
-- FAIL: min term > max -> ck_loan_product_terms
EXECUTE p ('TEST B', 1000, 5000, 60, 12);
-- FAIL: zero amount -> ck_loan_product_min_amount_positive
EXECUTE p ('TEST C', 0, 5000, 6, 60);
-- FAIL: zero term -> ck_loan_product_min_term_positive
EXECUTE p ('TEST D', 1000, 5000, 0, 60);
-- FAIL: duplicate name -> loan_product_product_name_key
EXECUTE p ('TEST Boundary', 1000, 5000, 6, 60);
-- FAIL: blank name -> ck_loan_product_name_notblank
EXECUTE p ('   ', 1000, 5000, 6, 60);
-- FAIL: NULL max amount -> not-null on maximum_amount
EXECUTE p ('TEST E', 1000, NULL, 6, 60);

-- FAIL: unknown type -> fk_loan_product_type
INSERT INTO loan_product (type_id, product_name, minimum_amount,
       maximum_amount, minimum_term_months, maximum_term_months)
VALUES (-1, 'TEST Orphan', 1000, 5000, 6, 60);
-- FAIL: delete a type in use -> fk_loan_product_type (ON DELETE RESTRICT)
DELETE FROM product_type WHERE type_code = 'test_type';

DEALLOCATE p;
DELETE FROM loan_product WHERE product_name LIKE 'TEST %';
DELETE FROM product_type WHERE type_code = 'test_type';