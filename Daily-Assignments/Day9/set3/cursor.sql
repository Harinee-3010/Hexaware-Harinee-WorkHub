USE TelecomDB;
GO
SET NOCOUNT ON;
DELETE FROM notifications;

DECLARE @start DATETIME2 = SYSDATETIME(), @id INT;
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT subscriber_id FROM subscribers
    WHERE connection_type = 'Prepaid' AND balance < 50;
OPEN cur;
FETCH NEXT FROM cur INTO @id;
WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO notifications (subscriber_id, message)
    VALUES (@id, 'Low balance. Please recharge.');
    FETCH NEXT FROM cur INTO @id;
END
CLOSE cur;
DEALLOCATE cur;

SELECT 'Cursor' AS method, COUNT(*) AS rows_inserted,
       DATEDIFF(MICROSECOND, @start, SYSDATETIME()) / 1000.0 AS elapsed_ms
FROM notifications;

DELETE FROM notifications;      

SET @start = SYSDATETIME();
INSERT INTO notifications (subscriber_id, message)
SELECT subscriber_id, 'Low balance. Please recharge.'
FROM subscribers
WHERE connection_type = 'Prepaid' AND balance < 50;

SELECT 'Set-based' AS method, COUNT(*) AS rows_inserted,
       DATEDIFF(MICROSECOND, @start, SYSDATETIME()) / 1000.0 AS elapsed_ms
FROM notifications;
