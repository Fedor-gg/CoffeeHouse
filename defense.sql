PRAGMA foreign_keys = ON;

-- Ожидается ошибка: имя клиента обязательно.

INSERT INTO customers
(first_name, last_name, phone)
VALUES
(NULL, 'Тестов', '+79990000001');

-- Ожидается ошибка: телефон уже зарегистрирован.

INSERT INTO customers
(first_name, last_name, phone)
VALUES
('Тест', 'Клиент', '+79000000001');

-- Ожидается ошибка: цена должна быть положительной.

INSERT INTO products
(product_name, category, price)
VALUES
('Тестовый кофе', 'Кофе', -100);

INSERT INTO customers
(first_name, last_name, phone)
VALUES
('Проверка', 'Default', '+79990000002');

SELECT *
FROM customers
WHERE phone = '+79990000002';

DELETE FROM customers
WHERE phone = '+79990000002';

-- Ожидается ошибка: клиента с таким ID нет.

INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(9999, 1, '2026-12-01 10:00:00', 'Новый');

-- Сохраняем исходные показатели.

SELECT COUNT(*) AS orders_before
FROM orders;

SELECT COUNT(*) AS items_before
FROM order_items;

SELECT COUNT(*) AS payments_before
FROM payments;

BEGIN TRANSACTION;

INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(1, 1, '2026-12-01 12:00:00', 'Завершён');

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(last_insert_rowid(), 1, 2, 180);

INSERT INTO payments
(order_id, payment_date, amount, payment_method, payment_status)
VALUES
(last_insert_rowid(), '2026-12-01 12:05:00',
 360, 'Карта', 'Оплачен');

COMMIT;

SELECT COUNT(*) AS orders_after
FROM orders;

SELECT COUNT(*) AS items_after
FROM order_items;

SELECT COUNT(*) AS payments_after
FROM payments;

SELECT COUNT(*) AS orders_before_rollback
FROM orders;

BEGIN TRANSACTION;

INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(2, 1, '2026-12-02 13:00:00', 'Новый');

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(last_insert_rowid(), 1, 0, 180);

SELECT COUNT(*) AS orders_after_rollback
FROM orders;

BEGIN TRANSACTION;

SAVEPOINT coffee_test;

UPDATE products
SET price = price + 20
WHERE product_id = 1;

SELECT *
FROM products
WHERE product_id = 1;

ROLLBACK TO coffee_test;

RELEASE coffee_test;

COMMIT;

SELECT *
FROM products
WHERE product_id = 1;

DELETE FROM customers
WHERE customer_id = 1;

PRAGMA foreign_key_check;

DROP VIEW IF EXISTS v_public_orders;

CREATE VIEW v_public_orders AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    c.first_name || ' ' || c.last_name AS customer
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

SELECT *
FROM v_public_orders;

PRAGMA table_info(v_public_orders);
