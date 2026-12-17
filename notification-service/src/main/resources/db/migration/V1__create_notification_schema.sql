CREATE TABLE notifications (
    id UUID PRIMARY KEY,
    recipient_user_id UUID NOT NULL,
    event_id UUID,
    notification_type VARCHAR(100) NOT NULL,
    channel VARCHAR(20) NOT NULL CHECK (channel IN ('IN_APP','EMAIL','SMS','PUSH')),
    subject VARCHAR(200),
    body TEXT NOT NULL,
    data JSONB,
    status VARCHAR(20) NOT NULL CHECK (status IN ('PENDING','SENT','FAILED','READ')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMPTZ,
    read_at TIMESTAMPTZ
);
CREATE INDEX idx_notifications_recipient_date
    ON notifications(recipient_user_id, created_at DESC);
CREATE INDEX idx_notifications_status_date ON notifications(status, created_at);
CREATE INDEX idx_notifications_event_id ON notifications(event_id);
CREATE UNIQUE INDEX uq_notification_event_recipient_channel_type
    ON notifications(event_id, recipient_user_id, channel, notification_type)
    WHERE event_id IS NOT NULL;
CREATE TABLE notification_preferences (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL,
    channel VARCHAR(20) NOT NULL CHECK (channel IN ('IN_APP','EMAIL','SMS','PUSH')),
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_notification_preference UNIQUE (user_id, channel)
);
CREATE TABLE notification_attempts (
    id UUID PRIMARY KEY,
    notification_id UUID NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
    attempt_number INTEGER NOT NULL CHECK (attempt_number > 0),
    provider VARCHAR(80),
    provider_message_id VARCHAR(180),
    status VARCHAR(20) NOT NULL CHECK (status IN ('STARTED','SUCCEEDED','FAILED')),
    error_code VARCHAR(100),
    error_message TEXT,
    attempted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_notification_attempt_number UNIQUE (notification_id, attempt_number)
);
CREATE TABLE notification_templates (
    id UUID PRIMARY KEY,
    template_key VARCHAR(120) NOT NULL,
    channel VARCHAR(20) NOT NULL CHECK (channel IN ('IN_APP','EMAIL','SMS','PUSH')),
    locale VARCHAR(10) NOT NULL DEFAULT 'fr',
    subject_template TEXT,
    body_template TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_notification_template UNIQUE (template_key, channel, locale)
);
