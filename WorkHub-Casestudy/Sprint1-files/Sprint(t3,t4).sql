USE WorkHubDB;
GO
SET NOCOUNT ON;

INSERT INTO Plant (PlantName, City) VALUES
('Chennai Plant','Chennai'),('Pune Plant','Pune'),
('Coimbatore Plant','Coimbatore'),('Hosur Plant','Hosur'),
('Sanand Plant','Ahmedabad'),('Gurugram Plant','Gurugram'),
('Mysuru Plant','Mysuru'),('Nashik Plant','Nashik'),
('Indore Plant','Indore'),('Vizag Plant','Visakhapatnam');

INSERT INTO Department (DepartmentName, PlantID) VALUES
('Production',1),('Quality',2),('Maintenance',3),('Human Resources',4),
('Finance',5),('Logistics',6),('Engineering',7),('Safety',8),
('Procurement',9),('Information Technology',10);

-- employees 1-4 are managers, so they are listed first
INSERT INTO Employee
(FirstName, LastName, Email, DepartmentID, ManagerID, HireDate, Salary) VALUES
('Anita','Rao','anita.rao@workhub.com',1,NULL,'2015-03-02',180000),
('Vikram','Nair','vikram.nair@workhub.com',2,1,'2016-07-11',140000),
('Meena','Iyer','meena.iyer@workhub.com',3,1,'2017-01-09',135000),
('Rohit','Shah','rohit.shah@workhub.com',4,1,'2018-05-21',130000),
('Arun','Kumar','arun.kumar@workhub.com',1,2,'2019-02-18',65000),
('Priya','Menon','priya.menon@workhub.com',2,2,'2019-08-05',68000),
('Rahul','Verma','rahul.verma@workhub.com',3,3,'2020-01-13',60000),
('Sneha','Patil','sneha.patil@workhub.com',4,4,'2020-06-22',58000),
('Karthik','Raja','karthik.raja@workhub.com',5,4,'2020-11-02',72000),
('Divya','Sharma','divya.sharma@workhub.com',6,2,'2021-03-15',55000),
('Suresh','Babu','suresh.babu@workhub.com',7,3,'2021-07-19',75000),
('Lakshmi','Devi','lakshmi.devi@workhub.com',8,3,'2021-10-04',57000),
('Manoj','Singh','manoj.singh@workhub.com',9,4,'2022-01-10',54000),
('Farah','Khan','farah.khan@workhub.com',10,4,'2022-04-25',80000),
('Deepak','Joshi','deepak.joshi@workhub.com',1,2,'2022-09-12',50000),
('Nisha','Reddy','nisha.reddy@workhub.com',2,2,'2023-02-06',48000),
('Ajay','Das','ajay.das@workhub.com',3,3,'2023-05-29',47000),
('Pooja','Gupta','pooja.gupta@workhub.com',6,2,'2023-09-18',46000),
('Imran','Ali','imran.ali@workhub.com',7,3,'2024-03-11',52000),
('Kavya','Pillai','kavya.pillai@workhub.com',10,4,'2024-08-26',51000);

INSERT INTO LeaveRequest (EmployeeID, LeaveType, StartDate, EndDate, Status) VALUES
(5,'Casual','2026-11-05','2026-11-06','Approved'),
(6,'Sick','2026-11-09','2026-11-10','Approved'),
(7,'Earned','2026-11-16','2026-11-20','Approved'),
(8,'Casual','2026-11-23','2026-11-23','Rejected'),
(9,'Sick','2026-11-26','2026-11-27','Approved'),
(10,'Earned','2026-12-01','2026-12-04','Pending'),
(11,'Casual','2026-12-07','2026-12-08','Pending'),
(12,'Sick','2026-12-09','2026-12-09','Approved'),
(13,'Earned','2026-12-14','2026-12-18','Pending'),
(14,'Casual','2026-12-21','2026-12-22','Approved'),
(15,'Sick','2026-12-23','2026-12-24','Pending'),
(16,'Earned','2026-12-28','2026-12-31','Pending');

INSERT INTO PerformanceReview
(EmployeeID, ReviewerID, ReviewDate, Rating, Comments) VALUES
(5,2,'2026-06-15',4,'Consistent output'),
(6,2,'2026-06-15',5,'Excellent quality checks'),
(7,3,'2026-06-16',3,'Meets expectations'),
(8,4,'2026-06-16',4,'Good team support'),
(9,4,'2026-06-17',5,'Accurate reporting'),
(10,2,'2026-06-17',3,'Needs better planning'),
(11,3,'2026-06-18',4,'Strong technical skills'),
(12,3,'2026-06-18',4,'Follows safety rules'),
(13,4,'2026-06-19',2,'Missed deadlines'),
(14,4,'2026-06-19',5,'Outstanding ownership'),
(15,2,'2026-06-22',3,'Steady progress'),
(16,2,'2026-06-22',4,'Quick learner');

-- Timesheet: 20 employees x 15 working days = 300 rows
INSERT INTO Timesheet (EmployeeID, WorkDate, HoursWorked, OvertimeHours)
SELECT e.EmployeeID,
       DATEADD(DAY, d.n, CAST('2026-11-02' AS DATE)),
       8,
       CASE WHEN (e.EmployeeID + d.n) % 5 = 0 THEN 2 ELSE 0 END
FROM Employee e
CROSS JOIN (VALUES (0),(1),(2),(3),(4),(7),(8),(9),(10),(11),
                   (14),(15),(16),(17),(18)) AS d(n);

-- row counts
SELECT 'Plant' AS TableName, COUNT(*) AS TotalRows FROM Plant
UNION ALL SELECT 'Department', COUNT(*) FROM Department
UNION ALL SELECT 'Employee', COUNT(*) FROM Employee
UNION ALL SELECT 'LeaveRequest', COUNT(*) FROM LeaveRequest
UNION ALL SELECT 'Timesheet', COUNT(*) FROM Timesheet
UNION ALL SELECT 'PerformanceReview', COUNT(*) FROM PerformanceReview;
GO

SELECT * FROM Department;
SELECT * FROM Employee;
SELECT * FROM LeaveRequest;
SELECT * FROM Timesheet;
SELECT * FROM PerformanceReview;