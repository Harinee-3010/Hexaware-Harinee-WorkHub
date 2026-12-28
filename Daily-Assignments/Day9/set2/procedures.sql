USE InsuranceDB;
GO

CREATE OR ALTER FUNCTION fn_PremiumWithNoClaimDiscount
    (@premium DECIMAL(10,2), @years INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @discount DECIMAL(4,2) =
        CASE WHEN @years >= 5 THEN 0.50
             WHEN @years = 4 THEN 0.45
             WHEN @years = 3 THEN 0.35
             WHEN @years = 2 THEN 0.25
             WHEN @years = 1 THEN 0.20
             ELSE 0 END;
    RETURN @premium * (1 - @discount);
END;
GO

CREATE OR ALTER FUNCTION fn_AgentRenewalQuotes (@agent_id INT)
RETURNS TABLE
AS
RETURN
    SELECT p.policy_id, p.customer_id, p.end_date, p.premium AS current_premium,
           dbo.fn_PremiumWithNoClaimDiscount(p.base_premium * 1.05,
               CASE WHEN EXISTS (SELECT 1 FROM claims c
                                 WHERE c.policy_id = p.policy_id
                                   AND c.status = 'Approved'
                                   AND c.claim_date > DATEADD(YEAR, -1, p.end_date))
                    THEN 0 ELSE p.no_claim_years + 1 END) AS renewal_quote
    FROM policies p
    WHERE p.agent_id = @agent_id
      AND p.status = 'Active'
      AND p.end_date BETWEEN CAST(GETDATE() AS DATE)
                         AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
      AND NOT EXISTS (SELECT 1 FROM claims c
                      WHERE c.policy_id = p.policy_id AND c.status = 'Pending');
GO
CREATE OR ALTER PROCEDURE usp_RenewPolicy
    @policy_id   INT,
    @new_premium DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @status VARCHAR(10), @old DECIMAL(10,2), @base DECIMAL(10,2),
                @years INT, @end DATE;
        SELECT @status = status, @old = premium, @base = base_premium,
               @years = no_claim_years, @end = end_date
        FROM policies WITH (UPDLOCK, HOLDLOCK)
        WHERE policy_id = @policy_id;

        IF @status IS NULL OR @status <> 'Active'
            THROW 50001, 'Policy not found or not active.', 1;
        IF EXISTS (SELECT 1 FROM claims
                   WHERE policy_id = @policy_id AND status = 'Pending')
            THROW 50002, 'Policy has a pending claim.', 1;
        IF @end > DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
            THROW 50003, 'Policy is not yet due for renewal.', 1;

        SET @years = CASE WHEN EXISTS (SELECT 1 FROM claims
                                       WHERE policy_id = @policy_id
                                         AND status = 'Approved'
                                         AND claim_date > DATEADD(YEAR, -1, @end))
                          THEN 0 ELSE @years + 1 END;
        SET @base = @base * 1.05;
        SET @new_premium = dbo.fn_PremiumWithNoClaimDiscount(@base, @years);

        UPDATE policies
        SET base_premium = @base, premium = @new_premium,
            no_claim_years = @years,
            premium_due_date = DATEADD(DAY, 15, @end), premium_paid = 0,
            end_date = DATEADD(YEAR, 1, @end)
        WHERE policy_id = @policy_id;

        INSERT INTO policy_audit
            (policy_id, action, old_premium, new_premium, old_status, new_status)
        VALUES (@policy_id, 'Renew', @old, @new_premium, @status, @status);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @new_premium = NULL;
        THROW;
    END CATCH
END;
GO
SELECT * FROM fn_AgentRenewalQuotes(1);

DECLARE @p DECIMAL(10,2);
EXEC usp_RenewPolicy @policy_id = 101, @new_premium = @p OUTPUT;
SELECT @p AS new_premium;

BEGIN TRY
    EXEC usp_RenewPolicy @policy_id = 102, @new_premium = @p OUTPUT;
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();     
END CATCH;
SELECT * FROM policy_audit;
