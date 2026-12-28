IF DB_ID('RetailDB') IS NULL
    CREATE DATABASE RetailDB;
GO

USE RetailDB;
GO

DROP TABLE IF EXISTS payments, order_items, orders, products, customers;
GO

CREATE TABLE customers (
    customer_id INT         PRIMARY KEY,
    first_name  VARCHAR(30) NOT NULL,
    last_name   VARCHAR(30) NOT NULL,
    city        VARCHAR(30) NOT NULL
);

CREATE TABLE products (
    product_id   INT           PRIMARY KEY,
    product_name VARCHAR(50)   NOT NULL,
    category     VARCHAR(30)   NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE orders (
    order_id        INT  PRIMARY KEY,
    customer_id     INT  NOT NULL REFERENCES customers(customer_id),
    order_date      DATE NOT NULL,
    delivery_rating INT  NULL CHECK (delivery_rating BETWEEN 1 AND 5)
);

CREATE TABLE order_items (
    order_id   INT           NOT NULL REFERENCES orders(order_id),
    product_id INT           NOT NULL REFERENCES products(product_id),
    quantity   INT           NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
    payment_id INT           PRIMARY KEY,
    order_id   INT           NOT NULL REFERENCES orders(order_id),
    amount     DECIMAL(10,2) NOT NULL
);
GO

INSERT INTO customers VALUES
    (1, 'Arun',    'Kumar',  'Chennai'),
    (2, 'Priya',   'Sharma', 'Bengaluru'),
    (3, 'Rahul',   'Mehta',  'Mumbai'),
    (4, 'Divya',   'Nair',   'Chennai'),
    (5, 'Karthik', 'Rao',    'Bengaluru'),
    (6, 'Sneha',   'Iyer',   'Mumbai'),
    (7, 'Vikram',  'Singh',  'Chennai');

INSERT INTO products VALUES
    (101, 'Laptop',       'Electronics', 50000),
    (102, 'Smartphone',   'Electronics', 20000),
    (103, 'Headphones',   'Electronics', 2000),
    (104, 'Office Chair', 'Furniture',   7000),
    (105, 'Study Table',  'Furniture',   9000),
    (106, 'Backpack',     'Accessories', 1500),
    (107, 'Water Bottle', 'Accessories', 500);

INSERT INTO orders VALUES
    (1001, 1, '2026-01-05', 5),
    (1002, 2, '2026-01-12', 4),
    (1003, 3, '2026-01-20', NULL),
    (1004, 1, '2026-02-03', 4),
    (1005, 4, '2026-02-14', NULL),
    (1006, 2, '2026-02-22', 5),
    (1007, 1, '2026-03-02', 3),
    (1008, 5, '2026-03-10', NULL),
    (1009, 2, '2026-03-18', 4),
    (1010, 1, '2026-03-25', NULL),
    (1011, 3, '2026-04-04', 2),
    (1012, 2, '2026-04-11', NULL),
    (1013, 1, '2026-04-19', 5);

INSERT INTO order_items VALUES
    (1001, 101, 1, 50000),
    (1001, 103, 2, 2000),
    (1002, 102, 1, 20000),
    (1002, 106, 2, 1500),
    (1003, 104, 2, 7000),
    (1004, 105, 1, 9000),
    (1004, 107, 4, 500),
    (1005, 102, 1, 20000),
    (1006, 103, 3, 2000),
    (1007, 106, 1, 1500),
    (1007, 107, 2, 500),
    (1008, 101, 1, 50000),
    (1009, 104, 1, 7000),
    (1010, 103, 1, 2000),
    (1011, 105, 2, 9000),
    (1012, 102, 2, 20000),
    (1013, 101, 1, 50000),
    (1013, 106, 1, 1500);

INSERT INTO payments VALUES
    (1,  1001, 54000),
    (2,  1002, 23000),
    (3,  1003, 14000),
    (4,  1004, 11000),
    (5,  1005, 20000),
    (6,  1006, 6000),
    (7,  1008, 50000),
    (8,  1009, 7000),
    (9,  1011, 18000),
    (10, 1013, 51500);
GO

SELECT TOP (5)
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items AS oi
JOIN products AS p
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC;

SELECT
    FORMAT(o.order_date, 'yyyy-MM') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders AS o
JOIN order_items AS oi
    ON oi.order_id = o.order_id
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY sales_month;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS order_count
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 3
ORDER BY order_count DESC;

WITH basket AS (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS order_value
    FROM order_items
    GROUP BY order_id
)
SELECT
    c.city,
    COUNT(*) AS total_orders,
    CAST(AVG(b.order_value) AS DECIMAL(10,2)) AS avg_basket_value
FROM basket AS b
JOIN orders AS o
    ON o.order_id = b.order_id
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY avg_basket_value DESC;

SELECT
    o.order_id,
    o.customer_id,
    o.order_date
FROM orders AS o
LEFT JOIN payments AS p
    ON p.order_id = o.order_id
WHERE p.payment_id IS NULL
ORDER BY o.order_id;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS revenue,
    CAST(100.0 * SUM(oi.quantity * oi.unit_price)
         / SUM(SUM(oi.quantity * oi.unit_price)) OVER ()
         AS DECIMAL(5,2)) AS share_percent
FROM order_items AS oi
JOIN products AS p
    ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;

SELECT TOP (1) WITH TIES
    o.order_date,
    SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders AS o
JOIN order_items AS oi
    ON oi.order_id = o.order_id
GROUP BY o.order_date
ORDER BY total_sales DESC;

SELECT
    c.customer_id,
    CONCAT(
        UPPER(c.first_name), ' ', UPPER(c.last_name),
        ' | Last order: ', FORMAT(MAX(o.order_date), 'dd-MMM-yyyy'),
        ' (', DATEDIFF(DAY, MAX(o.order_date), '2026-04-30'), ' days ago)',
        ' | Spent: Rs. ', FORMAT(ROUND(SUM(oi.quantity * oi.unit_price), 0), 'N0', 'en-IN')
    ) AS customer_summary
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
JOIN order_items AS oi
    ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY c.customer_id;

SELECT
    COUNT(*) AS all_orders,
    COUNT(delivery_rating) AS rated_orders,
    CAST(AVG(delivery_rating * 1.0) AS DECIMAL(4,2)) AS avg_ignoring_null,
    CAST(AVG(ISNULL(delivery_rating, 0) * 1.0) AS DECIMAL(4,2)) AS avg_null_as_zero
FROM orders;

