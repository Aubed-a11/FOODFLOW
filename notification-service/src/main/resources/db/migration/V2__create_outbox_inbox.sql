CREATE TABLE outbox_events (
    id UUID PRIMARY KEY,
    aggregate_type VARCHAR(80) NOT NULL,
    aggregate_id UUID NOT NULL,
    event_type VARCHAR(120) NOT NULL,
    event_version INTEGER NOT NULL CHECK (event_version > 0),
    payload JSONB NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    published_at TIMESTAMPTZ,
    retry_count INTEGER NOT NULL DEFAULT 0 CHECK (retry_count >= 0)
);
CREATE INDEX idx_outbox_unpublished ON outbox_events(published_at, occurred_at)
    WHERE published_at IS NULL;
CREATE INDEX idx_outbox_aggregate_date ON outbox_events(aggregate_id, occurred_at);
CREATE TABLE inbox_events (
    consumer_name VARCHAR(100) NOT NULL,
    event_id UUID NOT NULL,
    event_type VARCHAR(120) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL CHECK (status IN ('RECEIVED','PROCESSED','FAILED')),
    error_message TEXT,
    PRIMARY KEY (consumer_name, event_id)
);
CREATE INDEX idx_inbox_status_received ON inbox_events(status, received_at);
