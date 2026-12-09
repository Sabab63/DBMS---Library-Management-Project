# Group 3 — Library Management System

> **Before submitting:** Replace the bracketed fields with confirmed project details. Add your own screenshots, query outputs, and report links where indicated.

## Group information

| Item | Details |
|---|---|
| Course and section | [DataBase Management System] |
| Instructor | [MD Al Amin] |
| Submission date | [Enter date] |

### Group members

| Student name | Student ID |
|---|---:|
| Shikdar Sabab Al Ahsan | 2024394 |
| Ayan Das | 2024297 |
| Tanvir Ahmed | 2025274 |

### Individual contributions

| Student name | Work completed |
|---|---|
| Tanvir Ahmed | Handled project files and report-related file organization. |
| Ayan Das | Maintained and updated the project README documentation. |
| Shikdar Sabab Al Ahsan | Implemented the project stack and application functionality. |

## Introduction

The Library Management System is a relational database project for organizing library books and supporting lending activities. It records authors, publishers, book titles, physical copies, members, and borrowing transactions. A web application provides a user interface for browsing books, signing in, borrowing available copies, returning books, and viewing borrowing information.

### Objectives

- Organize catalogue, publisher, author, member, copy, and loan data in MySQL.
- Track the availability of individual copies.
- Record borrow and return dates.
- Support member borrowing histories and overdue-loan information.
- Demonstrate relational database concepts, SQL queries, views, indexes, and transactions.

## Functional requirements

The database and application are intended to support:

1. Storing book title, ISBN, genre/category, publication year, and publisher.
2. Maintaining author, publisher, and member records.
3. Tracking individual physical copies.
4. Recording book loans, due dates, and returns.
5. Showing available copies and books currently borrowed by a member.
6. Calculating late fees for overdue active loans.
7. Showing member-wise borrowing histories.
8. Identifying frequently borrowed books.

**Implementation status / limitations:** [Note any requested requirements not yet implemented or demonstrated.]

## Database design

### ER diagram

![ER diagram](<./project-report-assets/ER%20Diagram.jpeg>)

### Relational schema

| Table | Primary key | Foreign-key relationship and purpose |
|---|---|---|
| `PUBLISHER` | `PUBLISHER_ID` | Publisher details |
| `AUTHOR` | `AUTHOR_ID` | Author details |
| `BOOKS` | `ISBN` | `PUBLISHER_ID` references `PUBLISHER`; catalogue details |
| `BOOK_AUTHOR` | (`ISBN`, `Author_ID`) | Junction table linking books and authors |
| `BOOKS_STOCK` | `BOOK_ID` | `ISBN` references `BOOKS`; each row represents a physical copy |
| `USERS` | `USER_ID` | Library member details |
| `Transaction` | `Transaction_ID` | `BOOK_ID` references `BOOKS_STOCK`; `USER_ID` references `USERS`; loan dates and return date |

![Relational schema](<./project-report-assets/Relational%20Schema.png>)

### Primary keys and foreign keys

Primary keys uniquely identify records: for example, `ISBN` identifies a book title and `BOOK_ID` identifies a physical copy. `BOOK_AUTHOR` has a composite key (`ISBN`, `Author_ID`) to identify each book-author pairing. Foreign keys connect related records and help prevent transactions from referencing a nonexistent member or copy.

### Normalization through 3NF

- **1NF:** Each column stores a value, and repeated author-book associations are stored as individual `BOOK_AUTHOR` rows.
- **2NF:** The non-key data in the junction relation depends on its complete composite key; the other listed relations use single-column primary keys.
- **3NF:** Entity details are kept with their respective entities—for example, publisher details are in `PUBLISHER`, while books refer to the publisher by key.

**Normalization notes for the final schema:** [Add any exceptions or changes made during implementation.]

## Implementation

### Technology stack

- MySQL 8.4
- Python and FastAPI backend
- React, Vite, and React Router frontend
- Docker Compose for local services

### Project files

```text
project-report-assets/
├── ER Diagram.jpeg
├── Relational Schema.png
└── Project Title_ Library Management System (1).pdf

project/
├── schema.sql
├── data.sql
├── queries.sql
├── backup.sql
├── docker-compose.yml
├── backend/
│   ├── main.py
│   └── requirements.txt
└── frontend/
    ├── package.json
    └── src/
```

### Run the project

Prerequisites: Docker Desktop with Docker Compose enabled.

1. Open a terminal in the `project` folder.
2. Build and start the services:

   ```sh
   docker compose up --build -d
   ```

3. Create the schema and add the sample data. These scripts do not drop or replace existing tables. The schema uses `IF NOT EXISTS`; the seed uses regular `INSERT` statements, so run `data.sql` only once on an empty schema. Re-running it reports duplicate primary keys rather than overwriting existing records.

   ```cmd
   docker compose exec -T mysql mysql -uroot -proot123 < schema.sql
   docker compose exec -T mysql mysql -uroot -proot123 < data.sql
   ```

   In PowerShell, run these commands through Command Prompt:

   ```powershell
   cmd /c "docker compose exec -T mysql mysql -uroot -proot123 < schema.sql"
   cmd /c "docker compose exec -T mysql mysql -uroot -proot123 < data.sql"
   ```

   The scripts create 15 publishers, authors, books, members, and book-author links, plus 30 physical copies and 15 sample loans. The existing `backup.sql` is a destructive dump containing `DROP TABLE`; use it only if you intend to recreate the database. Run `queries.sql` to try the example reports.

4. Visit:
   - Web application: <http://localhost:8081>
   - FastAPI documentation: <http://localhost:8000/docs>
   - MySQL host port: `127.0.0.1:3307`

Stop the services with `docker compose down`. The named MySQL volume keeps database data between restarts. `docker compose down -v` removes that volume and its data.

**Demo login:** [Enter verified sample member ID and password, or describe how to create a demo account.]

> The credentials and authentication configuration in the source are for local development only. Replace them with secure configuration before deploying or sharing a public instance.

## Views, indexes, and transactions

- **`BOOK_AVAILABILITY`:** Provides book ISBN, title, and available-copy count.
- **`USER_BORROWED_BOOKS`:** Provides loan information and a calculated `LATE_FEE`. In the current view, an active loan accrues 20 per overdue day, while a returned loan shows 0. [Confirm currency and whether returned overdue loans should retain a fine.]
- **Indexes:** Primary-key, unique, and foreign-key definitions are present in the SQL schema. [Document any additional standalone indexes and their purpose.]
- **Transactions:** The API commits borrow/return updates and rolls them back when an operation fails. [Add the SQL transaction demonstration required for your presentation, if separate.]

## Example SQL queries

Run these in MySQL after importing `schema.sql` and `data.sql`, or use the complete set of examples in `project/queries.sql`.

### Available copies

```sql
SELECT ISBN, TITLE, AVAILABLE_COPIES
FROM BOOK_AVAILABILITY
ORDER BY TITLE;
```

### Current loans and late fees for a member

```sql
SELECT USER_ID, Transaction_ID, BOOK_ID, Borrowed_Date,
       Return_by_date, Return_date, LATE_FEE
FROM USER_BORROWED_BOOKS
WHERE USER_ID = 2024394
  AND Return_date IS NULL;
```

`2024394` is a sample member ID in the dump. Replace it with a different `USER_ID` to query another member.

### Most frequently borrowed books

```sql
SELECT B.ISBN, B.Title, COUNT(T.Transaction_ID) AS borrow_count
FROM BOOKS AS B
JOIN BOOKS_STOCK AS BS ON BS.ISBN = B.ISBN
JOIN `Transaction` AS T ON T.BOOK_ID = BS.BOOK_ID
GROUP BY B.ISBN, B.Title
ORDER BY borrow_count DESC, B.Title;
```

### Borrowing history for a member

```sql
SELECT U.USER_ID, U.First_Name, U.Last_Name, B.Title,
       T.Borrowed_Date, T.Return_by_date, T.Return_date
FROM USERS AS U
JOIN `Transaction` AS T ON T.USER_ID = U.USER_ID
JOIN BOOKS_STOCK AS BS ON BS.BOOK_ID = T.BOOK_ID
JOIN BOOKS AS B ON B.ISBN = BS.ISBN
WHERE U.USER_ID = 2024394
ORDER BY T.Borrowed_Date DESC;
```

### Overdue active loans

```sql
SELECT USER_ID, Transaction_ID, BOOK_ID, Return_by_date, LATE_FEE
FROM USER_BORROWED_BOOKS
WHERE Return_date IS NULL
  AND Return_by_date < CURDATE()
ORDER BY Return_by_date;
```

## Query outputs and screenshots

Add real outputs from your database run and screenshots from your demonstration. The exact results depend on the imported data and the date the queries are run.

| Operation | Output or screenshot |
|---|---|
| Book availability | [Paste output or add screenshot] |
| Member current loans and late fees | [Paste output or add screenshot] |
| Most frequently borrowed books | [Paste output or add screenshot] |
| Member borrowing history | [Paste output or add screenshot] |
| Borrowing and returning a copy | [Paste output or add screenshot] |
| View, index, or transaction demonstration | [Paste output or add screenshot] |

## Project report checklist

- [ ] Project title and group information
- [ ] Introduction, overview, and objectives
- [ ] Functional requirements
- [ ] ER diagram
- [ ] Relational schema
- [ ] Primary-key and foreign-key explanation
- [ ] Normalization up to 3NF
- [ ] Database implementation details
- [ ] SQL queries with verified outputs
- [ ] Views, indexes, and transactions
- [ ] Screenshots of important database operations
- [ ] Conclusion

## Conclusion

[Summarize what the group implemented, how it meets the project objectives, any limitations, and possible future improvements.]
