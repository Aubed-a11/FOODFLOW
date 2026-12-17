CREATE TABLE restaurants (
    id UUID PRIMARY KEY,
    name VARCHAR(160) NOT NULL,
    slug VARCHAR(180) NOT NULL UNIQUE,
    description TEXT,
    phone_number VARCHAR(30) NOT NULL,
    email VARCHAR(255),
    street VARCHAR(255) NOT NULL,
    city VARCHAR(120) NOT NULL,
    region VARCHAR(120),
    country_code CHAR(2) NOT NULL DEFAULT 'MA',
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT'
      CHECK (status IN ('DRAFT','PENDING_REVIEW','ACTIVE','SUSPENDED','CLOSED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_restaurant_coordinates CHECK (
      (latitude IS NULL AND longitude IS NULL) OR
      (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180)
    )
);
CREATE TABLE restaurant_members (
    id UUID PRIMARY KEY,
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    user_id UUID NOT NULL,
    member_role VARCHAR(30) NOT NULL CHECK (member_role IN ('OWNER','MANAGER')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_restaurant_member UNIQUE (restaurant_id, user_id)
);
CREATE TABLE restaurant_hours (
    id UUID PRIMARY KEY,
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
    opens_at TIME,
    closes_at TIME,
    is_closed BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT ck_restaurant_hours CHECK (
      (is_closed = TRUE AND opens_at IS NULL AND closes_at IS NULL) OR
      (is_closed = FALSE AND opens_at IS NOT NULL AND closes_at IS NOT NULL
       AND opens_at <> closes_at)
    ),
    CONSTRAINT uq_restaurant_day UNIQUE (restaurant_id, day_of_week)
);
CREATE TABLE menu_categories (
    id UUID PRIMARY KEY,
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    name VARCHAR(120) NOT NULL,
    description TEXT,
    display_order INTEGER NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_menu_category_restaurant_id UNIQUE (restaurant_id, id)
);
CREATE INDEX idx_menu_categories_restaurant_order
    ON menu_categories(restaurant_id, display_order);
CREATE TABLE menu_items (
    id UUID PRIMARY KEY,
    restaurant_id UUID NOT NULL,
    category_id UUID NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'MAD' CHECK (currency = 'MAD'),
    image_url TEXT,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_menu_item_category_same_restaurant
      FOREIGN KEY (restaurant_id, category_id)
      REFERENCES menu_categories(restaurant_id, id) ON DELETE RESTRICT
);
CREATE INDEX idx_menu_items_restaurant_available
    ON menu_items(restaurant_id, is_available);
CREATE TABLE restaurant_order_decisions (
    id UUID PRIMARY KEY,
    restaurant_id UUID NOT NULL REFERENCES restaurants(id),
    order_id UUID NOT NULL UNIQUE,
    decision VARCHAR(20) NOT NULL CHECK (decision IN ('ACCEPTED','REJECTED')),
    reason VARCHAR(100),
    decided_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_restaurant_decisions_restaurant_date
    ON restaurant_order_decisions(restaurant_id, decided_at DESC);
