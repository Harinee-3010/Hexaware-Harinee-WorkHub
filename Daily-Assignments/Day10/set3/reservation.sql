IF DB_ID('InventoryDB') IS NULL CREATE DATABASE InventoryDB;
GO
USE InventoryDB;
GO
DROP PROCEDURE IF EXISTS usp_reserve, usp_release;
DROP TYPE IF EXISTS OrderLineType;
DROP TABLE IF EXISTS order_lines, orders, sales, products;
CREATE TABLE products (
    product_id INT PRIMARY KEY, product_name VARCHAR(30),
    category VARCHAR(20), stock INT NOT NULL CHECK (stock >= 0));
CREATE TABLE orders (
    order_id INT IDENTITY PRIMARY KEY, customer VARCHAR(30),
    status VARCHAR(10) NOT NULL);
CREATE TABLE order_lines (
    order_id INT REFERENCES orders, product_id INT REFERENCES products,
    qty INT NOT NULL, PRIMARY KEY (order_id, product_id));
CREATE TABLE sales (
    product_id INT REFERENCES products, sale_month DATE, qty INT,
    PRIMARY KEY (product_id, sale_month));
INSERT INTO products VALUES
(1,'Laptop','Electronics',10),(2,'Mouse','Electronics',50),
(3,'Keyboard','Electronics',30),(4,'Monitor','Electronics',5),
(5,'Chair','Furniture',20),(6,'Desk','Furniture',8);
INSERT INTO sales VALUES
(1,'2026-10-01',4),(1,'2026-11-01',6),(1,'2026-12-01',5),
(2,'2026-10-01',20),(2,'2026-11-01',25),(2,'2026-12-01',30),
(3,'2026-10-01',10),(3,'2026-11-01',8),(3,'2026-12-01',12),
(4,'2026-10-01',3),(4,'2026-11-01',2),(4,'2026-12-01',4),
(5,'2026-10-01',6),(5,'2026-11-01',9),(5,'2026-12-01',7),
(6,'2026-10-01',2),(6,'2026-11-01',3),(6,'2026-12-01',1);
GO
CREATE TYPE OrderLineType AS TABLE (product_id INT PRIMARY KEY, qty INT CHECK (qty > 0));
GO
CREATE PROCEDURE usp_reserve @customer VARCHAR(30), @lines OrderLineType READONLY
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        UPDATE p SET p.stock = p.stock - l.qty
        FROM products p JOIN @lines l ON l.product_id = p.product_id
        WHERE p.stock >= l.qty;
        IF @@ROWCOUNT <> (SELECT COUNT(*) FROM @lines)
            THROW 50001, 'Insufficient stock.', 1;
        INSERT INTO orders (customer, status) VALUES (@customer, 'Reserved');
        DECLARE @id INT = SCOPE_IDENTITY();
        INSERT INTO order_lines SELECT @id, product_id, qty FROM @lines;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO
-- Release stock when payment fails
CREATE PROCEDURE usp_release @order_id INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    UPDATE orders SET status = 'Cancelled'
    WHERE order_id = @order_id AND status = 'Reserved';
    IF @@ROWCOUNT = 1
        UPDATE p SET p.stock = p.stock + l.qty
        FROM products p JOIN order_lines l ON l.product_id = p.product_id
        WHERE l.order_id = @order_id;
    COMMIT;
END;
GO
-- Successful order
DECLARE @a OrderLineType;
INSERT INTO @a VALUES (1,2), (2,5);
EXEC usp_reserve 'Arun', @a;
GO
-- Rollback proof: only one of the two lines has enough stock
SELECT product_id, stock AS before_stock FROM products WHERE product_id IN (2,4);
DECLARE @b OrderLineType;
INSERT INTO @b VALUES (2,1), (4,99);
BEGIN TRY  EXEC usp_reserve 'Priya', @b;  END TRY
BEGIN CATCH  SELECT ERROR_MESSAGE() AS error;  END CATCH;
SELECT product_id, stock AS after_stock FROM products WHERE product_id IN (2,4);
GO
-- Payment failure: reserve, then release
DECLARE @c OrderLineType;
INSERT INTO @c VALUES (5,3);
EXEC usp_reserve 'Rahul', @c;
EXEC usp_release 2;
SELECT * FROM orders;
SELECT * FROM products;
GO
-- Task 2: correlated subquery
SELECT p.product_name, p.category, p.stock
FROM products p
WHERE p.stock < (SELECT AVG(x.stock * 1.0) FROM products x
                 WHERE x.category = p.category);
