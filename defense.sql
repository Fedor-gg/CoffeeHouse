PRAGMA foreign_keys = ON;

-- ============================================================
-- 1. ПРОВЕРКА NOT NULL
-- ============================================================

-- Ожидается ошибка: имя клиента обязательно.

INSERT INTO customers
(first_name, last_name, phone)
VALUES
(NULL, 'Тестов', '+79990000001');

-- ============================================================
-- 2. ПРОВЕРКА UNIQUE
-- ============================================================

-- Ожидается ошибка: телефон уже зарегистрирован.

INSERT INTO customers
(first_name, last_name, phone)
VALUES
('Тест', 'Клиент', '+79000000001');

-- ============================================================
-- 3. ПРОВЕРКА CHECK
-- ============================================================

-- Ожидается ошибка: цена должна быть положительной.

INSERT INTO products
(product_name, category, price)
VALUES
('Тестовый кофе', 'Кофе', -100);

-- ============================================================
-- 4. ПРОВЕРКА DEFAULT
-- ============================================================

-- Создаём клиента без указания дополнительных полей.

INSERT INTO customers
(first_name, last_name, phone)
VALUES
('Проверка', 'Default', '+79990000002');

-- Проверяем автоматически заданное значение.
SELECT *
FROM customers
WHERE phone = '+79990000002';

-- Удаляем тестового клиента.
DELETE FROM customers
WHERE phone = '+79990000002';

-- ============================================================
-- 5. ПРОВЕРКА FOREIGN KEY
-- ============================================================

-- Ожидается ошибка: клиента с таким ID нет.

INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(9999, 1, '2026-12-01 10:00:00', 'Новый');

-- ============================================================
-- 6. ТРАНЗАКЦИЯ С COMMIT
-- ============================================================

-- Сохраняем исходные показатели.
SELECT COUNT(*) AS orders_before
FROM orders;

SELECT COUNT(*) AS items_before
FROM order_items;

SELECT COUNT(*) AS payments_before
FROM payments;

BEGIN TRANSACTION;

-- Шаг 1. Создаём заказ.
INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(1, 1, '2026-12-01 12:00:00', 'Завершён');

-- Сохраняем ID нового заказа.
-- last_insert_rowid() относится к последнему INSERT
-- в текущем соединении.

-- Шаг 2. Добавляем товар в заказ.
INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(last_insert_rowid(), 1, 2, 180);

-- Шаг 3. Регистрируем оплату.
INSERT INTO payments
(order_id, payment_date, amount, payment_method, payment_status)
VALUES
(last_insert_rowid(), '2026-12-01 12:05:00',
 360, 'Карта', 'Оплачен');

COMMIT;

-- Проверяем результат.
SELECT COUNT(*) AS orders_after
FROM orders;

SELECT COUNT(*) AS items_after
FROM order_items;

SELECT COUNT(*) AS payments_after
FROM payments;

-- ============================================================
-- 7. ТРАНЗАКЦИЯ С ROLLBACK
-- ============================================================

-- Запоминаем количество заказов.
SELECT COUNT(*) AS orders_before_rollback
FROM orders;

BEGIN TRANSACTION;

-- Первый шаг: добавляем заказ.
INSERT INTO orders
(customer_id, employee_id, order_date, order_status)
VALUES
(2, 1, '2026-12-02 13:00:00', 'Новый');

-- Второй шаг: намеренно нарушаем CHECK.
-- quantity должна быть больше нуля.
-- Выполнить эту команду отдельно.

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(last_insert_rowid(), 1, 0, 180);

-- После появления ошибки выполнить:
-- ROLLBACK;

-- После отката проверить количество заказов.
SELECT COUNT(*) AS orders_after_rollback
FROM orders;

-- ============================================================
-- 8. SAVEPOINT
-- ============================================================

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

-- Проверяем, что цена вернулась к исходной.
SELECT *
FROM products
WHERE product_id = 1;

-- ============================================================
-- 9. ПРОВЕРКА ЗАПРЕТА УДАЛЕНИЯ
-- ============================================================

-- Клиент имеет связанные заказы.
-- ON DELETE RESTRICT должен запретить удаление.

DELETE FROM customers
WHERE customer_id = 1;

-- ============================================================
-- 10. ПРОВЕРКА ВНЕШНИХ КЛЮЧЕЙ
-- ============================================================

PRAGMA foreign_key_check;

-- ============================================================
-- 11. БЕЗОПАСНОЕ ПРЕДСТАВЛЕНИЕ
-- ============================================================

DROP VIEW IF EXISTS v_public_orders;

CREATE VIEW v_public_orders AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    c.first_name || ' ' || c.last_name AS customer
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Проверяем безопасное представление.
SELECT *
FROM v_public_orders;

-- Проверяем состав колонок.
-- Номер телефона в представление не входит.
PRAGMA table_info(v_public_orders);