-- Удаляем таблицы, если они уже есть, чтобы скрипт можно было запускать повторно
DROP TABLE IF EXISTS order_items, orders, products, users;

CREATE TABLE users (
    id          integer PRIMARY KEY,
    name        text    NOT NULL,
    email       text    NOT NULL,
    created_at  date    NOT NULL
);

CREATE TABLE products (
    id          integer PRIMARY KEY,
    name        text          NOT NULL,
    category    text          NOT NULL,
    price       numeric(10,2) NOT NULL
);

CREATE TABLE orders (
    id          integer PRIMARY KEY,
    user_id     integer       NOT NULL REFERENCES users(id),
    status      text          NOT NULL,
    created_at  date          NOT NULL,
    total       numeric(10,2) NOT NULL
);

CREATE TABLE order_items (
    id          integer PRIMARY KEY,
    order_id    integer       NOT NULL REFERENCES orders(id),
    product_id  integer       NOT NULL REFERENCES products(id),
    quantity    integer       NOT NULL,
    unit_price  numeric(10,2) NOT NULL
);

INSERT INTO users (id, name, email, created_at) VALUES
    (1, 'Анна',  'anna@example.com',  '2025-01-10'),
    (2, 'Борис', 'boris@example.com', '2025-01-11'),
    (3, 'Вера',  'vera@example.com',  '2025-01-12'),
    (4, 'Глеб',  'gle b@example.com', '2025-01-13');

INSERT INTO products (id, name, category, price) VALUES
    (10, 'Книга',   'books',       600),
    (11, 'Ручка',   'stationery',  100),
    (12, 'Рюкзак',  'accessories', 2000),
    (13, 'Блокнот', 'stationery',  300);

INSERT INTO orders (id, user_id, status, created_at, total) VALUES
    (101, 1, 'completed', '2025-02-01', 1200),
    (102, 1, 'cancelled', '2025-02-03', 500),
    (103, 2, 'completed', '2025-02-05', 800),
    (104, 2, 'pending',   '2025-02-06', 2500),
    (105, 4, 'completed', '2025-02-07', 800);

INSERT INTO order_items (id, order_id, product_id, quantity, unit_price) VALUES
    (1, 101, 10, 2, 600),
    (2, 102, 11, 5, 100),
    (3, 103, 10, 1, 600),
    (4, 103, 11, 2, 100),
    (5, 104, 12, 1, 2000),
    (6, 105, 13, 1, 300),
    (7, 105, 11, 5, 100);