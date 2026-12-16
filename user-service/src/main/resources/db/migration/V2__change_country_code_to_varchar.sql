ALTER TABLE addresses
    ALTER COLUMN country_code DROP DEFAULT;

ALTER TABLE addresses
    ALTER COLUMN country_code TYPE VARCHAR(2)
    USING BTRIM(country_code);

ALTER TABLE addresses
    ALTER COLUMN country_code SET DEFAULT 'MA';