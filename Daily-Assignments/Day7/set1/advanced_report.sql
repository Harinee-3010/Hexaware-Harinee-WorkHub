IF DB_ID('LogisticsDB') IS NULL
    CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

DROP TABLE IF EXISTS delivery_events, shipments, employees, customers, carriers, hubs;

CREATE TABLE hubs (
    hub_id   INT PRIMARY KEY,
    hub_name VARCHAR(30)
);

CREATE TABLE carriers (
    carrier_id   INT PRIMARY KEY,
    carrier_name VARCHAR(30)
);

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(30)
);

CREATE TABLE employees (
    emp_id        INT PRIMARY KEY,
    emp_name      VARCHAR(30),
    hub_id        INT REFERENCES hubs,
    supervisor_id INT REFERENCES employees
);

CREATE TABLE shipments (
    shipment_id    INT PRIMARY KEY,
    customer_id    INT REFERENCES customers,
    carrier_id     INT REFERENCES carriers,
    origin_hub     INT REFERENCES hubs,
    dest_hub       INT REFERENCES hubs,
    promised_date  DATE,
    delivered_date DATE,
    cost           DECIMAL(10,2)
);

CREATE TABLE delivery_events (
    event_id    INT PRIMARY KEY,
    shipment_id INT REFERENCES shipments,
    event_type  VARCHAR(20),
    event_date  DATE
);

INSERT INTO hubs VALUES
    (1, 'Chennai'),
    (2, 'Mumbai'),
    (3, 'Delhi'),
    (4, 'Kochi');

INSERT INTO carriers VALUES
    (1, 'BlueDart'),
    (2, 'Delhivery'),
    (3, 'DTDC'),
    (4, 'Ekart');

INSERT INTO customers VALUES
    (1, 'Arun'),
    (2, 'Priya'),
    (3, 'Rahul'),
    (4, 'Sneha');

INSERT INTO employees VALUES
    (1, 'Meena',   1, NULL),
    (2, 'Karthik', 1, 1),
    (3, 'Divya',   2, 1),
    (4, 'Vikram',  2, 3);

INSERT INTO shipments VALUES
    (101, 1, 1, 1, 2, '2026-12-01', '2026-12-05', 500),
    (102, 1, 2, 1, 3, '2026-12-03', '2026-12-03', 700),
    (103, 1, 3, 2, 4, '2026-12-05', '2026-12-06', 900),
    (104, 1, 1, 3, 1, '2026-12-08', '2026-12-08', 650),
    (105, 2, 2, 2, 3, '2026-12-10', '2026-12-16', 800),
    (106, 2, 3, 1, 2, '2026-12-12', '2026-12-12', 400),
    (107, 3, 1, 3, 2, '2026-12-15', '2026-12-18', 750),
    (108, 3, 2, 2, 1, '2026-12-24', NULL,         600);

INSERT INTO delivery_events VALUES
    (1, 101, 'Delivered',  '2026-12-05'),
    (2, 102, 'Delivered',  '2026-12-03'),
    (3, 103, 'Delivered',  '2026-12-06'),
    (4, 105, 'Delayed',    '2026-12-11'),
    (5, 105, 'Delivered',  '2026-12-16'),
    (6, 108, 'Dispatched', '2026-12-22');
GO

SELECT
    s.shipment_id,
    c.carrier_name,
    DATEDIFF(DAY, s.promised_date, s.delivered_date) AS delay_days
FROM shipments AS s
JOIN carriers AS c
    ON c.carrier_id = s.carrier_id
WHERE DATEDIFF(DAY, s.promised_date, s.delivered_date) > 2;

SELECT h.hub_name
FROM hubs AS h
LEFT JOIN shipments AS s
    ON s.origin_hub = h.hub_id
WHERE s.shipment_id IS NULL;

SELECT
    e.emp_name,
    m.emp_name AS supervisor
FROM employees AS e
LEFT JOIN employees AS m
    ON m.emp_id = e.supervisor_id;

SELECT
    s.shipment_id,
    c.customer_name,
    o.hub_name AS origin,
    d.hub_name AS destination
FROM shipments AS s
JOIN customers AS c
    ON c.customer_id = s.customer_id
JOIN hubs AS o
    ON o.hub_id = s.origin_hub
JOIN hubs AS d
    ON d.hub_id = s.dest_hub;

SELECT c.customer_name
FROM customers AS c
LEFT JOIN shipments AS s
    ON s.customer_id = c.customer_id
WHERE s.shipment_id IS NULL;

SELECT
    c.carrier_name,
    s.shipment_id
FROM carriers AS c
FULL JOIN shipments AS s
    ON s.carrier_id = c.carrier_id;

SELECT
    c.carrier_name,
    ISNULL(SUM(s.cost), 0) AS total_cost
FROM carriers AS c
LEFT JOIN shipments AS s
    ON s.carrier_id = c.carrier_id
GROUP BY c.carrier_name;

SELECT
    a.emp_name,
    b.emp_name AS colleague
FROM employees AS a
JOIN employees AS b
    ON a.hub_id = b.hub_id
    AND a.emp_id < b.emp_id;

SELECT s.shipment_id
FROM shipments AS s
LEFT JOIN delivery_events AS e
    ON e.shipment_id = s.shipment_id
WHERE e.event_id IS NULL;

SELECT
    h.hub_name,
    ISNULL(o.cnt, 0) AS outbound,
    ISNULL(i.cnt, 0) AS inbound
FROM (
    SELECT origin_hub AS hub_id, COUNT(*) AS cnt
    FROM shipments
    GROUP BY origin_hub
) AS o
FULL JOIN (
    SELECT dest_hub AS hub_id, COUNT(*) AS cnt
    FROM shipments
    GROUP BY dest_hub
) AS i
    ON i.hub_id = o.hub_id
JOIN hubs AS h
    ON h.hub_id = COALESCE(o.hub_id, i.hub_id);

SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
    WHERE carrier_id = 1
);

SELECT c.customer_name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM hubs AS h
    WHERE NOT EXISTS (
        SELECT 1
        FROM shipments AS s
        WHERE s.customer_id = c.customer_id
            AND s.dest_hub = h.hub_id
    )
);

SELECT c.carrier_name
FROM carriers AS c
JOIN shipments AS s
    ON s.carrier_id = c.carrier_id
GROUP BY c.carrier_name
HAVING AVG(DATEDIFF(DAY, s.promised_date, s.delivered_date) * 1.0) > (
    SELECT AVG(DATEDIFF(DAY, promised_date, delivered_date) * 1.0)
    FROM shipments
);

SELECT
    shipment_id,
    cost
FROM shipments
WHERE cost > ANY (
    SELECT cost
    FROM shipments
    WHERE carrier_id = 3
);

SELECT
    shipment_id,
    cost
FROM shipments
WHERE cost > ALL (
    SELECT cost
    FROM shipments
    WHERE carrier_id = 3
);

SELECT DISTINCT c.customer_name
FROM customers AS c
JOIN shipments AS s
    ON s.customer_id = c.customer_id
WHERE s.carrier_id = 1;

SELECT
    shipment_id,
    cost
FROM shipments
WHERE cost > (
    SELECT AVG(cost)
    FROM shipments
);

SELECT
    s.shipment_id,
    s.cost
FROM shipments AS s
JOIN (
    SELECT AVG(cost) AS avg_cost
    FROM shipments
) AS a
    ON s.cost > a.avg_cost;

SELECT
    h.hub_name,
    MAX(s.cost) AS second_highest
FROM shipments AS s
JOIN hubs AS h
    ON h.hub_id = s.origin_hub
WHERE s.cost < (
    SELECT MAX(x.cost)
    FROM shipments AS x
    WHERE x.origin_hub = s.origin_hub
)
GROUP BY h.hub_name;
