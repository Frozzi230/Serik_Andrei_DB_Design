# Проектирование и оптимизация реляционной БД «Онлайн-магазин»

**Выполнил:** Серик Андрей  
**СУБД:** PostgreSQL  
**Предметная область:** Онлайн-магазин электроники

---

## 1. Проектирование ER-диаграммы

### Сущности (8 шт.) и атрибуты:
1. **customers** (Покупатели) — `customer_id` (PK), `first_name`, `last_name`, `email`, `phone`, `registration_date`
2. **categories** (Категории) — `category_id` (PK), `category_name`, `description`
3. **products** (Товары) — `product_id` (PK), `product_name`, `category_id` (FK), `price`, `stock_quantity`
4. **orders** (Заказы) — `order_id` (PK), `customer_id` (FK), `order_date`, `status`, `total_amount`
5. **order_items** (Позиции заказа) — `order_item_id` (PK), `order_id` (FK), `product_id` (FK), `quantity`, `unit_price`
6. **payments** (Платежи) — `payment_id` (PK), `order_id` (FK), `payment_date`, `amount`, `payment_method`, `payment_status`
7. **deliveries** (Доставки) — `delivery_id` (PK), `order_id` (FK), `address`, `delivery_date`, `delivery_status`
8. **reviews** (Отзывы) — `review_id` (PK), `product_id` (FK), `customer_id` (FK), `rating`, `comment`, `review_date`

### Связи:
- `customers` 1:N `orders` — один покупатель совершает много заказов
- `categories` 1:N `products` — одна категория содержит много товаров
- `orders` 1:N `order_items` — один заказ состоит из многих позиций
- `products` 1:N `order_items` — один товар встречается во многих заказах
- `orders` 1:1 `payments` — у заказа один платёж
- `orders` 1:1 `deliveries` — у заказа одна доставка
- `customers` 1:N `reviews`, `products` 1:N `reviews`

### ER-диаграмма (код dbdiagram.io):

```dbml
Table customers {
  customer_id int [pk, increment]
  first_name varchar
  last_name varchar
  email varchar [unique]
  phone varchar
  registration_date timestamp
}

Table categories {
  category_id int [pk, increment]
  category_name varchar [unique]
  description text
}

Table products {
  product_id int [pk, increment]
  product_name varchar
  category_id int [ref: > categories.category_id]
  price numeric
  stock_quantity int
}

Table orders {
  order_id int [pk, increment]
  customer_id int [ref: > customers.customer_id]
  order_date timestamp
  status varchar
  total_amount numeric
}

Table order_items {
  order_item_id int [pk, increment]
  order_id int [ref: > orders.order_id]
  product_id int [ref: > products.product_id]
  quantity int
  unit_price numeric
}

Table payments {
  payment_id int [pk, increment]
  order_id int [ref: - orders.order_id]
  payment_date timestamp
  amount numeric
  payment_method varchar
  payment_status varchar
}

Table deliveries {
  delivery_id int [pk, increment]
  order_id int [ref: - orders.order_id]
  address text
  delivery_date timestamp
  delivery_status varchar
}

Table reviews {
  review_id int [pk, increment]
  product_id int [ref: > products.product_id]
  customer_id int [ref: > customers.customer_id]
  rating int
  comment text
  review_date timestamp
}
```

<img width="1283" height="850" alt="ER-диаграмма" src="https://github.com/user-attachments/assets/4d8deca7-2450-4161-99ee-9b3e74d738c5" />
