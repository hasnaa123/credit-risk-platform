CREATE TABLE product_type(
    type_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_code TEXT UNIQUE NOT NULL,
    type_name TEXT UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_product_type_type_code_length CHECK (char_length(type_code) = 8),
    CONSTRAINT ck_product_type_type_code_notblank CHECK (BTRIM(type_code) <> ''),
    CONSTRAINT ck_product_type_code_uppercase CHECK (type_code = UPPER(type_code)),
    CONSTRAINT ck_product_type_type_name_notblank CHECK (BTRIM(type_name) <> '')
);

COMMENT ON TABLE product_type IS
'Defines the types of financial products available for customers, including their names and descriptions.';