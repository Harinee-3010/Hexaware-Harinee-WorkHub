IF DB_ID('AirlineDB') IS NULL CREATE DATABASE AirlineDB;
GO
USE AirlineDB;
GO
DROP TABLE IF EXISTS bookings, seats;
CREATE TABLE seats (
    flight_no VARCHAR(6), seat_no VARCHAR(4),
    status    VARCHAR(10) NOT NULL,
    PRIMARY KEY (flight_no, seat_no));
CREATE TABLE bookings (
    booking_id INT IDENTITY PRIMARY KEY,
    flight_no  VARCHAR(6), seat_no VARCHAR(4),
    passenger  VARCHAR(30), fare DECIMAL(10,2),
    FOREIGN KEY (flight_no, seat_no) REFERENCES seats(flight_no, seat_no));
INSERT INTO seats VALUES
('AI101','1A','Booked'),('AI101','1B','Booked'),('AI101','1C','Booked'),('AI101','1D','Booked'),
('AI101','12A','Available'),('AI101','12B','Available'),
('AI202','1A','Booked'),('AI202','1B','Booked'),('AI202','1C','Booked');
INSERT INTO bookings (flight_no, seat_no, passenger, fare) VALUES
('AI101','1A','Arun',8000),('AI101','1B','Priya',6000),('AI101','1C','Rahul',6000),
('AI101','1D','Sneha',4000),('AI202','1A','Divya',9000),('AI202','1B','Vikram',9000),
('AI202','1C','Meena',5000);
GO
CREATE OR ALTER PROCEDURE usp_book_seat
    @flight VARCHAR(6), @seat VARCHAR(4), @passenger VARCHAR(30), @fare DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        IF NOT EXISTS (SELECT 1 FROM seats WITH (UPDLOCK, HOLDLOCK)
                       WHERE flight_no = @flight AND seat_no = @seat
                         AND status = 'Available')
            THROW 50001, 'Seat is not available.', 1;
        INSERT INTO bookings (flight_no, seat_no, passenger, fare)
        VALUES (@flight, @seat, @passenger, @fare);
        UPDATE seats SET status = 'Booked'
        WHERE flight_no = @flight AND seat_no = @seat;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO
EXEC usp_book_seat 'AI101', '12B', 'Kiran', 5000;
GO
BEGIN TRY  EXEC usp_book_seat 'AI101', '12B', 'Ravi', 5000;  END TRY
BEGIN CATCH  SELECT ERROR_MESSAGE() AS error;  END CATCH;
SELECT * FROM bookings WHERE seat_no = '12B';
Output:
Kiran books AI101 12B
Ravi : Seat is not available.
One booking row for 12B (Kiran)

ranking_report.sql (run before the two-session test):
USE AirlineDB;
GO
-- Task 3: RANK and DENSE_RANK
SELECT flight_no, passenger, fare,
       RANK()       OVER (PARTITION BY flight_no ORDER BY fare DESC) AS rnk,
       DENSE_RANK() OVER (PARTITION BY flight_no ORDER BY fare DESC) AS dense_rnk
FROM bookings
ORDER BY flight_no, fare DESC, booking_id;

-- Task 4: CTE with running revenue per flight
WITH ranked AS (
    SELECT booking_id, flight_no, passenger, fare,
           RANK()       OVER (PARTITION BY flight_no ORDER BY fare DESC) AS rnk,
           DENSE_RANK() OVER (PARTITION BY flight_no ORDER BY fare DESC) AS dense_rnk
    FROM bookings)
SELECT flight_no, passenger, fare, rnk, dense_rnk,
       SUM(fare) OVER (PARTITION BY flight_no ORDER BY fare DESC, booking_id
                       ROWS UNBOUNDED PRECEDING) AS running_revenue
FROM ranked
ORDER BY flight_no, fare DESC, booking_id;
