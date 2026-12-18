DELETE FROM product_type WHERE type_code LIKE 'TEST%';

-- OK
INSERT INTO product_type (type_code, type_name) VALUES ('TEST0001', 'Test OK');

-- FAIL: duplicate code -> product_type_type_code_key
INSERT INTO product_type (type_code, type_name) VALUES ('TEST0001', 'Other');
-- FAIL: duplicate name -> product_type_type_name_key
INSERT INTO product_type (type_code, type_name) VALUES ('TEST0002', 'Test OK');
-- FAIL: blank code (8 spaces) -> ck_product_type_code_notblank
INSERT INTO product_type (type_code, type_name) VALUES ('        ', 'Blank Code');
-- FAIL: lowercase code -> ck_product_type_code_uppercase
INSERT INTO product_type (type_code, type_name) VALUES ('test0003', 'Lower Code');
-- FAIL: wrong length (7) -> ck_product_type_code_length
INSERT INTO product_type (type_code, type_name) VALUES ('TEST004', 'Short Code');
-- FAIL: blank name -> ck_product_type_name_notblank
INSERT INTO product_type (type_code, type_name) VALUES ('TEST0005', '   ');
-- FAIL: NULL name -> not-null on type_name
INSERT INTO product_type (type_code, type_name) VALUES ('TEST0006', NULL);

DELETE FROM product_type WHERE type_code LIKE 'TEST%';