USE WorkHubDB;
GO
SET NOCOUNT ON;

DECLARE @t TABLE (TestNo INT IDENTITY, ConstraintName VARCHAR(30),
                  Expected VARCHAR(6), Query NVARCHAR(1000),
                  Actual VARCHAR(6), ErrorMessage NVARCHAR(2048));

DECLARE @emp NVARCHAR(300) = N'INSERT INTO Employee (FirstName, LastName, Email,
 DepartmentID, ManagerID, HireDate, Salary) VALUES (''Test'',''User'',';
DECLARE @ts NVARCHAR(200) =
 N'INSERT INTO Timesheet (EmployeeID, WorkDate, HoursWorked) VALUES ';
DECLARE @lr NVARCHAR(200) =
 N'INSERT INTO LeaveRequest (EmployeeID, LeaveType, StartDate, EndDate';
DECLARE @pr NVARCHAR(200) =
 N'INSERT INTO PerformanceReview (EmployeeID, ReviewerID, ReviewDate, Rating) VALUES ';

INSERT INTO @t (ConstraintName, Expected, Query) VALUES
('UQ_Employee_Email','Accept', @emp + N'''new1@workhub.com'',1,1,''2026-01-01'',1000)'),
('UQ_Employee_Email','Reject', @emp + N'''anita.rao@workhub.com'',1,1,''2026-01-01'',1000)'),
('CK_Employee_Salary','Accept', @emp + N'''new2@workhub.com'',1,1,''2026-01-01'',0)'),
('CK_Employee_Salary','Reject', @emp + N'''new3@workhub.com'',1,1,''2026-01-01'',-1)'),
('FK_Employee_Department','Accept', @emp + N'''new4@workhub.com'',2,1,''2026-01-01'',1000)'),
('FK_Employee_Department','Reject', @emp + N'''new5@workhub.com'',999,1,''2026-01-01'',1000)'),
('FK_Employee_Manager','Accept', @emp + N'''new6@workhub.com'',1,2,''2026-01-01'',1000)'),
('FK_Employee_Manager','Reject', @emp + N'''new7@workhub.com'',1,999,''2026-01-01'',1000)'),
('FK_Department_Plant','Accept', N'INSERT INTO Department VALUES (''Test'',1)'),
('FK_Department_Plant','Reject', N'INSERT INTO Department VALUES (''Test'',999)'),
('CK_Timesheet_Hours','Accept', @ts + N'(5,''2026-12-01'',0)'),
('CK_Timesheet_Hours','Reject', @ts + N'(5,''2026-12-01'',-1)'),
('FK_Timesheet_Employee','Accept', @ts + N'(6,''2026-12-01'',8)'),
('FK_Timesheet_Employee','Reject', @ts + N'(999,''2026-12-01'',8)'),
('FK_LeaveRequest_Employee','Accept', @lr + N') VALUES (5,''Sick'',''2026-12-01'',''2026-12-01'')'),
('FK_LeaveRequest_Employee','Reject', @lr + N') VALUES (999,''Sick'',''2026-12-01'',''2026-12-01'')'),
('DF_LeaveRequest_Status','Accept', @lr + N') VALUES (5,''Sick'',''2026-12-01'',''2026-12-01'');
 IF NOT EXISTS (SELECT 1 FROM LeaveRequest WHERE LeaveID = SCOPE_IDENTITY()
 AND Status = ''Pending'') THROW 50001, ''Default not applied'', 1;'),
('DF_LeaveRequest_Status','Reject', @lr + N', Status) VALUES (5,''Sick'',''2026-12-01'',''2026-12-01'',NULL)'),
('DF_Timesheet_Overtime','Accept', @ts + N'(5,''2026-12-02'',8);
 IF NOT EXISTS (SELECT 1 FROM Timesheet WHERE TimesheetID = SCOPE_IDENTITY()
 AND OvertimeHours = 0) THROW 50002, ''Default not applied'', 1;'),
('DF_Timesheet_Overtime','Reject', N'INSERT INTO Timesheet VALUES (5,''2026-12-02'',8,NULL)'),
('CK_Review_Rating','Accept', @pr + N'(5,2,''2026-12-01'',5)'),
('CK_Review_Rating','Reject', @pr + N'(5,2,''2026-12-01'',6)'),
('FK_Review_Employee','Accept', @pr + N'(6,2,''2026-12-01'',1)'),
('FK_Review_Employee','Reject', @pr + N'(999,2,''2026-12-01'',3)'),
('FK_Review_Reviewer','Accept', @pr + N'(5,3,''2026-12-01'',3)'),
('FK_Review_Reviewer','Reject', @pr + N'(5,999,''2026-12-01'',3)');

DECLARE @i INT = 1, @n INT = (SELECT COUNT(*) FROM @t), @q NVARCHAR(1000);
WHILE @i <= @n
BEGIN
    SELECT @q = Query FROM @t WHERE TestNo = @i;
    BEGIN TRY
        BEGIN TRANSACTION;
        EXEC sp_executesql @q;
        ROLLBACK TRANSACTION;
        UPDATE @t SET Actual = 'Accept' WHERE TestNo = @i;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        UPDATE @t SET Actual = 'Reject', ErrorMessage = ERROR_MESSAGE()
        WHERE TestNo = @i;
    END CATCH;
    SET @i += 1;
END;

SELECT TestNo, ConstraintName, Expected, Actual,
       CASE WHEN Expected = Actual THEN 'PASS' ELSE 'FAIL' END AS Result,
       ErrorMessage
FROM @t ORDER BY TestNo;
GO
