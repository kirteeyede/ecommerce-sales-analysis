-- E-commerce Sales Analysis | PostgreSQL 17
-- Run this script in a database named ecommerce_sales.

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60),
    state VARCHAR(60)
);

CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    unit_price NUMERIC(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    order_status VARCHAR(20)
);

CREATE TABLE order_items (
    order_item_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(10) REFERENCES orders(order_id),
    product_id VARCHAR(10) REFERENCES products(product_id),
    quantity INT NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    discount_pct NUMERIC(4,2) DEFAULT 0
);

-- After importing the four CSV files into their matching tables, run:
-- 1. Overall sales summary (delivered orders only)
SELECT COUNT(DISTINCT o.order_id) AS delivered_orders,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)),2) AS net_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered';

-- 2. Monthly sales trend
SELECT DATE_TRUNC('month', o.order_date)::date AS sales_month,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)),2) AS net_sales
FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY 1 ORDER BY 1;

-- 3. Category performance
SELECT p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)),2) AS net_sales
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category ORDER BY net_sales DESC;

-- 4. Top 5 products
SELECT p.product_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)),2) AS net_sales
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_name ORDER BY net_sales DESC LIMIT 5;

-- 5. Top customers
SELECT c.customer_name,
       COUNT(DISTINCT o.order_id) AS orders_placed,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)),2) AS net_sales
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_name ORDER BY net_sales DESC LIMIT 5;

-- 6. Order value classification using CASE
WITH order_totals AS (
  SELECT o.order_id,
         SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) AS order_value
  FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
  WHERE o.order_status = 'Delivered'
  GROUP BY o.order_id
)
SELECT order_id, ROUND(order_value,2) AS order_value,
       CASE WHEN order_value >= 2000 THEN 'High'
            WHEN order_value >= 800 THEN 'Medium'
            ELSE 'Low' END AS order_segment
FROM order_totals ORDER BY order_value DESC;

-- 7. City-wise sales
SELECT c.city,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)),2) AS net_sales
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.city ORDER BY net_sales DESC;
