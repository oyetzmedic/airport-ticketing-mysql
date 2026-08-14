# Airport Ticketing System, MySQL 8 Port

[![MySQL 8 integration](https://github.com/oyetzmedic/airport-ticketing-mysql/actions/workflows/mysql.yml/badge.svg)](https://github.com/oyetzmedic/airport-ticketing-mysql/actions/workflows/mysql.yml)

A MySQL 8 port of the Airport Ticketing System originally implemented in
Microsoft SQL Server / T-SQL in
[Database-Architecture-SQL](https://github.com/oyetzmedic/Database-Architecture-SQL).

The purpose of this repository is to show that I can move a relational design
between SQL dialects while preserving the underlying business rules and then
prove the port against a real MySQL 8 service in CI.

## What was ported

- 9 relational tables
- primary and foreign-key relationships
- auto-increment employee identity
- 3 stored procedures
- the "booking date must not be in the past" business rule
- sample data
- positive verification queries
- a negative verification that must fail when the date rule is violated

## Files

```text
airport-ticketing-mysql/
├── .github/workflows/mysql.yml
├── schema.sql
├── procedures.sql
├── sample_data.sql
├── verify.sql
├── verify_negative.sql
└── README.md
```

## The main dialect differences I encountered

| SQL Server / T-SQL | MySQL 8 | What changed |
|---|---|---|
| `CREATE SCHEMA TicketSystem` plus database | MySQL database `ticketsystem` | MySQL commonly uses database/schema as the namespace, so the extra two-level namespace was flattened |
| `IDENTITY(1,1)` | `AUTO_INCREMENT` | Employee primary-key generation |
| `NVARCHAR` | `VARCHAR` with `utf8mb4` database encoding | Unicode is handled at the database character-set level |
| `GETDATE()` | `CURDATE()` / `NOW()` | Current date/time functions |
| `'%' + @LastName + '%'` | `CONCAT('%', p_last_name, '%')` | String concatenation |
| `@Parameter` | `IN p_parameter TYPE` | Stored-procedure parameter syntax |
| `EXEC procedure` | `CALL procedure` | Procedure invocation |
| `GO` batches | removed | `GO` is a SQL Server client batch separator, not MySQL SQL |
| procedure bodies | `DELIMITER $$ ... $$` | Prevents internal semicolons ending `CREATE PROCEDURE` early |
| `CHECK (... GETDATE() ...)` | `BEFORE INSERT/UPDATE` triggers with `SIGNAL` | MySQL 8 does not allow non-deterministic current-date functions in a CHECK expression |

## The one porting issue worth discussing

The original T-SQL reservation table used a dynamic check similar to:

```sql
CHECK (BookingDate >= CAST(GETDATE() AS DATE))
```

A direct MySQL translation using `CURDATE()` inside the `CHECK` is rejected
because current-date functions are non-deterministic in that context.

I therefore moved the same business rule into two triggers:

```sql
BEFORE INSERT ON Reservations
BEFORE UPDATE ON Reservations
```

If `BookingDate < CURDATE()`, the trigger executes:

```sql
SIGNAL SQLSTATE '45000'
```

`verify_negative.sql` intentionally inserts yesterday's date. CI passes only
when MySQL rejects that insert, so the repository proves the rule is still
enforced after the dialect change.

## Stored procedures ported

### `SearchPassengersByLastName`

Searches passengers by a partial surname match and returns ticket issue date
and time.

### `GetBusinessClassPassengersWithReservationToday`

Returns business-class passengers whose reservation was made today.

### `InsertIntoNewEmployee`

Inserts an employee and returns `LAST_INSERT_ID()` as the generated employee ID.

## Run locally with Docker

Start MySQL 8:

```bash
docker run --name airport-mysql \
  -e MYSQL_ROOT_PASSWORD=root \
  -p 3306:3306 \
  -d mysql:8.0
```

Wait until MySQL is ready, then load the project with a local MySQL client:

```bash
mysql -h 127.0.0.1 -u root -proot < schema.sql
mysql -h 127.0.0.1 -u root -proot < procedures.sql
mysql -h 127.0.0.1 -u root -proot < sample_data.sql
mysql -h 127.0.0.1 -u root -proot < verify.sql
```

The negative verification is expected to fail:

```bash
mysql -h 127.0.0.1 -u root -proot < verify_negative.sql
```

A failure containing `BookingDate must be today or later` means the trigger is
working.

## CI proof

The GitHub Actions workflow starts a real `mysql:8.0` service container on each
push. It then:

1. loads `schema.sql`
2. creates the procedures
3. loads sample data
4. runs the positive verification queries
5. runs `verify_negative.sql` and requires that command to fail

This is why "ported to MySQL" is a testable repository claim rather than a
README-only statement.

## Scope and security note

The original coursework also demonstrated SQL Server RBAC. This port focuses on
schema and procedural-dialect portability rather than reproducing database-user
administration.

The original coursework stored a `Password` field directly in the employee
table. It is preserved here to keep the schema recognisable as a port, but a
production system should store a salted password hash through a proper
authentication layer rather than plaintext credentials.
