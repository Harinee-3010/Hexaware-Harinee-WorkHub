USE RetailDB;
GO
DROP PROCEDURE IF EXISTS usp_PlaceOrder;
DROP TYPE IF EXISTS OrderLineType;
GO
CREATE TYPE OrderLineType AS TABLE (
    product_id INT PRIMARY KEY, qty INT NOT NULL CHECK (qty > 0));
GO
CREATE OR ALTER PROCEDURE usp_PlaceOrder
    @customer_id INT,
    @lines       OrderLineType READONLY,
    @order_id    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM customers WHERE customer_id = @customer_id)
            THROW 50001, 'Invalid customer.', 1;
        IF NOT EXISTS (SELECT 1 FROM @lines)
            THROW 50002, 'Order has no lines.', 1;
        IF EXISTS (SELECT 1 FROM @lines l
                   LEFT JOIN products p WITH (UPDLOCK, HOLDLOCK)
                          ON p.product_id = l.product_id
                   WHERE p.product_id IS NULL OR p.stock_qty < l.qty)
            THROW 50003, 'Unknown product or insufficient stock.', 1;

        INSERT INTO orders (customer_id, order_date, status)
        VALUES (@customer_id, CAST(GETDATE() AS DATE), 'Pending');
        SET @order_id = SCOPE_IDENTITY();

        INSERT INTO order_lines (order_id, product_id, qty, unit_price)
        SELECT @order_id, l.product_id, l.qty, p.price
        FROM @lines l JOIN products p ON p.product_id = l.product_id;

        UPDATE p SET p.stock_qty = p.stock_qty - l.qty
        FROM products p JOIN @lines l ON l.product_id = p.product_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @order_id = NULL;
        THROW;
    END CATCH
END;
GO
-- Scalar function: order total including tax
CREATE OR ALTER FUNCTION fn_OrderTotalWithTax (@order_id INT, @tax_rate DECIMAL(5,2))
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN (SELECT CAST(SUM(qty * unit_price) * (1 + @tax_rate / 100) AS DECIMAL(12,2))
            FROM order_lines WHERE order_id = @order_id);
END;
GO
-- Inline table-valued function: a customer's orders
CREATE OR ALTER FUNCTION fn_CustomerOrders (@customer_id INT)
RETURNS TABLE
AS
RETURN
    SELECT order_id, order_date, status,
           dbo.fn_OrderTotalWithTax(order_id, 18) AS total_with_tax
    FROM orders WHERE customer_id = @customer_id;
GO
-- Test: successful order
DECLARE @lines OrderLineType, @new_id INT;
INSERT INTO @lines VALUES (1,1),(3,2);
EXEC usp_PlaceOrder @customer_id = 2, @lines = @lines, @order_id = @new_id OUTPUT;
SELECT @new_id AS order_number, dbo.fn_OrderTotalWithTax(@new_id, 18) AS total;
SELECT * FROM fn_CustomerOrders(2);
GO
-- Test: insufficient stock, the whole order is rolled back
DECLARE @lines OrderLineType, @new_id INT;
INSERT INTO @lines VALUES (4,50);
BEGIN TRY
    EXEC usp_PlaceOrder @customer_id = 1, @lines = @lines, @order_id = @new_id OUTPUT;
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;
