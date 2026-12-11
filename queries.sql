-- 1. Все клиенты
SELECT *
FROM customers;

-- 2. Все товары кофейни
SELECT *
FROM products
ORDER BY product_name;

-- 3. Все заказы с именами клиентов
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer,
    o.order_date,
    o.order_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- 4. Цепочка из четырёх таблиц:
-- клиент, заказ, состав заказа, товар
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    o.order_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS item_total
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id;

-- 5. Заказы и сотрудники, которые их обслуживали
SELECT
    o.order_id,
    e.first_name || ' ' || e.last_name AS employee,
    o.order_date,
    o.order_status
FROM orders o
JOIN employees e ON o.employee_id = e.employee_id;

-- 6. Количество заказов каждого клиента
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS orders_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- 7. Клиенты, сделавшие более одного заказа
SELECT
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS orders_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING COUNT(o.order_id) > 1;

-- 8. Общая выручка по способам оплаты
SELECT
    payment_method,
    SUM(amount) AS total_income
FROM payments
WHERE payment_status = 'Оплачен'
GROUP BY payment_method;

-- 9. Популярность товаров
SELECT
    p.product_name,
    SUM(oi.quantity) AS sold_quantity
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Завершён'
GROUP BY p.product_id
ORDER BY sold_quantity DESC;

-- 10. Сортировка товаров по категории и цене
SELECT
    product_name,
    category,
    price
FROM products
ORDER BY category ASC, price DESC;

-- 11. Поиск товаров по части названия
SELECT *
FROM products
WHERE product_name LIKE '%Капучино%';

-- 12. Подзапрос: товары дороже средней цены
SELECT *
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

-- 13. CTE: сумма покупок каждого клиента
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(p.amount) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.payment_status = 'Оплачен'
    GROUP BY c.customer_id
)
SELECT *
FROM customer_spending
ORDER BY total_spent DESC;

-- 14. Средняя стоимость заказа
SELECT
    ROUND(AVG(order_total), 2) AS average_order
FROM (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
);

-- ============================================================
-- РЕЗЕРВНОЕ КОПИРОВАНИЕ ТАБЛИЦЫ
-- ============================================================

CREATE TABLE IF NOT EXISTS customers_backup AS
SELECT * FROM customers WHERE 0;

DELETE FROM customers_backup;

INSERT INTO customers_backup
SELECT * FROM customers;

-- Сравнение количества записей
SELECT
    (SELECT COUNT(*) FROM customers) AS original_count,
    (SELECT COUNT(*) FROM customers_backup) AS backup_count;

-- ============================================================
-- ВИДЫ-МЕНЮ
-- ============================================================

-- Вид 1. Информация о клиентах и их заказах
DROP VIEW IF EXISTS v_customer_orders;

CREATE VIEW v_customer_orders AS
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    o.order_id,
    o.order_date,
    o.order_status
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- Вид 2. Каталог товаров
DROP VIEW IF EXISTS v_product_catalog;

CREATE VIEW v_product_catalog AS
SELECT
    product_name,
    category,
    price,
    availability
FROM products;

-- Вид 3. Оплаты
DROP VIEW IF EXISTS v_payment_history;

CREATE VIEW v_payment_history AS
SELECT
    p.payment_id,
    p.order_id,
    p.payment_date,
    p.amount,
    p.payment_method,
    p.payment_status
FROM payments p;

-- ============================================================
-- ВИД-ФОРМА
-- ============================================================

DROP VIEW IF EXISTS v_order_form;

CREATE VIEW v_order_form AS
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer,
    e.first_name || ' ' || e.last_name AS employee,
    date(o.order_date) AS order_date,
    ROUND(
        SUM(oi.quantity * oi.unit_price), 2
    ) AS total_cost,
    o.order_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN employees e ON o.employee_id = e.employee_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id;

-- Проверка видов
SELECT * FROM v_customer_orders;
SELECT * FROM v_product_catalog;
SELECT * FROM v_payment_history;
SELECT * FROM v_order_form;

-- ============================================================
-- ИНДЕКСЫ И ПЛАНЫ ЗАПРОСОВ
-- ============================================================

-- План до создания индекса
EXPLAIN QUERY PLAN
SELECT *
FROM orders
WHERE order_date = '2026-11-01';

-- Индекс для поиска заказов по дате
CREATE INDEX IF NOT EXISTS idx_orders_date
ON orders(order_date);

-- План после создания индекса
EXPLAIN QUERY PLAN
SELECT *
FROM orders
WHERE order_date = '2026-11-01';

-- Дополнительные индексы
CREATE INDEX IF NOT EXISTS idx_orders_customer
ON orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product
ON order_items(product_id);

CREATE INDEX IF NOT EXISTS idx_payments_order
ON payments(order_id);

-- ============================================================
-- МАССОВЫЕ ИЗМЕНЕНИЯ
-- ПРАВИЛО ДВУХ ШАГОВ
-- ============================================================

-- Шаг 1. Проверяем товары, стоимость которых ниже 100 рублей
SELECT *
FROM products
WHERE price < 100;

-- Шаг 2. Повышаем стоимость таких товаров
UPDATE products
SET price = price + 10
WHERE price < 100;

-- Шаг 1. Проверяем отменённые заказы
SELECT *
FROM orders
WHERE order_status = 'Отменён';

-- Шаг 2. Удаляем отменённые заказы
-- Если есть связанные позиции или платежи,
-- ON DELETE RESTRICT запретит удаление.
DELETE FROM orders
WHERE order_status = 'Отменён';