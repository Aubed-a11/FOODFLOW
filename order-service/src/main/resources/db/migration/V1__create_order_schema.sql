CREATE TABLE orders (
    id UUID PRIMARY KEY,
    order_number VARCHAR(30) NOT NULL UNIQUE,
    customer_user_id UUID NOT NULL,
    restaurant_id UUID NOT NULL,
    delivery_address_snapshot JSONB NOT NULL,
    payment_method VARCHAR(30) NOT NULL
      CHECK (payment_method IN ('ONLINE','CASH_ON_DELIVERY')),
    status VARCHAR(40) NOT NULL
      CHECK (status IN ('PENDING_PAYMENT','PENDING_RESTAURANT','CONFIRMED',
        'PREPARING','READY_FOR_PICKUP','OUT_FOR_DELIVERY','DELIVERED','CANCELLED')),
    subtotal NUMERIC(12,2) NOT NULL CHECK (subtotal >= 0),
    delivery_fee NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (delivery_fee >= 0),
    discount_amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
    total_amount NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'MAD' CHECK (currency = 'MAD'),
    cancellation_reason VARCHAR(120),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_order_total CHECK (total_amount = subtotal + delivery_fee - discount_amount),
    CONSTRAINT ck_order_discount CHECK (discount_amount <= subtotal + delivery_fee)
);
CREATE INDEX idx_orders_customer_created ON orders(customer_user_id, created_at DESC);
CREATE INDEX idx_orders_restaurant_status_created ON orders(restaurant_id, status, created_at);
CREATE INDEX idx_orders_status_created ON orders(status, created_at);
CREATE TABLE order_items (
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id UUID NOT NULL,
    item_name_snapshot VARCHAR(160) NOT NULL,
    unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    line_total NUMERIC(12,2) NOT NULL CHECK (line_total = unit_price * quantity),
    options_snapshot JSONB
);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE TABLE order_status_history (
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    previous_status VARCHAR(40),
    new_status VARCHAR(40) NOT NULL,
    reason VARCHAR(160),
    changed_by_user_id UUID,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_order_history_order_date ON order_status_history(order_id, changed_at DESC);
CREATE TABLE saga_instances (
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL UNIQUE REFERENCES orders(id) ON DELETE CASCADE,
    saga_type VARCHAR(80) NOT NULL,
    current_step VARCHAR(100) NOT NULL,
    status VARCHAR(30) NOT NULL
      CHECK (status IN ('RUNNING','COMPLETED','COMPENSATING','FAILED')),
    context JSONB NOT NULL DEFAULT '{}'::jsonb,
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ,
    last_error TEXT
);
CREATE INDEX idx_saga_status_started ON saga_instances(status, started_at);
