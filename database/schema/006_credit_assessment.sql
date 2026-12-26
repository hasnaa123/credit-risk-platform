CREATE TABLE credit_assessment (
    assessment_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    application_id  BIGINT    NOT NULL,
    analyst_id      BIGINT    NOT NULL,
    credit_score    INT       NOT NULL,
    credit_grade    TEXT      NOT NULL,
    assessed_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_credit_assessment_application FOREIGN KEY (application_id) REFERENCES loan_application(application_id) ON DELETE CASCADE,
    CONSTRAINT ck_credit_assessment_grade CHECK (credit_grade IN ('A', 'B', 'C', 'D','E')),
    CONSTRAINT ck_credit_assessment_score CHECK (credit_score BETWEEN 300 AND 850),
    CONSTRAINT fk_credit_assessment_analyst FOREIGN KEY (analyst_id) REFERENCES analyst(analyst_id) ON DELETE RESTRICT,
    CONSTRAINT uq_credit_assessment_application UNIQUE (application_id),

);
COMMENT ON TABLE credit_assessment IS 'Credit assessments performed by analysts on loan applications, including credit scores and grades.';