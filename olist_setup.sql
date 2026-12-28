-- Olist e-commerce: create tables and load data (PostgreSQL, run with psql)
\set ON_ERROR_STOP on
\encoding UTF8

CREATE TABLE customers (
    customer_id              TEXT PRIMARY KEY,  -- new id for every order
    customer_unique_id       TEXT NOT NULL,     -- the actual person
    customer_zip_code_prefix TEXT,
    customer_city            TEXT,
    customer_state           TEXT
);

CREATE TABLE sellers (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city            TEXT,
    seller_state           TEXT
);

CREATE TABLE products (
    product_id                 TEXT PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INT,  -- spelling matches the source file
    product_description_lenght INT,
    product_photos_qty         INT,
    product_weight_g           INT,
    product_length_cm          INT,
    product_height_cm          INT,
    product_width_cm           INT
);

CREATE TABLE category_translation (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

CREATE TABLE orders (
    order_id                      TEXT PRIMARY KEY,
    customer_id                   TEXT NOT NULL REFERENCES customers,
    order_status                  TEXT,
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
    order_id            TEXT REFERENCES orders,
    order_item_id       INT,
    product_id          TEXT REFERENCES products,
    seller_id           TEXT REFERENCES sellers,
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             TEXT REFERENCES orders,
    payment_sequential   INT,
    payment_type         TEXT,
    payment_installments INT,
    payment_value        NUMERIC(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
    review_id               TEXT,
    order_id                TEXT REFERENCES orders,
    review_score            INT,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    PRIMARY KEY (review_id, order_id)  -- review_id alone repeats
);

-- Load order matters because of the foreign keys
\copy customers FROM 'olist_customers_dataset.csv' CSV HEADER
\copy sellers FROM 'olist_sellers_dataset.csv' CSV HEADER
\copy products FROM 'olist_products_dataset.csv' CSV HEADER
\copy category_translation FROM 'product_category_name_translation.csv' CSV HEADER
\copy orders FROM 'olist_orders_dataset.csv' CSV HEADER
\copy order_items FROM 'olist_order_items_dataset.csv' CSV HEADER
\copy order_payments FROM 'olist_order_payments_dataset.csv' CSV HEADER
\copy order_reviews FROM 'olist_order_reviews_dataset.csv' CSV HEADER

-- Check row counts
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers;
