-- =====================================================
-- PostgreSQL FOREIGN KEY: Online Shop Database
-- =====================================================

-- Qayta ishga tushirish uchun eski jadvallarni o'chirish
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- =====================================================
-- 1-BOSQICH: Jadval yaratish
-- =====================================================

CREATE TABLE users (
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email     VARCHAR(100) UNIQUE,
    age       INT
);

CREATE TABLE categories (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE
);

-- products -> categories bilan bog'lanish (category_id orqali)
CREATE TABLE products (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(150) NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- orders -> users bilan bog'lanish (user_id orqali)
CREATE TABLE orders (
    id          SERIAL PRIMARY KEY,
    user_id     INT,
    total_price DECIMAL(10,2) NOT NULL,
    order_date  DATE,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- =====================================================
-- 2-BOSQICH: Ma'lumot qo'shish
-- =====================================================

-- 5 ta user
INSERT INTO users (full_name, email, age) VALUES
    ('Ali Valiyev',      'ali@mail.com',    25),
    ('Madina Karimova',  'madina@mail.com', 22),
    ('Jasur Toshmatov',  'jasur@mail.com',  30),
    ('Nilufar Aliyeva',  'nilufar@mail.com',28),
    ('Bekzod Rahimov',   'bekzod@mail.com', 35);

-- 4 ta category
INSERT INTO categories (name) VALUES
    ('Elektronika'),
    ('Kiyim'),
    ('Kitoblar'),
    ('Oziq-ovqat');

-- Har bir category uchun kamida 2 ta product
INSERT INTO products (name, price, category_id) VALUES
    ('Smartfon',        3500000.00, 1),
    ('Noutbuk',         8500000.00, 1),
    ('Futbolka',         120000.00, 2),
    ('Kurtka',           450000.00, 2),
    ('SQL asoslari',      95000.00, 3),
    ('Python kitobi',    110000.00, 3),
    ('Guruch (5 kg)',     75000.00, 4),
    ('Yog'' (1 l)',       28000.00, 4);

-- 5 ta order
INSERT INTO orders (user_id, total_price, order_date) VALUES
    (1, 3500000.00, '2026-11-01'),
    (2,  570000.00, '2026-11-05'),
    (3, 8500000.00, '2026-11-10'),
    (4,  205000.00, '2026-11-15'),
    (5,  103000.00, '2026-11-20');

-- Tekshirish
SELECT * FROM users;
SELECT * FROM categories;
SELECT * FROM products;
SELECT * FROM orders;

-- =====================================================
-- 3-BOSQICH: FOREIGN KEY amaliyoti
-- =====================================================

-- 1) Mavjud bo'lmagan category_id bilan product qo'shishga urinish
--    XATO: Key (category_id)=(99) is not present in table "categories"
INSERT INTO products (name, price, category_id)
VALUES ('Test mahsulot', 10000.00, 99);

-- 2) Mavjud bo'lmagan user_id bilan order qo'shishga urinish
--    XATO: Key (user_id)=(99) is not present in table "users"
INSERT INTO orders (user_id, total_price, order_date)
VALUES (99, 50000.00, CURRENT_DATE);

-- 3) Product bog'langan category'ni o'chirishga urinish
--    XATO: update or delete on table "categories" violates foreign key
--    constraint on table "products"
DELETE FROM categories WHERE id = 1;

-- 4) FOREIGN KEY orqali bog'langan ustunni ALTER TABLE yordamida yaratish
--    (orders jadvaliga product_id ustuni qo'shamiz va uni products bilan bog'laymiz)
ALTER TABLE orders
    ADD COLUMN product_id INT;

ALTER TABLE orders
    ADD CONSTRAINT fk_orders_product
    FOREIGN KEY (product_id) REFERENCES products(id);

-- 5) FOREIGN KEY constraint nomini o'zingiz belgilash
--    Avval eski (avtomatik nomli) constraintlarni o'chiramiz:
--    PostgreSQL avtomatik nomi: products_category_id_fkey, orders_user_id_fkey
ALTER TABLE products DROP CONSTRAINT products_category_id_fkey;
ALTER TABLE orders   DROP CONSTRAINT orders_user_id_fkey;

--    Endi o'zimiz nom beramiz:
ALTER TABLE products
    ADD CONSTRAINT fk_products_category
    FOREIGN KEY (category_id) REFERENCES categories(id);

ALTER TABLE orders
    ADD CONSTRAINT fk_orders_user
    FOREIGN KEY (user_id) REFERENCES users(id);

-- 6) FOREIGN KEY constraint'ni o'chirib, qaytadan yaratish
ALTER TABLE products
    DROP CONSTRAINT fk_products_category;

ALTER TABLE products
    ADD CONSTRAINT fk_products_category
    FOREIGN KEY (category_id) REFERENCES categories(id);

-- Constraintlarni ko'rish
SELECT conname AS constraint_name,
       conrelid::regclass AS table_name,
       pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE contype = 'f';