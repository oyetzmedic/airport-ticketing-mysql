-- Must FAIL: trigger enforces BookingDate >= today (ports the T-SQL CHECK).
USE ticketsystem;
INSERT INTO Reservations VALUES (99,'RSV099',1,1,'Pending',DATE_SUB(CURDATE(), INTERVAL 1 DAY));
