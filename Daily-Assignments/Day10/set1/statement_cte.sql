USE Day8BankDB;
GO
DECLARE @month DATE = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);

WITH running AS (
    SELECT account_id, txn_id, txn_date, txn_type, amount,
           SUM(amount) OVER (PARTITION BY account_id ORDER BY txn_id
                             ROWS UNBOUNDED PRECEDING) AS balance
    FROM txns),
statement AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY txn_id) AS row_no,
           LAG(balance) OVER (PARTITION BY account_id ORDER BY txn_id) AS previous_balance
    FROM running)
SELECT account_id, row_no, txn_type, amount, previous_balance, balance
FROM statement
WHERE txn_date >= @month AND txn_date < DATEADD(MONTH, 1, @month)
ORDER BY account_id, row_no;
