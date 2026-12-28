IF DB_ID('TelecomDB') IS NULL
    CREATE DATABASE TelecomDB;
GO

USE TelecomDB;
GO

DROP TABLE IF EXISTS invoices, call_records, subscribers, plans;
GO

CREATE TABLE plans (
    plan_id       INT           PRIMARY KEY,
    plan_name     VARCHAR(20)   NOT NULL,
    monthly_fee   DECIMAL(10,2) NOT NULL,
    data_limit_mb INT           NOT NULL
);

CREATE TABLE subscribers (
    subscriber_id   INT         PRIMARY KEY,
    subscriber_name VARCHAR(40) NOT NULL,
    circle          VARCHAR(30) NOT NULL,
    plan_id         INT         NOT NULL REFERENCES plans(plan_id)
);

CREATE TABLE call_records (
    record_id     INT  PRIMARY KEY,
    subscriber_id INT  NOT NULL REFERENCES subscribers(subscriber_id),
    usage_date    DATE NOT NULL,
    call_minutes  INT  NOT NULL CHECK (call_minutes >= 0),
    data_mb       INT  NOT NULL CHECK (data_mb >= 0)
);

CREATE TABLE invoices (
    invoice_id    INT           PRIMARY KEY,
    subscriber_id INT           NOT NULL REFERENCES subscribers(subscriber_id),
    billing_month DATE          NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    due_date      DATE          NOT NULL,
    paid_date     DATE          NULL
);
GO

INSERT INTO plans VALUES
    (1, 'Basic', 199, 2048),
    (2, 'Plus',  399, 5120),
    (3, 'Max',   699, 10240);

INSERT INTO subscribers VALUES
    (1, 'Aravind', 'Tamil Nadu',  1),
    (2, 'Bhavna',  'Karnataka',   1),
    (3, 'Charles', 'Maharashtra', 2),
    (4, 'Deepa',   'Tamil Nadu',  2),
    (5, 'Farhan',  'Karnataka',   3),
    (6, 'Gita',    'Maharashtra', 1),
    (7, 'Hari',    'Karnataka',   2),
    (8, 'Isha',    'Maharashtra', 3);

INSERT INTO call_records VALUES
    (1,  1, '2026-10-05', 30,  900),
    (2,  1, '2026-10-18', 45,  1500),
    (3,  2, '2026-10-07', 60,  1000),
    (4,  3, '2026-10-12', 20,  3000),
    (5,  3, '2026-10-25', 35,  2600),
    (6,  4, '2026-10-15', 90,  4000),
    (7,  5, '2026-10-20', 120, 7000),
    (8,  6, '2026-10-22', 25,  500),
    (9,  1, '2026-11-04', 40,  1200),
    (10, 2, '2026-11-09', 50,  2500),
    (11, 4, '2026-11-14', 75,  3500),
    (12, 5, '2026-11-19', 150, 11000),
    (13, 6, '2026-11-23', 15,  700),
    (14, 3, '2026-11-27', 55,  4200);

INSERT INTO invoices VALUES
    (1,  1, '2026-10-01', 298, '2026-11-15', '2026-11-10'),
    (2,  2, '2026-10-01', 199, '2026-11-15', NULL),
    (3,  3, '2026-10-01', 498, '2026-11-15', '2026-11-10'),
    (4,  4, '2026-10-01', 399, '2026-11-15', '2026-11-10'),
    (5,  5, '2026-10-01', 699, '2026-11-15', '2026-11-10'),
    (6,  6, '2026-10-01', 199, '2026-11-15', '2026-11-20'),
    (7,  7, '2026-10-01', 399, '2026-11-15', '2026-11-10'),
    (8,  8, '2026-10-01', 699, '2026-11-15', NULL),
    (9,  1, '2026-11-01', 199, '2026-12-15', '2026-12-10'),
    (10, 2, '2026-11-01', 298, '2026-12-15', '2026-12-10'),
    (11, 3, '2026-11-01', 399, '2026-12-15', '2026-12-10'),
    (12, 4, '2026-11-01', 399, '2026-12-15', NULL),
    (13, 5, '2026-11-01', 798, '2026-12-15', '2026-12-10'),
    (14, 6, '2026-11-01', 199, '2026-12-15', NULL),
    (15, 7, '2026-11-01', 399, '2026-12-15', '2026-12-10'),
    (16, 8, '2026-11-01', 699, '2026-12-15', NULL);
GO

DECLARE @asof DATE = '2026-12-22';

SELECT
    p.plan_name,
    ISNULL(SUM(c.call_minutes), 0) AS total_minutes
FROM plans AS p
JOIN subscribers AS s
    ON s.plan_id = p.plan_id
LEFT JOIN call_records AS c
    ON c.subscriber_id = s.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_minutes DESC;

SELECT
    s.subscriber_name,
    FORMAT(c.usage_date, 'yyyy-MM') AS usage_month,
    SUM(c.data_mb) AS used_mb,
    p.data_limit_mb,
    SUM(c.data_mb) - p.data_limit_mb AS excess_mb
FROM subscribers AS s
JOIN plans AS p
    ON p.plan_id = s.plan_id
JOIN call_records AS c
    ON c.subscriber_id = s.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.data_limit_mb,
    FORMAT(c.usage_date, 'yyyy-MM')
HAVING SUM(c.data_mb) > p.data_limit_mb
ORDER BY usage_month, s.subscriber_name;

SELECT
    FORMAT(billing_month, 'yyyy-MM') AS bill_month,
    SUM(amount) AS revenue
FROM invoices
GROUP BY FORMAT(billing_month, 'yyyy-MM')
ORDER BY bill_month;

SELECT
    i.invoice_id,
    s.subscriber_name,
    i.amount,
    i.due_date,
    DATEDIFF(DAY, i.due_date, @asof) AS days_overdue
FROM invoices AS i
JOIN subscribers AS s
    ON s.subscriber_id = i.subscriber_id
WHERE i.paid_date IS NULL
    AND DATEDIFF(DAY, i.due_date, @asof) > 15
ORDER BY i.invoice_id;

SELECT
    s.subscriber_id,
    s.subscriber_name,
    s.circle
FROM subscribers AS s
LEFT JOIN call_records AS c
    ON c.subscriber_id = s.subscriber_id
WHERE c.record_id IS NULL
ORDER BY s.subscriber_id;

SELECT
    s.circle,
    CAST(SUM(i.amount)
         / COUNT(DISTINCT s.subscriber_id)
         / COUNT(DISTINCT i.billing_month)
         AS DECIMAL(10,2)) AS monthly_arpu
FROM subscribers AS s
JOIN invoices AS i
    ON i.subscriber_id = s.subscriber_id
GROUP BY s.circle
ORDER BY monthly_arpu DESC;

SELECT
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans AS p
LEFT JOIN subscribers AS s
    ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC, p.plan_name;

SELECT TOP (10)
    s.subscriber_name,
    SUM(c.data_mb) AS total_mb
FROM subscribers AS s
JOIN call_records AS c
    ON c.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_mb DESC;

SELECT
    CONCAT('INV-', FORMAT(i.billing_month, 'yyyyMM'), '-',
           RIGHT(CONCAT('00000', i.invoice_id), 5)) AS invoice_number,
    UPPER(s.subscriber_name) AS subscriber,
    CASE
        WHEN i.paid_date <= i.due_date THEN 'Paid on time'
        WHEN i.paid_date > i.due_date THEN 'Paid late'
        WHEN @asof <= i.due_date THEN 'Not yet due'
        ELSE CONCAT('Overdue by ', DATEDIFF(DAY, i.due_date, @asof), ' days')
    END AS due_status
FROM invoices AS i
JOIN subscribers AS s
    ON s.subscriber_id = i.subscriber_id
ORDER BY i.invoice_id;

WITH usage_total AS (
    SELECT
        s.subscriber_id,
        SUM(c.call_minutes) AS minutes
    FROM subscribers AS s
    LEFT JOIN call_records AS c
        ON c.subscriber_id = s.subscriber_id
    GROUP BY s.subscriber_id
)
SELECT
    COUNT(*) AS all_subscribers,
    COUNT(minutes) AS with_usage,
    SUM(minutes) AS sum_ignoring_null,
    SUM(ISNULL(minutes, 0)) AS sum_null_as_zero,
    CAST(AVG(minutes * 1.0) AS DECIMAL(10,2)) AS avg_ignoring_null,
    CAST(AVG(ISNULL(minutes, 0) * 1.0) AS DECIMAL(10,2)) AS avg_null_as_zero
FROM usage_total;
