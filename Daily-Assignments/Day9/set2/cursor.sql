USE InsuranceDB;
GO

CREATE OR ALTER PROCEDURE usp_LapsePolicies_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @id INT, @premium DECIMAL(10,2);
    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT policy_id, premium FROM policies
        WHERE status = 'Active' AND premium_paid = 0
          AND premium_due_date < CAST(GETDATE() AS DATE);
    OPEN cur;
    FETCH NEXT FROM cur INTO @id, @premium;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRANSACTION;
        UPDATE policies SET status = 'Lapsed' WHERE policy_id = @id;
        INSERT INTO policy_audit
            (policy_id, action, old_premium, new_premium, old_status, new_status)
        VALUES (@id, 'Lapse', @premium, @premium, 'Active', 'Lapsed');
        COMMIT TRANSACTION;
        FETCH NEXT FROM cur INTO @id, @premium;
    END
    CLOSE cur;
    DEALLOCATE cur;
END;
GO

CREATE OR ALTER PROCEDURE usp_LapsePolicies_SetBased
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE policies
    SET status = 'Lapsed'
    OUTPUT inserted.policy_id, 'Lapse', deleted.premium, inserted.premium,
           deleted.status, inserted.status
    INTO policy_audit
        (policy_id, action, old_premium, new_premium, old_status, new_status)
    WHERE status = 'Active' AND premium_paid = 0
      AND premium_due_date < CAST(GETDATE() AS DATE);
END;
GO
EXEC usp_LapsePolicies_Cursor;
SELECT * FROM policy_audit WHERE action = 'Lapse';


UPDATE policies SET status = 'Active' WHERE status = 'Lapsed';
DELETE FROM policy_audit WHERE action = 'Lapse';

EXEC usp_LapsePolicies_SetBased;
SELECT * FROM policy_audit WHERE action = 'Lapse';
