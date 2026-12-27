
CREATE TABLE loan_application (
    application_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    requested_amount NUMERIC(12, 2) NOT NULL,
    requested_term_months INT NOT NULL,
    status TEXT NOT NULL DEFAULT 'submitted',
    rejection_reason TEXT,
    customer_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT fk_loan_application_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_loan_application_product FOREIGN KEY (product_id) REFERENCES loan_product(product_id) ON DELETE RESTRICT,
    CONSTRAINT uq_loan_application_id_status UNIQUE (application_id, status),
    CONSTRAINT ck_loan_application_requested_amount_positive CHECK (requested_amount > 0),
    CONSTRAINT ck_loan_application_requested_term_positive CHECK (requested_term_months > 0),
    CONSTRAINT ck_rejection_reason_not_blank CHECK (
        (status = 'rejected' AND BTRIM(rejection_reason) <> '') OR
        (status <> 'rejected' AND rejection_reason IS NULL)
    ),
    CONSTRAINT ck_loan_application_status CHECK (status IN ('submitted', 'under_review', 'approved', 'rejected')),
    CONSTRAINT ck_loan_application_rejection_reason CHECK (
        (status = 'rejected' AND rejection_reason IS NOT NULL) OR
        (status <> 'rejected' AND rejection_reason IS NULL)
    )

);COMMENT ON TABLE loan_application IS 'Applications for loans submitted by customers, including requested amounts, terms, and status.';