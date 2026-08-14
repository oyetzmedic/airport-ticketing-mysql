-- Three procedures ported from T-SQL. Dialect notes in README.md.
USE ticketsystem;

DELIMITER $$

-- T-SQL: @LastName param, LIKE '%' + @LastName + '%'
CREATE PROCEDURE SearchPassengersByLastName(IN p_last_name VARCHAR(50))
BEGIN
    SELECT p.PNR, p.FirstName, p.LastName, t.IssueDate, t.IssueTime
    FROM Passengers p
    JOIN Reservations r ON p.PassengerID = r.PassengerID
    JOIN Tickets t      ON r.ReservationID = t.ReservationID
    WHERE p.LastName LIKE CONCAT('%', p_last_name, '%')
    ORDER BY t.IssueDate DESC, t.IssueTime DESC;
END$$

-- T-SQL: CAST(GETDATE() AS DATE) -> CURDATE()
CREATE PROCEDURE GetBusinessClassPassengersWithReservationToday()
BEGIN
    SELECT p.PNR, p.FirstName, p.LastName, p.MealPreference
    FROM Passengers p
    JOIN Reservations r ON p.PassengerID = r.PassengerID
    JOIN Tickets t      ON r.ReservationID = t.ReservationID
    WHERE t.Class = 'Business' AND r.BookingDate = CURDATE();
END$$

-- T-SQL: EXEC + implicit identity; here LAST_INSERT_ID() returns the new key
CREATE PROCEDURE InsertIntoNewEmployee(
    IN p_username VARCHAR(50),  IN p_password VARCHAR(100),
    IN p_first    VARCHAR(50),  IN p_last     VARCHAR(50),
    IN p_email    VARCHAR(100), IN p_role     INT)
BEGIN
    INSERT INTO Employees (Username, `Password`, FirstName, LastName, Email, RoleID)
    VALUES (p_username, p_password, p_first, p_last, p_email, p_role);
    SELECT LAST_INSERT_ID() AS NewEmployeeID;
END$$

DELIMITER ;
