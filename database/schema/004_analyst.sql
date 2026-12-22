CREATE TABLE analyst (
    analyst_id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name          TEXT          NOT NULL,
    created_at          TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT ck_analyst_full_name_notblank CHECK (BTRIM(full_name) <> '')
);
COMMENT ON TABLE analyst IS 'Analysts working for the bank, responsible for evaluating loan applications.';