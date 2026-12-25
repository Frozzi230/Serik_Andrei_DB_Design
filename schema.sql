-- DDL-скрипт для PostgreSQL
-- Онлайн-магазин электроники

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE CHECK (email LIKE '%@%.%'),
    phone VARCHAR(20),
    registration_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    category_id INT NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'processing', 'shipped', 'completed', 'cancelled')),
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0)
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(product_id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    UNIQUE (order_id, product_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(30) NOT NULL CHECK (payment_method IN ('card', 'cash', 'online_wallet')),
    payment_status VARCHAR(20) NOT NULL CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded'))
);

CREATE TABLE deliveries (
    delivery_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    address TEXT NOT NULL,
    delivery_date TIMESTAMP,
    delivery_status VARCHAR(30) NOT NULL DEFAULT 'pending' CHECK (delivery_status IN ('pending', 'in_transit', 'delivered', 'returned'))
);

CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    product_id INT NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    customer_id INT NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    review_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Тестовые данные

INSERT INTO categories (category_name, description) VALUES 
('Смартфоны', 'Мобильные устройства'),
('Ноутбуки', 'Портативные ПК'),
('Аксессуары', 'Кабели и зарядки');

INSERT INTO products (product_name, category_id, price, stock_quantity) VALUES 
('iPhone 15', 1, 90000.00, 15),
('Samsung Galaxy S24', 1, 85000.00, 20),
('MacBook Air M2', 2, 120000.00, 10),
('Lenovo IdeaPad', 2, 65000.00, 12),
('Зарядка Type-C', 3, 2500.00, 100);

INSERT INTO customers (first_name, last_name, email, phone) VALUES 
('Иван', 'Петров', 'ivan@mail.ru', '+79001112233'),
('Мария', 'Сидорова', 'maria@mail.ru', '+79004445566'),
('Алексей', 'Иванов', 'alex@mail.ru', '+79007778899'),
('Елена', 'Смирнова', 'elena@mail.ru', '+79001231212');

INSERT INTO orders (customer_id, order_date, status, total_amount) VALUES 
(1, NOW() - INTERVAL '10 days', 'completed', 90000.00),
(1, NOW() - INTERVAL '5 days', 'completed', 2500.00),
(2, NOW() - INTERVAL '8 days', 'completed', 120000.00),
(3, NOW() - INTERVAL '3 days', 'processing', 85000.00),
(4, NOW() - INTERVAL '1 day', 'new', 65000.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 90000.00),
(2, 5, 1, 2500.00),
(3, 3, 1, 120000.00),
(4, 2, 1, 85000.00),
(5, 4, 1, 65000.00);

INSERT INTO payments (order_id, amount, payment_method, payment_status) VALUES 
(1, 90000.00, 'card', 'paid'),
(2, 2500.00, 'online_wallet', 'paid'),
(3, 120000.00, 'card', 'paid'),
(4, 85000.00, 'card', 'pending'),
(5, 65000.00, 'cash', 'pending');

INSERT INTO deliveries (order_id, address, delivery_status) VALUES 
(1, 'г. Москва, ул. Ленина 1', 'delivered'),
(2, 'г. Москва, ул. Ленина 1', 'delivered'),
(3, 'г. СПб, Невский пр. 10', 'delivered'),
(4, 'г. Казань, ул. Баумана 5', 'in_transit'),
(5, 'г. Москва, ул. Тверская 7', 'pending');

INSERT INTO reviews (product_id, customer_id, rating, comment) VALUES 
(1, 1, 5, 'Отличный смартфон'),
(3, 2, 5, 'Быстрый ноутбук'),
(5, 1, 4, 'Хороший кабель');
