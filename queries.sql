-- 4. Запрос с использованием CTE (WITH)
-- Топ-3 категории по выручке, где средняя цена проданной единицы выше средней по магазину

WITH category_sales AS (
    SELECT 
        c.category_name,
        SUM(oi.quantity * oi.unit_price) AS total_revenue,
        SUM(oi.quantity) AS total_items_sold,
        AVG(oi.unit_price) AS avg_item_price,
        COUNT(DISTINCT o.order_id) AS orders_count
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    JOIN categories c ON p.category_id = c.category_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status != 'cancelled'
    GROUP BY c.category_name
),
overall_stats AS (
    SELECT AVG(unit_price) AS global_avg_price FROM order_items
)
SELECT 
    cs.category_name,
    cs.total_revenue,
    cs.total_items_sold,
    cs.orders_count,
    ROUND(cs.avg_item_price, 2) AS avg_item_price
FROM category_sales cs
CROSS JOIN overall_stats os
WHERE cs.avg_item_price > os.global_avg_price
ORDER BY cs.total_revenue DESC
LIMIT 3;

-- 5. Запрос с JOIN (INNER + LEFT)
-- Клиенты, их заказы, количество позиций и статус оплаты

SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_id,
    o.status AS order_status,
    COUNT(oi.order_item_id) AS items_in_order,
    COALESCE(p.payment_status, 'Нет оплаты') AS payment_status
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products pr ON oi.product_id = pr.product_id
LEFT JOIN payments p ON o.order_id = p.order_id
LEFT JOIN deliveries d ON o.order_id = d.order_id
GROUP BY c.customer_id, c.first_name, c.last_name, o.order_id, o.status, p.payment_status
ORDER BY o.order_id;

-- 6. Запрос с оконными функциями
-- Накопительная сумма, ранг заказа и дата предыдущего заказа

SELECT 
    o.order_id,
    o.customer_id,
    o.order_date,
    o.total_amount,
    SUM(o.total_amount) OVER (
        PARTITION BY o.customer_id 
        ORDER BY o.order_date 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_customer_spend,
    RANK() OVER (
        PARTITION BY o.customer_id 
        ORDER BY o.total_amount DESC
    ) AS order_rank_by_amount,
    LAG(o.order_date) OVER (
        PARTITION BY o.customer_id 
        ORDER BY o.order_date
    ) AS previous_order_date
FROM orders o
ORDER BY o.customer_id, o.order_date;

-- 7. Анализ производительности и оптимизация

-- План до оптимизации:
EXPLAIN ANALYZE
SELECT c.customer_id, c.email, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.email;

-- Создание индексов:
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_products_category_id ON products(category_id);

-- Обновление статистики:
ANALYZE;

-- План после оптимизации:
EXPLAIN ANALYZE
SELECT c.customer_id, c.email, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.email;
