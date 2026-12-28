-- Day 7, Set 3: Retail Returns and Refunds
IF DB_ID('ReturnsDB') IS NULL CREATE DATABASE ReturnsDB;
GO
USE ReturnsDB;
GO
DROP VIEW IF EXISTS v_store_refunds;
DROP TABLE IF EXISTS refunds, returns, sales, employees, customers, products, stores;

CREATE TABLE stores    (store_id INT PRIMARY KEY, store_name VARCHAR(30), region VARCHAR(10));
CREATE TABLE products  (product_id INT PRIMARY KEY, product_name VARCHAR(30));
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30));
CREATE TABLE employees (emp_id INT PRIMARY KEY, emp_name VARCHAR(30),
                        manager_id INT REFERENCES employees);
CREATE TABLE sales     (sale_id INT PRIMARY KEY, product_id INT REFERENCES products,
                        customer_id INT REFERENCES customers,
                        store_id INT REFERENCES stores, qty INT);
CREATE TABLE returns   (return_id INT PRIMARY KEY, sale_id INT REFERENCES sales, qty INT);
CREATE TABLE refunds   (refund_id INT PRIMARY KEY,
                        return_id INT NULL REFERENCES returns, amount DECIMAL(10,2));

INSERT INTO stores VALUES (1,'Chennai Central','South'),(2,'Bengaluru Hub','South'),
(3,'Kochi Mall','South'),(4,'Mumbai One','West'),(5,'Pune Point','West');
INSERT INTO products VALUES (1,'Laptop'),(2,'Headphones'),(3,'Backpack'),(4,'Bottle'),(5,'Chair');
INSERT INTO customers VALUES (1,'Arun'),(2,'Priya'),(3,'Rahul'),(4,'Sneha');
INSERT INTO employees VALUES (1,'Meena',NULL),(2,'Karthik',1),(3,'Divya',1),(4,'Vikram',2);
INSERT INTO sales VALUES (1,1,1,1,20),(2,2,2,1,10),(3,3,3,2,50),(4,4,4,3,40),
(5,2,1,4,30),(6,5,2,5,15),(7,1,3,4,10);
INSERT INTO returns VALUES (1,1,1),(2,2,3),(3,3,2),(4,4,8),(5,5,2),(6,7,2);
INSERT INTO refunds VALUES (1,1,50000),(2,2,6000),(3,4,4000),(4,6,100000),
(5,NULL,500);   -- goodwill refund with no return
GO

CREATE VIEW v_store_refunds AS
SELECT s.store_id, s.store_name, s.region, ISNULL(SUM(f.amount), 0) AS refund_total
FROM stores s
LEFT JOIN sales sa  ON sa.store_id = s.store_id
LEFT JOIN returns r ON r.sale_id = sa.sale_id
LEFT JOIN refunds f ON f.return_id = r.return_id
GROUP BY s.store_id, s.store_name, s.region;
GO

-- TASK 1: ten questions
-- Q1. Products with return rate above 10%
SELECT p.product_name,
       CAST(100.0 * SUM(ISNULL(r.qty,0)) / SUM(sa.qty) AS DECIMAL(5,2)) AS return_rate
FROM products p
JOIN sales sa ON sa.product_id = p.product_id
LEFT JOIN returns r ON r.sale_id = sa.sale_id
GROUP BY p.product_name
HAVING 100.0 * SUM(ISNULL(r.qty,0)) / SUM(sa.qty) > 10;

-- Q2. Customers with returns but no refund
SELECT DISTINCT c.customer_name
FROM customers c
JOIN sales sa  ON sa.customer_id = c.customer_id
JOIN returns r ON r.sale_id = sa.sale_id
LEFT JOIN refunds f ON f.return_id = r.return_id
WHERE f.refund_id IS NULL;

-- Q3. Store with the highest refund value
SELECT TOP (1) WITH TIES store_name, refund_total
FROM v_store_refunds ORDER BY refund_total DESC;

-- Q4. Employees and managers
SELECT e.emp_name, m.emp_name AS manager
FROM employees e LEFT JOIN employees m ON m.emp_id = e.manager_id;

-- Q5. Return details
SELECT r.return_id, c.customer_name, p.product_name, s.store_name, r.qty
FROM returns r
JOIN sales sa    ON sa.sale_id = r.sale_id
JOIN customers c ON c.customer_id = sa.customer_id
JOIN products p  ON p.product_id = sa.product_id
JOIN stores s    ON s.store_id = sa.store_id;

-- Q6. Products never returned
SELECT p.product_name FROM products p
WHERE NOT EXISTS (SELECT 1 FROM sales sa JOIN returns r ON r.sale_id = sa.sale_id
                  WHERE sa.product_id = p.product_id);

-- Q7. Returns without a refund
SELECT r.return_id
FROM returns r LEFT JOIN refunds f ON f.return_id = r.return_id
WHERE f.refund_id IS NULL;

-- Q8. Stores with no returns
SELECT s.store_name
FROM stores s
LEFT JOIN sales sa  ON sa.store_id = s.store_id
LEFT JOIN returns r ON r.sale_id = sa.sale_id
GROUP BY s.store_name
HAVING COUNT(r.return_id) = 0;

-- Q9. Refund value per product
SELECT p.product_name, SUM(f.amount) AS refunded
FROM products p
JOIN sales sa  ON sa.product_id = p.product_id
JOIN returns r ON r.sale_id = sa.sale_id
JOIN refunds f ON f.return_id = r.return_id
GROUP BY p.product_name;

-- Q10. All returns and all refunds
SELECT r.return_id, f.refund_id, f.amount
FROM returns r FULL JOIN refunds f ON f.return_id = r.return_id;

-- TASK 2: IN, NOT IN and the NULL pitfall
-- IN: returns that were refunded
SELECT return_id FROM returns
WHERE return_id IN (SELECT return_id FROM refunds);

-- Pitfall: returns NO rows because the list contains NULL
SELECT return_id FROM returns
WHERE return_id NOT IN (SELECT return_id FROM refunds);

-- Fix: NOT EXISTS
SELECT r.return_id FROM returns r
WHERE NOT EXISTS (SELECT 1 FROM refunds f WHERE f.return_id = r.return_id);

-- TASK 3: ANY and ALL within a region
-- Refunds above at least one other store
SELECT a.store_name, a.region, a.refund_total FROM v_store_refunds a
WHERE a.refund_total > ANY (SELECT b.refund_total FROM v_store_refunds b
                            WHERE b.region = a.region AND b.store_id <> a.store_id);

-- Refunds above every other store
SELECT a.store_name, a.region, a.refund_total FROM v_store_refunds a
WHERE a.refund_total > ALL (SELECT b.refund_total FROM v_store_refunds b
                            WHERE b.region = a.region AND b.store_id <> a.store_id);

-- TASK 4: two nested subqueries
-- N1. Customers with an above-average return quantity
SELECT customer_name FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM sales
    WHERE sale_id IN (
        SELECT sale_id FROM returns
        WHERE qty > (SELECT AVG(qty * 1.0) FROM returns)));

-- N2. Stores refunding more than the average refunding store
SELECT store_name, refund_total FROM v_store_refunds
WHERE refund_total > (
    SELECT AVG(refund_total) FROM v_store_refunds
WHERE store_id IN (SELECT store_id FROM v_store_refunds WHERE refund_total > 0));
