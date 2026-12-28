USE TelecomDB;
GO
CREATE OR ALTER PROCEDURE usp_Recharge
    @subscriber_id INT,
    @plan_id       INT,
    @amount        DECIMAL(10,2),
    @new_balance   DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @price DECIMAL(10,2), @days INT;
        SELECT @price = amount, @days = validity_days
        FROM plans WHERE plan_id = @plan_id;

        IF @price IS NULL
            THROW 50001, 'Invalid plan.', 1;
        IF @amount IS NULL OR @amount <> @price
            THROW 50002, 'Amount does not match the plan.', 1;

        BEGIN TRANSACTION;

        UPDATE subscribers
        SET balance = balance + @amount,
            validity_end = DATEADD(DAY, @days,
                CASE WHEN validity_end > CAST(GETDATE() AS DATE)
                     THEN validity_end ELSE CAST(GETDATE() AS DATE) END),
            @new_balance = balance + @amount
        WHERE subscriber_id = @subscriber_id AND connection_type = 'Prepaid';

        IF @@ROWCOUNT = 0
            THROW 50003, 'Prepaid subscriber not found.', 1;

        INSERT INTO recharge_history (subscriber_id, plan_id, amount)
        VALUES (@subscriber_id, @plan_id, @amount);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @new_balance = NULL;
        THROW;
    END CATCH
END;
GO
CREATE OR ALTER FUNCTION fn_ValidityDaysLeft (@subscriber_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @end DATE = (SELECT validity_end FROM subscribers
                         WHERE subscriber_id = @subscriber_id);
    DECLARE @days INT = DATEDIFF(DAY, CAST(GETDATE() AS DATE), @end);
    RETURN CASE WHEN @days < 0 THEN 0 ELSE @days END;
END;
GO
CREATE OR ALTER FUNCTION fn_LastFiveRecharges (@subscriber_id INT)
RETURNS TABLE
AS
RETURN
    SELECT TOP (5) recharge_id, plan_id, amount, recharged_at
    FROM recharge_history
    WHERE subscriber_id = @subscriber_id
    ORDER BY recharged_at DESC, recharge_id DESC;
GO
DECLARE @bal DECIMAL(10,2);
EXEC usp_Recharge @subscriber_id = 1, @plan_id = 2, @amount = 299,
                  @new_balance = @bal OUTPUT;
SELECT @bal AS new_balance, dbo.fn_ValidityDaysLeft(1) AS days_left;
SELECT * FROM fn_LastFiveRecharges(1);

BEGIN TRY
    EXEC usp_Recharge @subscriber_id = 2, @plan_id = 1, @amount = 50,
                      @new_balance = @bal OUTPUT;
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();      -- wrong amount
END CATCH;
