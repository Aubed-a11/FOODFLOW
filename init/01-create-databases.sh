
#!/bin/sh
set -eu

: "${USER_DB_PASSWORD:?USER_DB_PASSWORD manquant}"
: "${RESTAURANT_DB_PASSWORD:?RESTAURANT_DB_PASSWORD manquant}"
: "${ORDER_DB_PASSWORD:?ORDER_DB_PASSWORD manquant}"
: "${PAYMENT_DB_PASSWORD:?PAYMENT_DB_PASSWORD manquant}"
: "${DELIVERY_DB_PASSWORD:?DELIVERY_DB_PASSWORD manquant}"
: "${NOTIFICATION_DB_PASSWORD:?NOTIFICATION_DB_PASSWORD manquant}"

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  -v user_password="$USER_DB_PASSWORD" \
  -v restaurant_password="$RESTAURANT_DB_PASSWORD" \
  -v order_password="$ORDER_DB_PASSWORD" \
  -v payment_password="$PAYMENT_DB_PASSWORD" \
  -v delivery_password="$DELIVERY_DB_PASSWORD" \
  -v notification_password="$NOTIFICATION_DB_PASSWORD" <<'SQL'

CREATE ROLE user_service LOGIN PASSWORD :'user_password';
CREATE ROLE restaurant_service LOGIN PASSWORD :'restaurant_password';
CREATE ROLE order_service LOGIN PASSWORD :'order_password';
CREATE ROLE payment_service LOGIN PASSWORD :'payment_password';
CREATE ROLE delivery_service LOGIN PASSWORD :'delivery_password';
CREATE ROLE notification_service LOGIN PASSWORD :'notification_password';

CREATE DATABASE user_db OWNER user_service;
CREATE DATABASE restaurant_db OWNER restaurant_service;
CREATE DATABASE order_db OWNER order_service;
CREATE DATABASE payment_db OWNER payment_service;
CREATE DATABASE delivery_db OWNER delivery_service;
CREATE DATABASE notification_db OWNER notification_service;

SQL

echo "Les six bases FOODFLOW ont été créées avec succès."
