IF DB_ID('InsuranceDB') IS NULL CREATE DATABASE InsuranceDB;
GO
USE InsuranceDB;
GO
DROP VIEW IF EXISTS vw_policy_due;
DROP TABLE IF EXISTS policy_audit, claims, policies, customers, agents;

CREATE TABLE agents (agent_id INT PRIMARY KEY, agent_name VARCHAR(30));
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30),
    city VARCHAR(30), phone VARCHAR(15), pan_no VARCHAR(10), date_of_birth DATE);
CREATE TABLE policies (policy_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers,
    agent_id INT REFERENCES agents,
    base_premium DECIMAL(10,2), premium DECIMAL(10,2),
    end_date DATE, premium_due_date DATE, premium_paid BIT,
    no_claim_years INT, status VARCHAR(10));
CREATE TABLE claims (claim_id INT PRIMARY KEY,
    policy_id INT REFERENCES policies, claim_date DATE, status VARCHAR(10));
CREATE TABLE policy_audit (audit_id INT IDENTITY PRIMARY KEY,
    policy_id INT, action VARCHAR(10),
    old_premium DECIMAL(10,2), new_premium DECIMAL(10,2),
    old_status VARCHAR(10), new_status VARCHAR(10),
    changed_at DATETIME2 DEFAULT SYSDATETIME());

INSERT INTO agents VALUES (1,'Meena'),(2,'Karthik');
INSERT INTO customers VALUES
(1,'Arun','Chennai','9000000001','AAAAA0001A','1990-04-12'),
(2,'Priya','Kochi','9000000002','AAAAA0002A','1988-09-03'),
(3,'Rahul','Mumbai','9000000003','AAAAA0003A','1995-01-25'),
(4,'Sneha','Delhi','9000000004','AAAAA0004A','1992-07-18');

DECLARE @today DATE = CAST(GETDATE() AS DATE);
INSERT INTO policies VALUES
(101,1,1,12000,12000,DATEADD(DAY,10,@today),DATEADD(DAY,-30,@today),1,1,'Active'),
(102,2,1,15000,15000,DATEADD(DAY,20,@today),DATEADD(DAY,-40,@today),1,0,'Active'),
(103,3,2,10000,10000,DATEADD(DAY,200,@today),DATEADD(DAY,-15,@today),0,2,'Active'),
(104,4,2,18000,18000,DATEADD(DAY,300,@today),DATEADD(DAY,-5,@today),0,0,'Active');
INSERT INTO claims VALUES (1,102,DATEADD(DAY,-12,@today),'Pending');
GO

CREATE OR ALTER VIEW vw_policy_due AS
SELECT p.policy_id, c.customer_name, c.city, a.agent_name,
       p.premium, p.end_date,
       DATEDIFF(DAY, CAST(GETDATE() AS DATE), p.end_date) AS days_left
FROM policies p
JOIN customers c ON c.customer_id = p.customer_id
JOIN agents a    ON a.agent_id = p.agent_id
WHERE p.status = 'Active'
  AND p.end_date BETWEEN CAST(GETDATE() AS DATE)
                     AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO
SELECT * FROM vw_policy_due ORDER BY days_left;
