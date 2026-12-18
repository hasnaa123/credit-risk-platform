-- Seed: loan products (reference data)
-- Run after 003_loan_product.sql and 001_product_types.sql.
-- Looks up the type id by code, so it works on any database.

INSERT INTO loan_product (
    type_id, product_name,
    minimum_amount, maximum_amount,
    minimum_term_months, maximum_term_months
)
SELECT t.type_id, v.product_name,
       v.minimum_amount, v.maximum_amount,
       v.minimum_term_months, v.maximum_term_months
FROM (VALUES
    ('PERSLO01', 'Standard Personal Loan', 5000.00, 150000.00,  6, 60),
    ('PERSLO01', 'Student Loan',           2000.00,  50000.00, 12, 84),
    ('AUTOLO01', 'Auto Loan',             20000.00, 400000.00, 12, 84)
) AS v (type_code, product_name,
        minimum_amount, maximum_amount,
        minimum_term_months, maximum_term_months)
JOIN product_type t ON t.type_code = v.type_code
ON CONFLICT (product_name) DO NOTHING;