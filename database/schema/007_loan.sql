CREATE TABLE loan(
    loan_id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    application_id       BIGINT         NOT NULL,
    application_status   TEXT           NOT NULL DEFAULT 'approved',
    principal_amount     NUMERIC(12, 2) NOT NULL,
    term_months          INT            NOT NULL,
    start_date           DATE           NOT NULL,
    annual_interest_rate NUMERIC(5, 2)  NOT NULL,
    created_at           TIMESTAMPTZ    NOT NULL DEFAULT now(),
    CONSTRAINT fk_loan_application
        FOREIGN KEY (application_id, application_status)
        REFERENCES loan_application (application_id, status)
        ON DELETE RESTRICT,
    CONSTRAINT ck_loan_principal_amount_positive CHECK (principal_amount > 0),
    CONSTRAINT ck_loan_term_months_positive CHECK (term_months > 0),
    CONSTRAINT ck_loan_interest_rate_positive CHECK (annual_interest_rate BETWEEN 0 AND 40),
    CONSTRAINT uq_loan_application UNIQUE (application_id, application_status)
);
COMMENT ON TABLE loan IS 'Loans granted to customers based on approved applications, including principal amount, term, and interest rate.';