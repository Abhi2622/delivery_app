CREATE TABLE IF NOT EXISTS users (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    email         VARCHAR(255) NOT NULL UNIQUE,
    phone         VARCHAR(50),
    password_hash VARCHAR(255) NOT NULL,
    role          VARCHAR(50)  NOT NULL DEFAULT 'customer',
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    deleted_at    TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS addresses (
    id           SERIAL PRIMARY KEY,
    user_id      INTEGER      NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label        VARCHAR(100) NOT NULL,
    full_address TEXT         NOT NULL,
    lat          DOUBLE PRECISION NOT NULL,
    lng          DOUBLE PRECISION NOT NULL,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    deleted_at   TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS categories (
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    icon       VARCHAR(255),
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS restaurants (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255)     NOT NULL,
    category_id INTEGER          NOT NULL REFERENCES categories(id),
    rating      DOUBLE PRECISION NOT NULL DEFAULT 0,
    image_url   TEXT,
    lat         DOUBLE PRECISION,
    lng         DOUBLE PRECISION,
    is_open     BOOLEAN          NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    deleted_at  TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS menu_items (
    id            SERIAL PRIMARY KEY,
    restaurant_id INTEGER          NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    name          VARCHAR(255)     NOT NULL,
    description   TEXT,
    price         DOUBLE PRECISION NOT NULL,
    image_url     TEXT,
    is_available  BOOLEAN          NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    deleted_at    TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS orders (
    id            SERIAL PRIMARY KEY,
    user_id       INTEGER          NOT NULL REFERENCES users(id),
    restaurant_id INTEGER          NOT NULL REFERENCES restaurants(id),
    address_id    INTEGER          NOT NULL REFERENCES addresses(id),
    status        VARCHAR(50)      NOT NULL DEFAULT 'pending',
    total         DOUBLE PRECISION NOT NULL,
    created_at    TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    deleted_at    TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS order_items (
    id          SERIAL PRIMARY KEY,
    order_id    INTEGER          NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id INTEGER         NOT NULL REFERENCES menu_items(id),
    name        VARCHAR(255)     NOT NULL,
    quantity    INTEGER          NOT NULL,
    price       DOUBLE PRECISION NOT NULL,
    created_at  TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    deleted_at  TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS order_tracking (
    id         SERIAL PRIMARY KEY,
    order_id   INTEGER          NOT NULL UNIQUE REFERENCES orders(id) ON DELETE CASCADE,
    driver_id  INTEGER          NOT NULL,
    lat        DOUBLE PRECISION,
    lng        DOUBLE PRECISION,
    updated_at TIMESTAMPTZ      NOT NULL DEFAULT NOW()
);
