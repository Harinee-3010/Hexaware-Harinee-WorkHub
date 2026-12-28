IF DB_ID('TelecomDB') IS NULL CREATE DATABASE TelecomDB;
GO
USE TelecomDB;
GO
DROP VIEW IF EXISTS vw_recharge_summary, vw_prepaid_subscribers;
DROP TABLE IF EXISTS notifications, recharge_history, subscribers, plans;

CREATE TABLE plans (plan_id INT PRIMARY KEY, plan_name VARCHAR(20),
    amount DECIMAL(10,2), validity_days INT);
CREATE TABLE subscribers (subscriber_id INT PRIMARY KEY,
    subscriber_name VARCHAR(30), connection_type VARCHAR(10),
    balance DECIMAL(10,2), validity_end DATE);
CREATE TABLE recharge_history (recharge_id INT IDENTITY PRIMARY KEY,
    subscriber_id INT REFERENCES subscribers,
    plan_id INT REFERENCES plans, amount DECIMAL(10,2),
    recharged_at DATETIME2 DEFAULT SYSDATETIME());
CREATE TABLE notifications (notification_id INT IDENTITY PRIMARY KEY,
    subscriber_id INT REFERENCES subscribers, message VARCHAR(100),
    created_at DATETIME2 DEFAULT SYSDATETIME());

INSERT INTO plans VALUES (1,'Basic',99,14),(2,'Standard',299,28),(3,'Premium',599,56);
DECLARE @today DATE = CAST(GETDATE() AS DATE);
INSERT INTO subscribers VALUES
(1,'Arun','Prepaid',30,DATEADD(DAY,5,@today)),
(2,'Priya','Prepaid',120,DATEADD(DAY,20,@today)),
(3,'Rahul','Postpaid',0,NULL),
(4,'Sneha','Prepaid',45,DATEADD(DAY,-2,@today));

INSERT INTO subscribers
SELECT value, CONCAT('User', value), 'Prepaid', value % 200, DATEADD(DAY,10,@today)
FROM GENERATE_SERIES(5, 10004);
GO

CREATE OR ALTER VIEW vw_prepaid_subscribers AS
SELECT subscriber_id, subscriber_name, connection_type, balance, validity_end
FROM subscribers WHERE connection_type = 'Prepaid'
WITH CHECK OPTION;
GO
CREATE OR ALTER VIEW vw_recharge_summary AS
SELECT s.subscriber_id, s.subscriber_name,
       COUNT(r.recharge_id) AS recharge_count,
       ISNULL(SUM(r.amount), 0) AS total_recharged,
       MAX(r.recharged_at) AS last_recharge
FROM vw_prepaid_subscribers s
LEFT JOIN recharge_history r ON r.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name;
GO
SELECT TOP (10) * FROM vw_prepaid_subscribers ORDER BY subscriber_id;
SELECT TOP (10) * FROM vw_recharge_summary ORDER BY subscriber_id;
