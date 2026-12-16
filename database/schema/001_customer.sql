CREATE TABLE customer(
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    national_id TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    email TEXT UNIQUE,
    birth_date DATE NOT NULL,
    monthly_income NUMERIC(12, 2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_customer_national_id_length CHECK (char_length(national_id) BETWEEN 8 AND 11),
    CONSTRAINT ck_customer_national_id_notblank CHECK (BTRIM(national_id) <> ''),
    CONSTRAINT ck_customer_full_name_notblank CHECK (BTRIM(full_name) <> ''),
    CONSTRAINT ck_customer_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT ck_customer_adult CHECK (birth_date <= CURRENT_DATE - INTERVAL '18 years'),
    CONSTRAINT ck_customer_income CHECK (monthly_income >= 0)
);
COMMENT ON TABLE customer IS
'Stores customer personal information and financial details required for loan applications and credit assessment.';
