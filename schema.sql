-- Airport Ticketing System - MySQL 8.0 port
-- Original: T-SQL (SQL Server), github.com/oyetzmedic/Database-Architecture-SQL
DROP DATABASE IF EXISTS ticketsystem;
CREATE DATABASE ticketsystem CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE ticketsystem;

CREATE TABLE Roles (
    RoleID   INT PRIMARY KEY,
    RoleName VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Employees (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,      -- T-SQL: IDENTITY(1,1)
    Username   VARCHAR(50) UNIQUE NOT NULL,         -- T-SQL: NVARCHAR (utf8mb4 covers Unicode)
    `Password` VARCHAR(100) NOT NULL,
    FirstName  VARCHAR(50) NOT NULL,
    LastName   VARCHAR(50) NOT NULL,
    Email      VARCHAR(100) UNIQUE NOT NULL,
    RoleID     INT,
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
);

CREATE TABLE Passengers (
    PassengerID INT PRIMARY KEY,
    PNR         VARCHAR(50) UNIQUE NOT NULL,
    Email       VARCHAR(100) UNIQUE NOT NULL,
    FirstName   VARCHAR(50) NOT NULL,
    LastName    VARCHAR(50) NOT NULL,
    DoB         DATE NOT NULL,
    MealPreference VARCHAR(20),
    EmergencyContactNumber VARCHAR(15)
);

CREATE TABLE Flights (
    FlightID      INT PRIMARY KEY,
    FlightNumber  VARCHAR(20) UNIQUE NOT NULL,
    DepartureTime DATETIME NOT NULL,
    ArrivalTime   DATETIME NOT NULL,
    Origin        VARCHAR(100) NOT NULL,
    Destination   VARCHAR(100) NOT NULL
);

-- T-SQL original had:
--   BookingDate DATE NOT NULL CHECK (BookingDate >= CAST(GETDATE() AS DATE))
-- MySQL 8 rejects non-deterministic functions (CURDATE/NOW) inside CHECK
-- constraints (error 3814), so the rule is enforced with the two BEFORE
-- triggers defined at the end of this file.
CREATE TABLE Reservations (
    ReservationID INT PRIMARY KEY,
    PNR           VARCHAR(50) UNIQUE NOT NULL,
    PassengerID   INT,
    FlightID      INT,
    BookingStatus VARCHAR(20) NOT NULL,
    BookingDate   DATE NOT NULL,
    FOREIGN KEY (PassengerID) REFERENCES Passengers(PassengerID),
    FOREIGN KEY (FlightID)    REFERENCES Flights(FlightID)
);

CREATE TABLE Tickets (
    TicketID       INT PRIMARY KEY,
    ReservationID  INT,
    IssueDate      DATE NOT NULL,
    IssueTime      TIME NOT NULL,
    Fare           DECIMAL(10,2) NOT NULL,
    SeatNumber     VARCHAR(10),
    Class          VARCHAR(20) NOT NULL,
    BoardingNumber VARCHAR(50) UNIQUE NOT NULL,
    IssuedByEmployeeID INT,
    FOREIGN KEY (ReservationID)      REFERENCES Reservations(ReservationID),
    FOREIGN KEY (IssuedByEmployeeID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE AdditionalServices (
    ServiceID   INT PRIMARY KEY,
    ServiceName VARCHAR(50) NOT NULL,
    ServiceFee  DECIMAL(10,2) NOT NULL
);

CREATE TABLE Fares (
    FareID    INT PRIMARY KEY,
    TicketID  INT,
    ServiceID INT,
    Quantity  INT NOT NULL,
    TotalFee  DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (TicketID)  REFERENCES Tickets(TicketID),
    FOREIGN KEY (ServiceID) REFERENCES AdditionalServices(ServiceID)
);

CREATE TABLE Baggage (
    BaggageID INT PRIMARY KEY,
    TicketID  INT,
    Weight    DECIMAL(5,2) NOT NULL,
    Status    VARCHAR(20) NOT NULL,
    Fee       DECIMAL(10,2),
    FOREIGN KEY (TicketID) REFERENCES Tickets(TicketID)
);

DELIMITER $$
CREATE TRIGGER trg_reservations_bookingdate_ins
BEFORE INSERT ON Reservations FOR EACH ROW
BEGIN
    IF NEW.BookingDate < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BookingDate must be today or later';
    END IF;
END$$
CREATE TRIGGER trg_reservations_bookingdate_upd
BEFORE UPDATE ON Reservations FOR EACH ROW
BEGIN
    IF NEW.BookingDate < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BookingDate must be today or later';
    END IF;
END$$
DELIMITER ;
