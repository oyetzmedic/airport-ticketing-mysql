USE ticketsystem;
INSERT INTO Roles VALUES (1,'TicketingStaff'),(2,'TicketingSupervisor');
INSERT INTO Passengers VALUES
 (1,'PNR001','adaeze.okafor@example.com','Adaeze','Okafor','1988-03-14','Vegetarian','07000000001'),
 (2,'PNR002','james.brown@example.com','James','Brown','1975-11-02','Non-Vegetarian','07000000002');
INSERT INTO Flights VALUES
 (1,'BA1476','2026-09-01 09:00:00','2026-09-01 10:15:00','Manchester','London Heathrow'),
 (2,'EI3335','2026-09-02 14:30:00','2026-09-02 15:40:00','Manchester','Dublin');
INSERT INTO Reservations VALUES
 (1,'PNR001',1,1,'Confirmed',CURDATE()),
 (2,'PNR002',2,2,'Confirmed',CURDATE());
INSERT INTO Tickets VALUES
 (1,1,CURDATE(),'09:30:00',450.00,'02A','Business','BN-001',NULL),
 (2,2,CURDATE(),'11:05:00',120.00,'17C','Economy','BN-002',NULL);
