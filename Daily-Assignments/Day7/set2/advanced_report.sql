IF DB_ID('BankDB') IS NULL CREATE DATABASE BankDB;
GO
USE BankDB;
GO
DROP TABLE IF EXISTS guarantors, repayments, loans, customers, branches;

CREATE TABLE branches  (branch_id INT PRIMARY KEY, branch_name VARCHAR(30));
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30));
CREATE TABLE loans     (loan_id INT PRIMARY KEY, customer_id INT REFERENCES customers,
                        branch_id INT REFERENCES branches,
                        amount DECIMAL(12,2), start_date DATE);
CREATE TABLE repayments(repayment_id INT IDENTITY PRIMARY KEY,
                        loan_id INT REFERENCES loans, paid_date DATE, amount DECIMAL(10,2));
CREATE TABLE guarantors(loan_id INT REFERENCES loans,
                        guarantor_id INT REFERENCES customers,
                        PRIMARY KEY (loan_id, guarantor_id));

INSERT INTO branches VALUES (1,'Anna Nagar'),(2,'Adyar'),(3,'T Nagar'),(4,'Velachery');
INSERT INTO customers VALUES (1,'Arun'),(2,'Priya'),(3,'Rahul'),(4,'Sneha'),(5,'Vikram');
INSERT INTO loans VALUES
(101,1,1,500000,'2026-06-01'),(102,1,2,200000,'2026-07-01'),
(103,2,1,300000,'2026-05-01'),(104,3,2,800000,'2026-09-01'),
(105,4,3,100000,'2026-06-01'),(106,3,1,900000,'2026-10-01');
INSERT INTO repayments (loan_id, paid_date, amount) VALUES
(101,'2026-07-05',10000),(101,'2026-08-05',10000),(101,'2026-09-05',10000),
(101,'2026-10-05',10000),(101,'2026-11-05',10000),(101,'2026-12-05',10000),
(103,'2026-06-05',8000),(103,'2026-07-05',8000),
(104,'2026-10-05',20000),(104,'2026-11-05',20000),(104,'2026-12-05',20000),
(105,'2026-07-05',5000),(105,'2026-08-05',5000),(105,'2026-09-05',5000),(105,'2026-10-05',5000),
(106,'2026-11-05',25000),(106,'2026-12-05',25000);
INSERT INTO guarantors VALUES (101,2),(102,5),(103,5),(104,1),(105,3);
GO

DECLARE @asof DATE = '2026-12-22';   -- use GETDATE() for live data

-- TASK 1: ten questions
-- Q1. Loans overdue by more than 3 instalments (one instalment per month)
SELECT l.loan_id, DATEDIFF(MONTH, l.start_date, @asof) - COUNT(r.repayment_id) AS overdue
FROM loans l LEFT JOIN repayments r ON r.loan_id = l.loan_id
GROUP BY l.loan_id, l.start_date
HAVING DATEDIFF(MONTH, l.start_date, @asof) - COUNT(r.repayment_id) > 3;

-- Q2. Customers with loans in more than one branch
SELECT c.customer_name
FROM customers c JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3. Guarantors who are also borrowers (self join on loans)
SELECT DISTINCT c.customer_name AS guarantor, l1.loan_id AS guaranteed_loan,
       l2.loan_id AS own_loan
FROM loans l1
JOIN guarantors g ON g.loan_id = l1.loan_id
JOIN loans l2     ON l2.customer_id = g.guarantor_id
JOIN customers c  ON c.customer_id = g.guarantor_id;

-- Q4. Branches with no loans
SELECT b.branch_name
FROM branches b LEFT JOIN loans l ON l.branch_id = b.branch_id
WHERE l.loan_id IS NULL;

-- Q5. Loan details
SELECT l.loan_id, c.customer_name, b.branch_name, l.amount
FROM loans l
JOIN customers c ON c.customer_id = l.customer_id
JOIN branches b  ON b.branch_id = l.branch_id;

-- Q6. Customers with no loans
SELECT c.customer_name
FROM customers c LEFT JOIN loans l ON l.customer_id = c.customer_id
WHERE l.loan_id IS NULL;

-- Q7. Loans with no repayment
SELECT l.loan_id
FROM loans l LEFT JOIN repayments r ON r.loan_id = l.loan_id
WHERE r.repayment_id IS NULL;

-- Q8. Amount repaid and balance per loan (interest ignored)
SELECT l.loan_id, ISNULL(SUM(r.amount), 0) AS repaid,
       l.amount - ISNULL(SUM(r.amount), 0) AS balance
FROM loans l LEFT JOIN repayments r ON r.loan_id = l.loan_id
GROUP BY l.loan_id, l.amount;

-- Q9. Loans without a guarantor
SELECT l.loan_id
FROM loans l LEFT JOIN guarantors g ON g.loan_id = l.loan_id
WHERE g.loan_id IS NULL;

-- Q10. All branches and all loans
SELECT b.branch_name, l.loan_id
FROM branches b FULL JOIN loans l ON l.branch_id = b.branch_id;

-- TASK 2: exposure above branch average
-- Correlated: inner query runs for each outer row
WITH exposure AS (
    SELECT customer_id, branch_id, SUM(amount) AS total
    FROM loans GROUP BY customer_id, branch_id)
SELECT e.customer_id, e.branch_id, e.total
FROM exposure e
WHERE e.total > (SELECT AVG(x.total) FROM exposure x WHERE x.branch_id = e.branch_id);

-- Uncorrelated: inner query can run on its own
WITH exposure AS (
    SELECT customer_id, branch_id, SUM(amount) AS total
    FROM loans GROUP BY customer_id, branch_id)
SELECT e.customer_id, e.branch_id, e.total
FROM exposure e
JOIN (SELECT branch_id, AVG(total) AS avg_total
      FROM exposure GROUP BY branch_id) a ON a.branch_id = e.branch_id
WHERE e.total > a.avg_total;

-- TASK 3: customers with a loan but no repayment in the last 60 days
SELECT c.customer_name
FROM customers c
WHERE EXISTS (SELECT 1 FROM loans l WHERE l.customer_id = c.customer_id)
  AND NOT EXISTS (SELECT 1 FROM loans l
                  JOIN repayments r ON r.loan_id = l.loan_id
                  WHERE l.customer_id = c.customer_id
                    AND r.paid_date >= DATEADD(DAY, -60, @asof));

-- TASK 4: branches whose highest loan beats the average of branch maximums
SELECT b.branch_name, MAX(l.amount) AS highest_loan
FROM branches b JOIN loans l ON l.branch_id = b.branch_id
GROUP BY b.branch_name
HAVING MAX(l.amount) > (SELECT AVG(m.max_amt)
                        FROM (SELECT MAX(amount) AS max_amt
                              FROM loans GROUP BY branch_id) m);
