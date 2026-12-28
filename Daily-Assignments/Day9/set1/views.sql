IF DB_ID('RetailDB') IS NULL CREATE DATABASE RetailDB;
GO
USE RetailDB;
GO
DROP VIEW IF EXISTS vw_order_summary, vw_low_stock, vw_pending_orders;
DROP TABLE IF EXISTS followups, order_lines, orders, products, customers, suppliers;

CREATE TABLE suppliers (supplier_id INT PRIMARY KEY, supplier_name VARCHAR(30));
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30));
CREATE TABLE products (product_id INT PRIMARY KEY, product_name VARCHAR(30),
    supplier_id INT REFERENCES suppliers,
    price DECIMAL(10,2), cost_price DECIMAL(10,2),
    stock_qty INT CHECK (stock_qty >= 0), reorder_level INT);
CREATE TABLE orders (order_id INT IDENTITY(1001,1) PRIMARY KEY,
    customer_id INT REFERENCES customers,
    order_date DATE, status VARCHAR(20));
CREATE TABLE order_lines (order_id INT REFERENCES orders,
    product_id INT REFERENCES products,
    qty INT CHECK (qty > 0), unit_price DECIMAL(10,2),
    PRIMARY KEY (order_id, product_id));
CREATE TABLE followups (followup_id INT IDENTITY PRIMARY KEY,
    order_id INT REFERENCES orders, followup_date DATE, note VARCHAR(100));

INSERT INTO suppliers VALUES (1,'TechSource'),(2,'HomeNeeds');
INSERT INTO customers VALUES (1,'Arun'),(2,'Priya'),(3,'Rahul');
INSERT INTO products VALUES
(1,'Laptop',1,55000,47000,10,3),(2,'Headphones',1,2000,1200,4,5),
(3,'Backpack',2,1500,900,25,5),(4,'Bottle',2,500,250,2,10);

DECLARE @today DATE = CAST(GETDATE() AS DATE);
INSERT INTO orders (customer_id, order_date, status) VALUES
(1, DATEADD(DAY,-6,@today), 'Pending'),
(2, DATEADD(DAY,-5,@today), 'Pending'),
(1, DATEADD(DAY,-1,@today), 'Pending'),
(3, DATEADD(DAY,-8,@today), 'Shipped');
INSERT INTO order_lines VALUES
(1001,1,1,55000),(1001,2,2,2000),(1002,3,1,1500),(1003,4,3,500),(1004,2,1,2000);
GO
-- View 1: order summary without cost price and supplier columns
CREATE OR ALTER VIEW vw_order_summary AS
SELECT o.order_id, o.order_date, o.status, c.customer_name,
       p.product_name, l.qty, l.unit_price, l.qty * l.unit_price AS line_total
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_lines l ON l.order_id = o.order_id
JOIN products p    ON p.product_id = l.product_id;
GO
-- View 2: products at or below the reorder level
CREATE OR ALTER VIEW vw_low_stock AS
SELECT product_id, product_name, stock_qty, reorder_level
FROM products WHERE stock_qty <= reorder_level;
GO
-- Updatable view with WITH CHECK OPTION
CREATE OR ALTER VIEW vw_pending_orders AS
SELECT order_id, customer_id, order_date, status
FROM orders WHERE status = 'Pending'
WITH CHECK OPTION;
GO
SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;

-- Allowed: the row still satisfies the view filter
UPDATE vw_pending_orders SET customer_id = 3 WHERE order_id = 1003;

-- Rejected: the row would disappear from the view
BEGIN TRY
    UPDATE vw_pending_orders SET status = 'Shipped' WHERE order_id = 1003;
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;
