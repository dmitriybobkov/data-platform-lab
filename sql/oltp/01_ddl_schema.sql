CREATE SCHEMA shop;

CREATE TABLE shop.customers (
    customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL,
    email text NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

COMMENT ON TABLE shop.customers IS 'Покупатели магазина и их адреса электронной почты.';

CREATE TABLE shop.categories (
    category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

COMMENT ON TABLE shop.categories IS 'Категории товаров в каталоге магазина.';

CREATE TABLE shop.products (
    product_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id integer NOT NULL REFERENCES shop.categories(category_id),
    name text NOT NULL,
    price numeric(12, 2) NOT NULL CHECK (price > 0),
    created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

COMMENT ON TABLE shop.products IS 'Товары магазина, их категории и текущие цены.';

CREATE TABLE shop.orders (
    order_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES shop.customers(customer_id),
    status text NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'paid', 'cancelled')),
    created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp()
);

COMMENT ON TABLE shop.orders IS 'Заказы покупателей, их статусы и время оформления.';

CREATE TABLE shop.order_items (
    order_id integer NOT NULL REFERENCES shop.orders(order_id),
    product_id integer NOT NULL REFERENCES shop.products(product_id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(12, 2) NOT NULL CHECK (unit_price > 0),
    created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT statement_timestamp(),
    PRIMARY KEY (order_id, product_id)
);

COMMENT ON TABLE shop.order_items IS 'Позиции заказов с количеством товара и ценой за единицу на момент покупки.';

-- Перед обновлением строки записываем время начала команды UPDATE.
CREATE FUNCTION shop.set_updated_at() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at := statement_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_customers_set_updated_at BEFORE UPDATE ON shop.customers
    FOR EACH ROW EXECUTE FUNCTION shop.set_updated_at();

CREATE TRIGGER trg_categories_set_updated_at BEFORE UPDATE ON shop.categories
    FOR EACH ROW EXECUTE FUNCTION shop.set_updated_at();

CREATE TRIGGER trg_products_set_updated_at BEFORE UPDATE ON shop.products
    FOR EACH ROW EXECUTE FUNCTION shop.set_updated_at();

CREATE TRIGGER trg_orders_set_updated_at BEFORE UPDATE ON shop.orders
    FOR EACH ROW EXECUTE FUNCTION shop.set_updated_at();

CREATE TRIGGER trg_order_items_set_updated_at BEFORE UPDATE ON shop.order_items
    FOR EACH ROW EXECUTE FUNCTION shop.set_updated_at();
