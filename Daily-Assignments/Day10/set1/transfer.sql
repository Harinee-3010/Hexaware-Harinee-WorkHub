IF DB_ID('Day8BankDB') IS NULL CREATE DATABASE Day8BankDB;
GO
ALTER DATABASE Day8BankDB SET ALLOW_SNAPSHOT_ISOLATION ON;
GO
USE Day8BankDB;
GO
DROP TABLE IF EXISTS txns, accounts;
CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    holder     VARCHAR(30) NOT NULL,
    balance    DECIMAL(12,2) NOT NULL CHECK (balance >= 0),
    status     VARCHAR(10) NOT NULL);
CREATE TABLE txns (
    txn_id     INT IDENTITY PRIMARY KEY,
    account_id INT NOT NULL REFERENCES accounts(account_id),
    txn_date   DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    txn_type   VARCHAR(20) NOT NULL,
    amount     DECIMAL(12,2) NOT NULL);
INSERT INTO accounts VALUES
(1,'Arun',10000,'Active'),(2,'Priya',5000,'Active'),(3,'Rahul',8000,'Frozen');
INSERT INTO txns (account_id, txn_type, amount) VALUES
(1,'Deposit',10000),(2,'Deposit',5000),(3,'Deposit',8000);
GO
CREATE OR ALTER PROCEDURE usp_transfer
    @from INT, @to INT, @amount DECIMAL(12,2), @fail BIT = 0
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @bal DECIMAL(12,2), @status VARCHAR(10);
        SELECT @bal = balance, @status = status
        FROM accounts WITH (UPDLOCK) WHERE account_id = @from;

        IF @status IS NULL OR @status <> 'Active'
            THROW 50001, 'Sender account is not active.', 1;
        IF NOT EXISTS (SELECT 1 FROM accounts
                       WHERE account_id = @to AND status = 'Active')
            THROW 50002, 'Receiver account is not active.', 1;
        IF @amount <= 0 OR @from = @to
            THROW 50003, 'Invalid transfer request.', 1;
        IF @bal < @amount
            THROW 50004, 'Insufficient balance.', 1;

        UPDATE accounts SET balance = balance - @amount WHERE account_id = @from;
        IF @fail = 1
            THROW 50005, 'Deliberate failure after debit.', 1;
        UPDATE accounts SET balance = balance + @amount WHERE account_id = @to;

        INSERT INTO txns (account_id, txn_type, amount)
        VALUES (@from, 'Transfer Out', -@amount), (@to, 'Transfer In', @amount);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO
-- Successful transfer
EXEC usp_transfer 1, 2, 1000;
SELECT * FROM accounts;
GO
-- Rollback evidence: fails after the debit
SELECT account_id, balance AS before_balance FROM accounts;
BEGIN TRY  EXEC usp_transfer 1, 2, 2000, @fail = 1;  END TRY
BEGIN CATCH  SELECT ERROR_MESSAGE() AS error;  END CATCH;
SELECT account_id, balance AS after_balance FROM accounts;
GO
-- Validation failures
BEGIN TRY  EXEC usp_transfer 1, 2, 50000;  END TRY
BEGIN CATCH  SELECT ERROR_MESSAGE() AS error;  END CATCH;
BEGIN TRY  EXEC usp_transfer 3, 1, 100;  END TRY
BEGIN CATCH  SELECT ERROR_MESSAGE() AS error;  END CATCH;
GO
-- SAVEPOINT: undo only the fee, keep the transfer
SET XACT_ABORT OFF;
BEGIN TRAN;
    UPDATE accounts SET balance = balance - 500 WHERE account_id = 1;
    UPDATE accounts SET balance = balance + 500 WHERE account_id = 2;
    INSERT INTO txns (account_id, txn_type, amount)
    VALUES (1,'Transfer Out',-500), (2,'Transfer In',500);
    SAVE TRAN BeforeFee;
    BEGIN TRY
        UPDATE accounts SET balance = balance - 50 WHERE account_id = 1;
        INSERT INTO txns (account_id, txn_type, amount) VALUES (1,'Fee',-50);
        THROW 50010, 'Fee posting failed.', 1;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() = 1 ROLLBACK TRAN BeforeFee;
        SELECT ERROR_MESSAGE() AS fee_error;
    END CATCH;
COMMIT;
SELECT * FROM accounts;
