PRAGMA foreign_keys = ON;

-- ============================================================
-- 1. ОЧИСТКА БАЗЫ ДАННЫХ
-- Удаление в обратном порядке зависимостей
-- ============================================================

DROP VIEW IF EXISTS v_customer_orders;
DROP VIEW IF EXISTS v_product_catalog;
DROP VIEW IF EXISTS v_payment_history;
DROP VIEW IF EXISTS v_order_form;
DROP VIEW IF EXISTS v_public_orders;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS customers;

-- ============================================================
-- 2. ТАБЛИЦА КЛИЕНТОВ
-- ============================================================

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    email TEXT UNIQUE,
    registration_date TEXT NOT NULL DEFAULT (date('now')),
    bonus_points INTEGER NOT NULL DEFAULT 0
        CHECK (bonus_points >= 0)
);

-- ============================================================
-- 3. ТАБЛИЦА СОТРУДНИКОВ
-- ============================================================

CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    position TEXT NOT NULL
        CHECK (position IN ('Бариста', 'Администратор', 'Кассир')),
    phone TEXT NOT NULL UNIQUE,
    hire_date TEXT NOT NULL,
    salary REAL NOT NULL CHECK (salary > 0)
);

-- ============================================================
-- 4. ТАБЛИЦА ТОВАРОВ
-- ============================================================

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_name TEXT NOT NULL UNIQUE,
    category TEXT NOT NULL
        CHECK (category IN ('Кофе', 'Чай', 'Десерт', 'Напиток')),
    price REAL NOT NULL CHECK (price > 0),
    availability TEXT NOT NULL DEFAULT 'В наличии'
        CHECK (availability IN ('В наличии', 'Нет в наличии'))
);

-- ============================================================
-- 5. ТАБЛИЦА ЗАКАЗОВ
-- ============================================================

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    order_date TEXT NOT NULL DEFAULT (datetime('now')),
    order_status TEXT NOT NULL DEFAULT 'Новый'
        CHECK (
            order_status IN (
                'Новый',
                'Готовится',
                'Завершён',
                'Отменён'
            )
        ),

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id)
        ON DELETE RESTRICT
);

-- ============================================================
-- 6. ТАБЛИЦА СОСТАВА ЗАКАЗОВ
-- ============================================================

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price REAL NOT NULL CHECK (unit_price > 0),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT,

    UNIQUE (order_id, product_id)
);

-- ============================================================
-- 7. ТАБЛИЦА ПЛАТЕЖЕЙ
-- ============================================================

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL UNIQUE,
    payment_date TEXT NOT NULL DEFAULT (datetime('now')),
    amount REAL NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL
        CHECK (
            payment_method IN (
                'Наличные',
                'Карта',
                'Онлайн'
            )
        ),
    payment_status TEXT NOT NULL DEFAULT 'Оплачен'
        CHECK (
            payment_status IN (
                'Оплачен',
                'Ожидает',
                'Возврат'
            )
        ),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT
);

-- ============================================================
-- 8. ЗАПОЛНЕНИЕ ТАБЛИЦЫ КЛИЕНТОВ
-- ============================================================

INSERT INTO customers
(first_name, last_name, phone, email, registration_date, bonus_points)
VALUES
('Анна', 'Иванова', '+79000000001', 'anna@mail.ru', '2026-09-01', 120),
('Дмитрий', 'Смирнов', '+79000000002', 'dmitry@mail.ru', '2026-09-02', 80),
('Мария', 'Петрова', '+79000000003', 'maria@mail.ru', '2026-09-04', 150),
('Александр', 'Кузнецов', '+79000000004', 'alex@mail.ru', '2026-09-06', 40),
('Екатерина', 'Попова', '+79000000005', 'katya@mail.ru', '2026-09-08', 200),
('Максим', 'Васильев', '+79000000006', 'max@mail.ru', '2026-09-10', 65),
('Ольга', 'Соколова', '+79000000007', 'olga@mail.ru', '2026-09-12', 95),
('Иван', 'Михайлов', '+79000000008', 'ivan@mail.ru', '2026-09-14', 30),
('Анастасия', 'Новикова', '+79000000009', 'nastya@mail.ru', '2026-09-16', 175),
('Артём', 'Фёдоров', '+79000000010', 'artem@mail.ru', '2026-09-18', 110),
('Полина', 'Морозова', '+79000000011', 'polina@mail.ru', '2026-09-20', 50),
('Кирилл', 'Волков', '+79000000012', 'kirill@mail.ru', '2026-09-22', 90),
('София', 'Алексеева', '+79000000013', 'sofia@mail.ru', '2026-09-24', 135),
('Роман', 'Лебедев', '+79000000014', 'roman@mail.ru', '2026-09-26', 70),
('Виктория', 'Семёнова', '+79000000015', 'vika@mail.ru', '2026-09-28', 25);

-- ============================================================
-- 9. ЗАПОЛНЕНИЕ ТАБЛИЦЫ СОТРУДНИКОВ
-- ============================================================

INSERT INTO employees
(first_name, last_name, position, phone, hire_date, salary)
VALUES
('Елена', 'Орлова', 'Бариста', '+79110000001', '2025-03-10', 45000),
('Сергей', 'Белов', 'Бариста', '+79110000002', '2025-05-15', 48000),
('Марина', 'Крылова', 'Администратор', '+79110000003', '2024-11-01', 60000),
('Андрей', 'Зайцев', 'Кассир', '+79110000004', '2025-08-20', 42000),
('Наталья', 'Громова', 'Бариста', '+79110000005', '2026-01-12', 46000);

-- ============================================================
-- 10. ЗАПОЛНЕНИЕ ТАБЛИЦЫ ТОВАРОВ
-- ============================================================

INSERT INTO products
(product_name, category, price, availability)
VALUES
('Эспрессо', 'Кофе', 120, 'В наличии'),
('Американо', 'Кофе', 150, 'В наличии'),
('Капучино', 'Кофе', 220, 'В наличии'),
('Латте', 'Кофе', 240, 'В наличии'),
('Раф', 'Кофе', 280, 'В наличии'),
('Зелёный чай', 'Чай', 130, 'В наличии'),
('Чёрный чай', 'Чай', 120, 'В наличии'),
('Чизкейк', 'Десерт', 260, 'В наличии'),
('Круассан', 'Десерт', 170, 'В наличии'),
('Шоколадный маффин', 'Десерт', 150, 'В наличии'),
('Какао', 'Напиток', 180, 'В наличии'),
('Молочный коктейль', 'Напиток', 210, 'В наличии');

-- ============================================================
-- 11. ЗАПОЛНЕНИЕ ТАБЛИЦЫ ЗАКАЗОВ
-- ============================================================

INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(1, 1, '2026-11-01 09:15:00', 'Завершён'),
(2, 2, '2026-11-01 10:20:00', 'Завершён'),
(3, 1, '2026-11-02 11:30:00', 'Завершён'),
(4, 3, '2026-11-02 12:45:00', 'Завершён'),
(5, 2, '2026-11-03 09:00:00', 'Завершён'),
(6, 4, '2026-11-03 14:10:00', 'Завершён'),
(7, 1, '2026-11-04 10:00:00', 'Завершён'),
(8, 5, '2026-11-04 13:20:00', 'Завершён'),
(9, 2, '2026-11-05 09:40:00', 'Завершён'),
(10, 3, '2026-11-05 15:15:00', 'Завершён'),
(11, 1, '2026-11-06 11:10:00', 'Завершён'),
(12, 4, '2026-11-06 16:30:00', 'Завершён'),
(13, 5, '2026-11-07 10:45:00', 'Завершён'),
(14, 2, '2026-11-07 14:00:00', 'Завершён'),
(15, 1, '2026-11-08 12:00:00', 'Завершён'),
(1, 3, '2026-11-09 09:30:00', 'Завершён'),
(2, 2, '2026-11-09 13:00:00', 'Готовится'),
(3, 5, '2026-11-10 15:30:00', 'Новый');

-- ============================================================
-- 12. ЗАПОЛНЕНИЕ ТАБЛИЦЫ СОСТАВА ЗАКАЗОВ
-- ============================================================

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(1, 3, 1, 220),
(1, 9, 1, 170),

(2, 2, 2, 150),

(3, 4, 1, 240),
(3, 8, 1, 260),

(4, 1, 2, 120),

(5, 5, 1, 280),
(5, 10, 2, 150),

(6, 6, 1, 130),
(6, 9, 2, 170),

(7, 3, 2, 220),

(8, 11, 1, 180),
(8, 10, 1, 150),

(9, 4, 1, 240),
(9, 8, 1, 260),

(10, 2, 1, 150),
(10, 9, 1, 170),

(11, 5, 1, 280),

(12, 7, 2, 120),

(13, 3, 1, 220),
(13, 8, 1, 260),

(14, 1, 2, 120),
(14, 10, 1, 150),

(15, 4, 1, 240),
(15, 9, 1, 170),

(16, 3, 1, 220),
(16, 8, 1, 260),

(17, 2, 2, 150),

(18, 5, 1, 280);

-- ============================================================
-- 13. ЗАПОЛНЕНИЕ ТАБЛИЦЫ ПЛАТЕЖЕЙ
-- ============================================================

INSERT INTO payments
(order_id, payment_date, amount, payment_method, payment_status)
VALUES
(1, '2026-11-01 09:20:00', 390, 'Карта', 'Оплачен'),
(2, '2026-11-01 10:25:00', 300, 'Наличные', 'Оплачен'),
(3, '2026-11-02 11:35:00', 500, 'Онлайн', 'Оплачен'),
(4, '2026-11-02 12:50:00', 240, 'Карта', 'Оплачен'),
(5, '2026-11-03 09:05:00', 580, 'Наличные', 'Оплачен'),
(6, '2026-11-03 14:15:00', 470, 'Карта', 'Оплачен'),
(7, '2026-11-04 10:05:00', 440, 'Онлайн', 'Оплачен'),
(8, '2026-11-04 13:25:00', 330, 'Карта', 'Оплачен'),
(9, '2026-11-05 09:45:00', 500, 'Наличные', 'Оплачен'),
(10, '2026-11-05 15:20:00', 320, 'Карта', 'Оплачен'),
(11, '2026-11-06 11:15:00', 280, 'Онлайн', 'Оплачен'),
(12, '2026-11-06 16:35:00', 240, 'Наличные', 'Оплачен'),
(13, '2026-11-07 10:50:00', 480, 'Карта', 'Оплачен'),
(14, '2026-11-07 14:05:00', 390, 'Онлайн', 'Оплачен'),
(15, '2026-11-08 12:05:00', 410, 'Карта', 'Оплачен'),
(16, '2026-11-09 09:35:00', 480, 'Карта', 'Оплачен');

-- NULL в payments для заказов 17 и 18 означает,
-- что платёж пока не зарегистрирован.
-- Это не ноль и не пустая строка.

-- ============================================================
-- 14. СОЗДАНИЕ ИНДЕКСОВ
-- ============================================================

CREATE INDEX idx_orders_date
ON orders(order_date);

CREATE INDEX idx_orders_customer
ON orders(customer_id);

CREATE INDEX idx_orders_employee
ON orders(employee_id);

CREATE INDEX idx_order_items_product
ON order_items(product_id);

CREATE INDEX idx_payments_order
ON payments(order_id);

-- ============================================================
-- 15. ПРОВЕРКА КОЛИЧЕСТВА ЗАПИСЕЙ
-- ============================================================

SELECT 'customers' AS table_name, COUNT(*) AS total
FROM customers

UNION ALL

SELECT 'employees', COUNT(*)
FROM employees

UNION ALL

SELECT 'products', COUNT(*)
FROM products

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items

UNION ALL

SELECT 'payments', COUNT(*)
FROM payments;

-- ============================================================
-- 16. ПРОВЕРКА ВНЕШНИХ КЛЮЧЕЙ
-- ============================================================

PRAGMA foreign_key_check;