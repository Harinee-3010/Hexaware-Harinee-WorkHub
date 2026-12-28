USE bank_db;
SET SQL_SAFE_UPDATES = 0;

-- ================= SEED DATA =================
INSERT INTO branch (branch_name, city) VALUES
('T Nagar','Chennai'),('Anna Nagar','Chennai'),('Indiranagar','Bengaluru');

INSERT INTO relationship_manager (rm_name, branch_id) VALUES
('Suresh Kumar',1),('Priya Nair',1),('Rahul Mehta',2),('Anitha Rao',3);

INSERT INTO customer (customer_name, address, phone) VALUES
('Arun Prakash','12 Gandhi St, Chennai','9840000001'),
('Divya Menon','45 Lake View, Chennai','9840000002'),
('Karthik Raja','7 MG Road, Bengaluru','9840000003'),
('Meena Iyer','88 Anna Salai, Chennai','9840000004'),
('Ravi Shankar','23 Park Ave, Chennai','9840000005'),
('Sneha Reddy','56 Church St, Bengaluru','9840000006'),
('Vikram Singh','90 Nehru Nagar, Chennai','9840000007'),
('Lakshmi Devi','34 Temple Rd, Chennai','9840000008'),
('Manoj Kumar','67 Beach Rd, Chennai','9840000009'),
('Nisha Verma','21 Hill St, Bengaluru','9840000010');

INSERT INTO account (account_number, customer_id, rm_id, account_type, balance, opened_date, status) VALUES
('ACC1001',1,1,'Savings', 50000, DATE_SUB(CURDATE(), INTERVAL 20 DAY),  'Active'),
('ACC1002',2,1,'Current',120000, DATE_SUB(CURDATE(), INTERVAL 45 DAY),  'Active'),
('ACC1003',3,2,'Savings',  8000, DATE_SUB(CURDATE(), INTERVAL 60 DAY),  'Active'),
('ACC1004',4,2,'Savings',250000, DATE_SUB(CURDATE(), INTERVAL 75 DAY),  'Active'),
('ACC1005',5,3,'Current', 30000, DATE_SUB(CURDATE(), INTERVAL 100 DAY), 'Active'),
('ACC1006',6,3,'Savings', 95000, DATE_SUB(CURDATE(), INTERVAL 200 DAY), 'Active'),
('ACC1007',7,4,'Savings', 15000, DATE_SUB(CURDATE(), INTERVAL 10 DAY),  'Active'),
('ACC1008',8,4,'Current',500000, DATE_SUB(CURDATE(), INTERVAL 400 DAY), 'Active'),
('ACC1009',9,1,'Savings', 70000, DATE_SUB(CURDATE(), INTERVAL 30 DAY),  'Active'),
('ACC1010',10,2,'Savings',    0, DATE_SUB(CURDATE(), INTERVAL 5 DAY),   'Active'),
('ACC1011',1,1,'Current', 20000, DATE_SUB(CURDATE(), INTERVAL 300 DAY), 'Active'),
('ACC1012',3,2,'Savings',  1000, DATE_SUB(CURDATE(), INTERVAL 500 DAY), 'Closed');

INSERT INTO txn (account_id, txn_type, amount, description) VALUES
(1,'Deposit',10000,'Salary credit'),(1,'Withdrawal',2000,'ATM withdrawal'),
(2,'Deposit',50000,'Cheque deposit'),(3,'Withdrawal',500,'UPI payment'),
(4,'Deposit',100000,'Fixed deposit maturity'),(5,'Transfer',5000,'Transfer to ACC1002'),
(6,'Deposit',15000,'Cash deposit'),(7,'Withdrawal',1000,'ATM withdrawal'),
(8,'Deposit',200000,'Business receipt'),(9,'Deposit',20000,'Salary credit'),
(11,'Withdrawal',3000,'Bill payment'),(12,'Withdrawal',1000,'Account closure payout');

-- Row counts (expected: 3, 4, 10, 12, 12)
SELECT 'branch' AS tbl, COUNT(*) AS n FROM branch UNION ALL
SELECT 'relationship_manager', COUNT(*) FROM relationship_manager UNION ALL
SELECT 'customer', COUNT(*) FROM customer UNION ALL
SELECT 'account', COUNT(*) FROM account UNION ALL
SELECT 'txn', COUNT(*) FROM txn;

-- ================= TASK 4: INSERT / UPDATE / DELETE / WHERE =================
INSERT INTO customer (customer_name, address, phone) VALUES ('Pooja Sharma','15 Rose Garden, Chennai','9840000011');
INSERT INTO account (account_number, customer_id, rm_id, account_type, balance, opened_date)
VALUES ('ACC1013', 11, 3, 'Savings', 10000, CURDATE());

SELECT account_number, balance FROM account WHERE account_number = 'ACC1007';   -- BEFORE: 15000
UPDATE account SET balance = balance + 2000 WHERE account_number = 'ACC1007';
SELECT account_number, balance FROM account WHERE account_number = 'ACC1007';   -- AFTER: 17000

UPDATE customer SET address = '99 New Colony, Chennai' WHERE customer_id = 2;

SELECT account_number, status FROM account WHERE status = 'Closed';             -- ACC1012
SELECT COUNT(*) AS txn_count FROM txn;                                          -- 12
DELETE FROM account WHERE status = 'Closed';
SELECT COUNT(*) AS txn_count FROM txn;                                          -- 11 (cascade)

-- Last quarter AND balance above 50,000  (expected: ACC1002, ACC1004, ACC1009)
SELECT account_number, account_type, balance, opened_date
FROM account
WHERE opened_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 3 MONTH) AND CURDATE()
  AND balance > 50000;

-- IN
SELECT account_number, account_type, rm_id FROM account
WHERE account_type IN ('Savings') AND rm_id IN (1, 2);

-- OR  (expected: ACC1004, ACC1008, ACC1010)
SELECT account_number, balance FROM account WHERE balance > 200000 OR balance = 0;

-- BETWEEN
SELECT account_number, balance FROM account WHERE balance BETWEEN 10000 AND 100000;

-- ================= TASK 3: DELETE vs TRUNCATE vs DROP =================
DROP TABLE IF EXISTS test_demo;
CREATE TABLE test_demo (id INT AUTO_INCREMENT PRIMARY KEY, note VARCHAR(30));
INSERT INTO test_demo (note) VALUES ('a'),('b'),('c'),('d'),('e');              -- ids 1 to 5

-- A. DELETE can be rolled back
START TRANSACTION;
DELETE FROM test_demo;
SELECT COUNT(*) AS rows_after_delete FROM test_demo;                            -- 0
ROLLBACK;
SELECT COUNT(*) AS rows_after_rollback FROM test_demo;                          -- 5

-- B. DELETE does not reset identity
DELETE FROM test_demo;
INSERT INTO test_demo (note) VALUES ('after delete');
SELECT * FROM test_demo;                                                        -- id = 6

-- C. TRUNCATE resets identity; rollback has no effect in MySQL
INSERT INTO test_demo (note) VALUES ('x'),('y');                                -- ids 7, 8
START TRANSACTION;
TRUNCATE TABLE test_demo;
ROLLBACK;
SELECT COUNT(*) AS rows_after_truncate_rollback FROM test_demo;                 -- 0
INSERT INTO test_demo (note) VALUES ('after truncate');
SELECT * FROM test_demo;                                                        -- id = 1

-- D. DROP removes the table itself (rollback has no effect in MySQL)
START TRANSACTION;
DROP TABLE test_demo;
ROLLBACK;

