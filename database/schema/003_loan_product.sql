CREATE TABLE loan_product (
    product_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_id             BIGINT        NOT NULL,
    product_name        TEXT          NOT NULL UNIQUE,
    minimum_amount      NUMERIC(12,2) NOT NULL,
    maximum_amount      NUMERIC(12,2) NOT NULL,
    minimum_term_months INT           NOT NULL,
    maximum_term_months INT           NOT NULL,
    created_at          TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT ck_loan_product_name_notblank CHECK (BTRIM(product_name) <> ''),
    CONSTRAINT ck_loan_product_min_amount_positive CHECK (minimum_amount > 0),
    CONSTRAINT ck_loan_product_min_term_positive CHECK (minimum_term_months > 0),
    CONSTRAINT ck_loan_product_amounts CHECK (maximum_amount >= minimum_amount),
    CONSTRAINT ck_loan_product_terms CHECK (maximum_term_months >= minimum_term_months),
    CONSTRAINT fk_loan_product_type FOREIGN KEY (type_id) REFERENCES product_type(type_id) ON DELETE RESTRICT
);

COMMENT ON TABLE loan_product IS 'Loan products the bank sells, with amount and term limits.';