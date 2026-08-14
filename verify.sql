USE ticketsystem;
CALL SearchPassengersByLastName('Brown');
CALL GetBusinessClassPassengersWithReservationToday();
CALL InsertIntoNewEmployee('testuser','placeholder','Test','User','test.user@example.com',2);
SELECT COUNT(*) AS employee_count FROM Employees;
