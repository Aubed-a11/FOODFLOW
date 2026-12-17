CREATE TABLE couriers (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE,
    availability_status VARCHAR(20) NOT NULL
      CHECK (availability_status IN ('AVAILABLE','BUSY','OFFLINE','SUSPENDED')),
    vehicle_type VARCHAR(30),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    current_latitude NUMERIC(9,6),
    current_longitude NUMERIC(9,6),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_courier_coordinates CHECK (
      (current_latitude IS NULL AND current_longitude IS NULL) OR
      (current_latitude BETWEEN -90 AND 90 AND current_longitude BETWEEN -180 AND 180)
    )
);
CREATE INDEX idx_couriers_availability ON couriers(availability_status, is_verified);
CREATE TABLE deliveries (
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL UNIQUE,
    restaurant_id UUID NOT NULL,
    courier_id UUID REFERENCES couriers(id),
    status VARCHAR(30) NOT NULL
      CHECK (status IN ('PENDING_ASSIGNMENT','ASSIGNED','PICKED_UP','IN_TRANSIT',
        'COMPLETED','CANCELLED','UNASSIGNED')),
    pickup_snapshot JSONB NOT NULL,
    dropoff_snapshot JSONB NOT NULL,
    assignment_attempts INTEGER NOT NULL DEFAULT 0 CHECK (assignment_attempts >= 0),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_at TIMESTAMPTZ,
    picked_up_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);
CREATE INDEX idx_deliveries_status_requested ON deliveries(status, requested_at);
CREATE INDEX idx_deliveries_courier_status ON deliveries(courier_id, status);
CREATE TABLE delivery_offers (
    id UUID PRIMARY KEY,
    delivery_id UUID NOT NULL REFERENCES deliveries(id) ON DELETE CASCADE,
    courier_user_id UUID NOT NULL,
    status VARCHAR(20) NOT NULL
      CHECK (status IN ('SENT','ACCEPTED','REJECTED','EXPIRED','CANCELLED')),
    offered_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL,
    responded_at TIMESTAMPTZ,
    CONSTRAINT ck_delivery_offer_expiry CHECK (expires_at > offered_at)
);
CREATE INDEX idx_delivery_offers_courier_status_expiry
    ON delivery_offers(courier_user_id, status, expires_at);
CREATE INDEX idx_delivery_offers_delivery_status ON delivery_offers(delivery_id, status);
CREATE UNIQUE INDEX uq_delivery_one_accepted_offer
    ON delivery_offers(delivery_id) WHERE status = 'ACCEPTED';
CREATE TABLE delivery_status_history (
    id UUID PRIMARY KEY,
    delivery_id UUID NOT NULL REFERENCES deliveries(id) ON DELETE CASCADE,
    previous_status VARCHAR(30),
    new_status VARCHAR(30) NOT NULL,
    changed_by_user_id UUID,
    notes TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_delivery_history_date ON delivery_status_history(delivery_id, changed_at DESC);
CREATE TABLE delivery_escalations (
    id UUID PRIMARY KEY,
    delivery_id UUID NOT NULL REFERENCES deliveries(id) ON DELETE CASCADE,
    reason VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('OPEN','ACKNOWLEDGED','RESOLVED','CANCELLED')),
    attempt_count INTEGER NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    opened_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMPTZ,
    assigned_admin_user_id UUID
);
CREATE INDEX idx_delivery_escalations_status_date ON delivery_escalations(status, opened_at);
