-- S1-T3: DDL scripts for WorkHubDB (SQL Server)
IF DB_ID('WorkHubDB') IS NULL CREATE DATABASE WorkHubDB;
GO
USE WorkHubDB;
GO
-- child tables are dropped first so the script can be re-run
DROP TABLE IF EXISTS PerformanceReview, Timesheet, LeaveRequest,
                     Employee, Department, Plant;
GO
CREATE TABLE Plant (
    PlantID   INT IDENTITY(1,1) CONSTRAINT PK_Plant PRIMARY KEY,
    PlantName NVARCHAR(100) NOT NULL,
    City      NVARCHAR(50)  NOT NULL
);

CREATE TABLE Department (
    DepartmentID   INT IDENTITY(1,1) CONSTRAINT PK_Department PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL,
    PlantID        INT NOT NULL
        CONSTRAINT FK_Department_Plant REFERENCES Plant(PlantID)
);

CREATE TABLE Employee (
    EmployeeID   INT IDENTITY(1,1) CONSTRAINT PK_Employee PRIMARY KEY,
    FirstName    NVARCHAR(50)  NOT NULL,
    LastName     NVARCHAR(50)  NOT NULL,
    Email        NVARCHAR(100) NOT NULL CONSTRAINT UQ_Employee_Email UNIQUE,
    DepartmentID INT NOT NULL
        CONSTRAINT FK_Employee_Department REFERENCES Department(DepartmentID),
    ManagerID    INT NULL          -- NULL for the top-level manager
        CONSTRAINT FK_Employee_Manager REFERENCES Employee(EmployeeID),
    HireDate     DATE NOT NULL,
    Salary       DECIMAL(12,2) NOT NULL
        CONSTRAINT CK_Employee_Salary CHECK (Salary >= 0)
);

CREATE TABLE LeaveRequest (
    LeaveID    INT IDENTITY(1,1) CONSTRAINT PK_LeaveRequest PRIMARY KEY,
    EmployeeID INT NOT NULL
        CONSTRAINT FK_LeaveRequest_Employee REFERENCES Employee(EmployeeID),
    LeaveType  NVARCHAR(30) NOT NULL,
    StartDate  DATE NOT NULL,
    EndDate    DATE NOT NULL,
    Status     NVARCHAR(20) NOT NULL
        CONSTRAINT DF_LeaveRequest_Status DEFAULT 'Pending'
);

CREATE TABLE Timesheet (
    TimesheetID   INT IDENTITY(1,1) CONSTRAINT PK_Timesheet PRIMARY KEY,
    EmployeeID    INT NOT NULL
        CONSTRAINT FK_Timesheet_Employee REFERENCES Employee(EmployeeID),
    WorkDate      DATE NOT NULL,
    HoursWorked   DECIMAL(4,2) NOT NULL
        CONSTRAINT CK_Timesheet_Hours CHECK (HoursWorked >= 0),
    OvertimeHours DECIMAL(4,2) NOT NULL
        CONSTRAINT DF_Timesheet_Overtime DEFAULT 0
);

CREATE TABLE PerformanceReview (
    ReviewID   INT IDENTITY(1,1) CONSTRAINT PK_PerformanceReview PRIMARY KEY,
    EmployeeID INT NOT NULL
        CONSTRAINT FK_Review_Employee REFERENCES Employee(EmployeeID),
    ReviewerID INT NOT NULL
        CONSTRAINT FK_Review_Reviewer REFERENCES Employee(EmployeeID),
    ReviewDate DATE NOT NULL,
    Rating     INT NOT NULL
        CONSTRAINT CK_Review_Rating CHECK (Rating BETWEEN 1 AND 5),
    Comments   NVARCHAR(500) NULL
);
GO