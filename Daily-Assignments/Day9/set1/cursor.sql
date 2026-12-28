USE RetailDB;
GO
-- Cursor version: one follow-up row at a time
CREATE OR ALTER PROCEDURE usp_FollowUp_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @order_id INT;
    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT o.order_id FROM orders o
        WHERE o.status = 'Pending'
          AND o.order_date < DATEADD(DAY, -3, CAST(GETDATE() AS DATE))
          AND NOT EXISTS (SELECT 1 FROM followups f WHERE f.order_id = o.order_id);
    OPEN cur;
    FETCH NEXT FROM cur INTO @order_id;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO followups (order_id, followup_date, note)
        VALUES (@order_id, CAST(GETDATE() AS DATE), 'Pending more than 3 days');
        FETCH NEXT FROM cur INTO @order_id;
    END
    CLOSE cur;
    DEALLOCATE cur;
END;
GO
-- Set-based rewrite
CREATE OR ALTER PROCEDURE usp_FollowUp_SetBased
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO followups (order_id, followup_date, note)
    SELECT o.order_id, CAST(GETDATE() AS DATE), 'Pending more than 3 days'
    FROM orders o
    WHERE o.status = 'Pending'
      AND o.order_date < DATEADD(DAY, -3, CAST(GETDATE() AS DATE))
      AND NOT EXISTS (SELECT 1 FROM followups f WHERE f.order_id = o.order_id);
END;
GO
EXEC usp_FollowUp_Cursor;
SELECT * FROM followups;

DELETE FROM followups;          -- reset before testing the rewrite
EXEC usp_FollowUp_SetBased;
SELECT * FROM followups;
