-- Seed: product types (reference data)
-- Run after 002_product_type.sql, before 002_loan_products.sql.

INSERT INTO product_type (type_code, type_name, description)
VALUES
    ('PERSLO01', 'Personal Loan', 'Unsecured loans for personal needs'),
    ('AUTOLO01', 'Auto Loan', 'Loans to finance a vehicle')
    ON CONFLICT (type_code) DO NOTHING;