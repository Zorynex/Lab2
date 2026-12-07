-- Лабораторная работа №2. Вариант 8.

-- 1. Выбрать номера заказов, в которых для тортов требуется подарочная упаковка.
SELECT DISTINCT order_id
FROM order_items
WHERE product_id = 109
  AND packaging = 'Подарочная';

-- 2. Выбрать все даты заказов, доставленных в Москву, срок сборки которых не превышал двух дней.
SELECT DISTINCT order_date
FROM orders
WHERE delivery_address ~* '^[[:space:]]*((г[.]?|город)[[:space:]]*)?москва([[:space:],.]|$)'
  AND assembly_deadline - order_date <= 2;

-- 3. Создать таблицу, содержащую данные 2 запроса с указанием адресов доставки.
SELECT order_id, order_date, assembly_deadline, delivery_address
INTO selected_orders
FROM orders
WHERE delivery_address ~* '^[[:space:]]*((г[.]?|город)[[:space:]]*)?москва([[:space:],.]|$)'
  AND assembly_deadline - order_date <= 2;

ALTER TABLE selected_orders
ADD CONSTRAINT selected_orders_pkey PRIMARY KEY (order_id);

-- 4. Добавить в созданную таблицу заказы, в которых встречается больше 20 упаковок одного вида товара.
INSERT INTO selected_orders (order_id, order_date, assembly_deadline, delivery_address)
SELECT DISTINCT
    o.order_id,
    o.order_date,
    o.assembly_deadline,
    o.delivery_address
FROM orders AS o
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE oi.quantity > 20
  AND NOT EXISTS (
      SELECT 1
      FROM selected_orders AS s
      WHERE s.order_id = o.order_id
  );

-- 5. В созданной таблице для всех товаров, заказанных в летний период увеличить срок сборки на два дня.
UPDATE selected_orders
SET assembly_deadline = assembly_deadline + 2
WHERE EXTRACT(MONTH FROM order_date) BETWEEN 6 AND 8;

-- 6. Удалить из созданной таблицы все записи для товаров, доставляемых не в Москву.
DELETE FROM selected_orders
WHERE NOT (
    delivery_address ~* '^[[:space:]]*((г[.]?|город)[[:space:]]*)?москва([[:space:],.]|$)'
);

-- 7. Посчитать сколько видов товаров содержит каждый из заказов, сделанных с сентября по ноябрь.
SELECT
    o.order_id,
    COUNT(DISTINCT oi.product_id) AS product_types_count
FROM orders AS o
JOIN order_items AS oi
    ON o.order_id = oi.order_id
WHERE EXTRACT(MONTH FROM o.order_date) BETWEEN 9 AND 11
GROUP BY o.order_id
ORDER BY o.order_id;
