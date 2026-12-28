IF DB_ID('InsuranceDB') IS NULL
    CREATE DATABASE InsuranceDB;
GO

USE InsuranceDB;
GO

DROP TABLE IF EXISTS claims, premiums, policies, agents, customers;
GO

CREATE TABLE customers (
    customer_id INT         PRIMARY KEY,
    first_name  VARCHAR(30) NOT NULL,
    last_name   VARCHAR(30) NOT NULL,
    dob         DATE        NOT NULL
);

CREATE TABLE agents (
    agent_id   INT         PRIMARY KEY,
    agent_name VARCHAR(50) NOT NULL
);

CREATE TABLE policies (
    policy_id     INT         PRIMARY KEY,
    policy_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id   INT         NOT NULL REFERENCES customers(customer_id),
    agent_id      INT         NOT NULL REFERENCES agents(agent_id),
    product       VARCHAR(20) NOT NULL,
    start_date    DATE        NOT NULL,
    end_date      DATE        NOT NULL,
    status        VARCHAR(10) NOT NULL CHECK (status IN ('Active', 'Expired')),
    CHECK (end_date > start_date)
);

CREATE TABLE premiums (
    premium_id INT           PRIMARY KEY,
    policy_id  INT           NOT NULL REFERENCES policies(policy_id),
    paid_date  DATE          NOT NULL,
    amount     DECIMAL(10,2) NOT NULL CHECK (amount > 0)
);

CREATE TABLE claims (
    claim_id     INT           PRIMARY KEY,
    policy_id    INT           NOT NULL REFERENCES policies(policy_id),
    claim_date   DATE          NOT NULL,
    claim_amount DECIMAL(10,2) NOT NULL,
    status       VARCHAR(10)   NOT NULL CHECK (status IN ('Settled', 'Pending', 'Rejected'))
);
GO

INSERT INTO customers VALUES
    (1, 'Anita',   'Rao',     '1998-05-10'),
    (2, 'Suresh',  'Babu',    '1985-08-21'),
    (3, 'Meena',   'Das',     '1968-03-02'),
    (4, 'John',    'Peter',   '1990-11-15'),
    (5, 'Farah',   'Khan',    '2000-12-30'),
    (6, 'Ravi',    'Menon',   '1960-07-07'),
    (7, 'Lakshmi', 'Narayan', '1979-01-19');

INSERT INTO agents VALUES
    (1, 'Deepak'),
    (2, 'Kavya'),
    (3, 'Imran'),
    (4, 'Nisha'),
    (5, 'George'),
    (6, 'Pooja');

INSERT INTO policies VALUES
    (1,  'POL-HL-100001', 1, 1, 'Health', '2025-12-28', '2026-12-27', 'Active'),
    (2,  'POL-MT-100002', 2, 2, 'Motor',  '2026-01-10', '2027-01-09', 'Active'),
    (3,  'POL-HM-100003', 2, 1, 'Home',   '2026-02-15', '2027-02-14', 'Active'),
    (4,  'POL-HL-100004', 3, 3, 'Health', '2026-03-05', '2027-03-04', 'Active'),
    (5,  'POL-MT-100005', 4, 4, 'Motor',  '2025-04-01', '2026-03-31', 'Expired'),
    (6,  'POL-MT-100006', 4, 4, 'Motor',  '2026-04-01', '2027-03-31', 'Active'),
    (7,  'POL-HL-100007', 5, 5, 'Health', '2026-06-20', '2027-06-19', 'Active'),
    (8,  'POL-HM-100008', 6, 3, 'Home',   '2026-01-15', '2027-01-14', 'Active'),
    (9,  'POL-HL-100009', 6, 2, 'Health', '2026-09-01', '2027-08-31', 'Active'),
    (10, 'POL-MT-100010', 7, 6, 'Motor',  '2026-11-12', '2027-11-11', 'Active');

INSERT INTO premiums VALUES
    (1,  1,  '2025-12-28', 18000),
    (2,  2,  '2026-01-10', 12000),
    (3,  3,  '2026-02-15', 8000),
    (4,  4,  '2026-03-05', 30000),
    (5,  5,  '2025-04-01', 10000),
    (6,  6,  '2026-04-01', 11000),
    (7,  7,  '2026-06-20', 15000),
    (8,  8,  '2026-01-15', 9000),
    (9,  9,  '2026-09-01', 36000),
    (10, 10, '2026-11-12', 14000);

INSERT INTO claims VALUES
    (501, 1, '2026-03-10', 9000,  'Settled'),
    (502, 2, '2026-05-02', 6000,  'Settled'),
    (503, 4, '2026-07-18', 45000, 'Settled'),
    (504, 5, '2025-12-05', 4000,  'Rejected'),
    (505, 6, '2026-10-09', 7000,  'Pending'),
    (506, 8, '2026-11-20', 3000,  'Settled');
GO

DECLARE @asof DATE = '2026-12-22';

SELECT
    policy_number,
    product,
    end_date,
    DATEDIFF(DAY, @asof, end_date) AS days_left
FROM policies
WHERE status = 'Active'
    AND end_date BETWEEN @asof AND DATEADD(DAY, 30, @asof)
ORDER BY end_date;

SELECT
    p.product,
    SUM(pr.amount) AS premium_collected
FROM policies AS p
JOIN premiums AS pr
    ON pr.policy_id = p.policy_id
GROUP BY p.product
ORDER BY premium_collected DESC;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(*) AS active_policies
FROM customers AS c
JOIN policies AS p
    ON p.customer_id = c.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) > 1
ORDER BY c.customer_id;

WITH prem AS (
    SELECT
        p.product,
        SUM(pr.amount) AS premium
    FROM policies AS p
    JOIN premiums AS pr
        ON pr.policy_id = p.policy_id
    GROUP BY p.product
),
clm AS (
    SELECT
        p.product,
        SUM(c.claim_amount) AS settled
    FROM policies AS p
    JOIN claims AS c
        ON c.policy_id = p.policy_id
    WHERE c.status = 'Settled'
    GROUP BY p.product
)
SELECT
    prem.product,
    prem.premium,
    ISNULL(clm.settled, 0) AS settled_claims,
    CAST(100.0 * ISNULL(clm.settled, 0) / prem.premium AS DECIMAL(6,2)) AS claim_ratio_percent
FROM prem
LEFT JOIN clm
    ON clm.product = prem.product
ORDER BY claim_ratio_percent DESC;

SELECT
    p.policy_number,
    p.product
FROM policies AS p
LEFT JOIN claims AS c
    ON c.policy_id = p.policy_id
WHERE c.claim_id IS NULL
ORDER BY p.policy_number;

WITH aged AS (
    SELECT
        customer_id,
        DATEDIFF(YEAR, dob, @asof)
            - CASE
                  WHEN DATEADD(YEAR, DATEDIFF(YEAR, dob, @asof), dob) > @asof THEN 1
                  ELSE 0
              END AS age
    FROM customers
),
banded AS (
    SELECT
        customer_id,
        CASE
            WHEN age < 30 THEN 'Under 30'
            WHEN age < 45 THEN '30-44'
            WHEN age < 60 THEN '45-59'
            ELSE '60 and above'
        END AS age_band
    FROM aged
)
SELECT
    b.age_band,
    COUNT(*) AS premium_count,
    CAST(AVG(pr.amount) AS DECIMAL(10,2)) AS avg_premium
FROM banded AS b
JOIN policies AS p
    ON p.customer_id = b.customer_id
JOIN premiums AS pr
    ON pr.policy_id = p.policy_id
GROUP BY b.age_band
ORDER BY avg_premium DESC;

SELECT
    FORMAT(start_date, 'yyyy-MM') AS start_month,
    COUNT(*) AS new_policies
FROM policies
WHERE start_date >= '2026-01-01'
    AND start_date < '2027-01-01'
GROUP BY FORMAT(start_date, 'yyyy-MM')
ORDER BY start_month;

SELECT TOP (5)
    a.agent_name,
    SUM(pr.amount) AS total_premium
FROM agents AS a
JOIN policies AS p
    ON p.agent_id = a.agent_id
JOIN premiums AS pr
    ON pr.policy_id = p.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC;

SELECT
    CONCAT(LEFT(policy_number, 7), REPLICATE('*', 4), RIGHT(policy_number, 2)) AS masked_policy,
    UPPER(product) AS product,
    DATEDIFF(DAY, start_date, @asof) AS policy_age_days,
    CASE
        WHEN start_date > DATEADD(MONTH, -6, @asof) THEN '0-6 months'
        WHEN start_date > DATEADD(MONTH, -12, @asof) THEN '6-12 months'
        ELSE '12+ months'
    END AS policy_age_band
FROM policies
ORDER BY policy_id;
