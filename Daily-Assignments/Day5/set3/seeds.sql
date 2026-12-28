USE hospital_db;
SET SQL_SAFE_UPDATES = 0;

INSERT INTO department (dept_name) VALUES
('Cardiology'),('Orthopedics'),('Pediatrics'),('Neurology'),('General Medicine');

INSERT INTO doctor (doctor_name, dept_id) VALUES
('Dr. Arvind Rao',1),('Dr. Sunita Das',1),('Dr. Karan Mehta',2),('Dr. Lata Pillai',3),
('Dr. Faisal Khan',4),('Dr. Geeta Nair',5),('Dr. Harish Babu',5),('Dr. Irfan Syed',2);

INSERT INTO patient (patient_name, address, phone) VALUES
('Arun Prakash','12 Gandhi St, Chennai','9840000001'),
('Divya Menon','45 Lake View, Chennai','9840000002'),
('Karthik Raja','7 MG Road, Bengaluru','9840000003'),
('Meena Iyer','88 Anna Salai, Chennai','9840000004'),
('Ravi Shankar','23 Park Ave, Chennai','9840000005'),
('Sneha Reddy','56 Church St, Bengaluru','9840000006'),
('Vikram Singh','90 Nehru Nagar, Chennai','9840000007'),
('Lakshmi Devi','34 Temple Rd, Chennai','9840000008'),
('Manoj Kumar','67 Beach Rd, Chennai','9840000009'),
('Nisha Verma','21 Hill St, Bengaluru','9840000010'),
('Pooja Sharma','15 Rose Garden, Chennai','9840000011'),
('Rohit Jain','8 Mount Rd, Chennai','9840000012');

INSERT INTO visit (patient_id, doctor_id, visit_date, diagnosis, prescription, status) VALUES
(1,1,'2026-11-03','Hypertension','Amlodipine 5mg','Closed'),
(2,3,'2026-11-05','Fracture','Painkillers and cast','Closed'),
(3,4,'2026-11-07','Viral fever','Paracetamol syrup','Closed'),
(4,6,'2026-11-10','Diabetes','Metformin 500mg','Open'),
(5,5,'2026-11-12','Migraine','Sumatriptan','Open'),
(6,2,'2026-11-15','Arrhythmia','Beta blockers','Closed'),
(7,7,'2026-11-18','Common cold','Cetirizine','Closed'),
(8,8,'2026-11-21','Knee pain','Physiotherapy','Open'),
(9,1,'2026-12-02','Chest pain','ECG and aspirin','Open'),
(10,4,'2026-12-04','Asthma','Inhaler','Open'),
(11,6,'2026-10-20','Fever','Paracetamol','Closed'),
(12,5,'2026-10-25','Epilepsy review','Levetiracetam','Closed'),
(1,2,'2026-12-10','Follow-up','Same medicines','Open'),
(3,4,'2026-12-12','Follow-up','None','Open'),
(6,1,'2026-12-15','Check-up','None','Open');

INSERT INTO billing (visit_id, amount, bill_date) VALUES
(1,1500,'2026-11-03'),(2,6000,'2026-11-05'),(3,500,'2026-11-07'),(4,1200,'2026-11-10'),
(5,2500,'2026-11-12'),(6,4500,'2026-11-15'),(7,300,'2026-11-18'),(8,1800,'2026-11-21'),
(9,3500,'2026-12-02'),(10,900,'2026-12-04'),(11,400,'2026-10-20'),(12,2200,'2026-10-25'),
(13,800,'2026-12-10'),(14,600,'2026-12-12'),(15,1000,'2026-12-15');

-- Row counts (expected: 5, 8, 12, 15, 15)
SELECT 'department' AS tbl, COUNT(*) AS n FROM department UNION ALL
SELECT 'doctor', COUNT(*) FROM doctor UNION ALL
SELECT 'patient', COUNT(*) FROM patient UNION ALL
SELECT 'visit', COUNT(*) FROM visit UNION ALL
SELECT 'billing', COUNT(*) FROM billing;


INSERT INTO patient (patient_name, address, phone) VALUES ('Tarun Bose','77 Garden St, Chennai','9840000013');
INSERT INTO visit (patient_id, doctor_id, visit_date, diagnosis, prescription)
VALUES (13, 6, '2026-12-18', 'Back pain', 'Muscle relaxant');
INSERT INTO billing (visit_id, amount, bill_date) VALUES (16, 700, '2026-12-18');
SELECT visit_id, diagnosis, status FROM visit WHERE visit_id = 16;              -- status = Open (DEFAULT)

-- UPDATE with before / after
SELECT visit_id, status FROM visit WHERE visit_id = 4;                          -- BEFORE: Open
UPDATE visit SET status = 'Closed' WHERE visit_id = 4;
SELECT visit_id, status FROM visit WHERE visit_id = 4;                          -- AFTER: Closed
UPDATE patient SET address = '99 New Colony, Chennai' WHERE patient_id = 2;

-- DELETE (the visit's bill is removed too, through CASCADE)
SELECT COUNT(*) AS visits, (SELECT COUNT(*) FROM billing) AS bills FROM visit;  -- 16, 16
DELETE FROM visit WHERE visit_id = 14;
SELECT COUNT(*) AS visits, (SELECT COUNT(*) FROM billing) AS bills FROM visit;  -- 15, 15

-- Patients visited in November 2026 (expected: 8 rows, Arun Prakash to Lakshmi Devi)
SELECT p.patient_name, v.visit_date, v.diagnosis
FROM patient p JOIN visit v ON p.patient_id = v.patient_id
WHERE v.visit_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY v.visit_date;

-- Doctors of a department using LIKE (expected: Dr. Arvind Rao, Dr. Sunita Das)
SELECT d.doctor_name, dp.dept_name
FROM doctor d JOIN department dp ON d.dept_id = dp.dept_id
WHERE dp.dept_name LIKE 'Card%';

-- More LIKE examples (expected: Sneha Reddy; then visits 3 and 11)
SELECT patient_name FROM patient WHERE patient_name LIKE 'S%';
SELECT visit_id, diagnosis FROM visit WHERE diagnosis LIKE '%fever%';

-- ================= TASK 3: ALTER TABLE =================
-- (a) ADD COLUMN: existing rows get NULL
ALTER TABLE patient ADD COLUMN insurance_id VARCHAR(20) NULL;
DESCRIBE patient;
UPDATE patient SET insurance_id = 'INS1001' WHERE patient_id = 1;
UPDATE patient SET insurance_id = 'INS1002' WHERE patient_id = 2;
SELECT patient_id, patient_name, insurance_id FROM patient LIMIT 4;

-- (b) RENAME TABLE: data, keys and constraints stay; only the name changes
RENAME TABLE billing TO visit_billing;
SHOW TABLES;
SELECT * FROM visit_billing LIMIT 3;

-- (c) DROP CONSTRAINT: the non-negative rule is removed
ALTER TABLE visit_billing DROP CHECK chk_bill_amount;
UPDATE visit_billing SET amount = -50 WHERE bill_id = 1;                        -- now succeeds
SELECT bill_id, amount FROM visit_billing WHERE bill_id = 1;                    -- -50
UPDATE visit_billing SET amount = 1500 WHERE bill_id = 1;                       -- restore the value

