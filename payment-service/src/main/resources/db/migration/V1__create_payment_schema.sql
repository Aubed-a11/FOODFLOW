CREATE TABLE payments (
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL UNIQUE,
    customer_user_id UUID NOT NULL,
    method VARCHAR(30) NOT NULL CHECK (method IN ('ONLINE','CASH_ON_DELIVERY')),
    provider VARCHAR(40),
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'MAD' CHECK (currency = 'MAD'),
    status VARCHAR(30) NOT NULL
      CHECK (status IN ('INITIATED','PENDING','CONFIRMED','FAILED','REFUND_PENDING',
        'PARTIALLY_REFUNDED','REFUNDED','TO_COLLECT','COLLECTED','CANCELLED')),
    provider_payment_reference VARCHAR(160) UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_payments_status_created ON payments(status, created_at);
CREATE TABLE payment_attempts (
    id UUID PRIMARY KEY,
    payment_id UUID NOT NULL REFERENCES payments(id) ON DELETE CASCADE,
    attempt_number INTEGER NOT NULL CHECK (attempt_number > 0),
    idempotency_key VARCHAR(160) NOT NULL UNIQUE,
    provider_reference VARCHAR(160),
    request_payload JSONB,
    response_payload JSONB,
    status VARCHAR(30) NOT NULL CHECK (status IN ('CREATED','PENDING','SUCCEEDED','FAILED')),
    failure_code VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ,
    CONSTRAINT uq_payment_attempt_number UNIQUE (payment_id, attempt_number)
);
CREATE TABLE refunds (
    id UUID PRIMARY KEY,
    payment_id UUID NOT NULL REFERENCES payments(id),
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'MAD' CHECK (currency = 'MAD'),
    reason VARCHAR(120) NOT NULL,
    status VARCHAR(30) NOT NULL CHECK (status IN ('REQUESTED','PENDING','SUCCEEDED','FAILED')),
    provider_refund_reference VARCHAR(160) UNIQUE,
    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ
);
CREATE INDEX idx_refunds_payment_status ON refunds(payment_id, status);
CREATE TABLE cash_collections (
    id UUID PRIMARY KEY,
    payment_id UUID NOT NULL UNIQUE REFERENCES payments(id),
    delivery_id UUID NOT NULL,
    collected_by_courier_id UUID NOT NULL,
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'MAD' CHECK (currency = 'MAD'),
    status VARCHAR(20) NOT NULL CHECK (status IN ('PENDING','CONFIRMED','DISPUTED')),
    confirmed_at TIMESTAMPTZ,
    proof_reference VARCHAR(255)
);
CREATE TABLE provider_webhook_events (
    id UUID PRIMARY KEY,
    provider VARCHAR(40) NOT NULL,
    provider_event_id VARCHAR(180) NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    signature_valid BOOLEAN NOT NULL,
    payload_hash VARCHAR(128) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMPTZ,
    processing_status VARCHAR(20) NOT NULL
      CHECK (processing_status IN ('RECEIVED','PROCESSED','REJECTED','FAILED')),
    CONSTRAINT uq_provider_webhook_event UNIQUE (provider, provider_event_id)
);
