# Group 3 — Library Management System

## Project resources

- [Read the project PDF](<./project-report-assets/Project%20Title_%20Library%20Management%20System%20(1).pdf>)
- [Open the SQL folder](./sql/)
  - [Schema](./sql/schema.sql)
  - [Sample data](./sql/data.sql)
  - [Queries](./sql/queries.sql)
- [Project report images](./project/frontend/public/assets/project-report/)
- [Demonstration screenshots](./project/frontend/public/assets/demonstration/)
- [All image assets](./project/frontend/public/assets/)

## Group information

| Item | Details |
|---|---|
| Course and section | [DataBase Management System] |
| Instructor | [MD Al Amin] |
| Submission date | [10th December, 2026] |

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

![ER diagram](<./project/frontend/public/assets/project-report/er-diagram.jpeg>)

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

![Relational schema](<./project/frontend/public/assets/project-report/relational-schema.png>)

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
sql/
├── schema.sql
├── data.sql
└── queries.sql

project-report-assets/
└── Project Title_ Library Management System (1).pdf

project/
├── backup.sql
├── docker-compose.yml
├── backend/
│   ├── main.py
│   └── requirements.txt
└── frontend/
    ├── public/
    │   └── assets/
    │       ├── project-report/
    │       │   ├── er-diagram.jpeg
    │       │   └── relational-schema.png
    │       ├── demonstration/
    │       │   ├── home-page.jpeg
    │       │   ├── book-catalogue.jpeg
    │       │   └── member-profile.jpeg
    │       ├── university-logo.png
    │       ├── library-background.jpg
    │       ├── favicon.svg
    │       ├── icons.svg
    │       ├── react-logo.svg
    │       └── vite-logo.svg
    ├── package.json
    └── src/
```

### Run the database using the SQL files only

Prerequisites: MySQL Server 8.4 must be installed and running, and the MySQL command-line client (`mysql`) must be available in your terminal. This runs the database without starting the web application or backend.

Open a terminal in the repository root and run the scripts in this order:

```sh
mysql -u root -p < sql/schema.sql
mysql -u root -p < sql/data.sql
mysql -u root -p < sql/queries.sql
```

Enter your MySQL password when prompted. `sql/schema.sql` creates and selects the `library_management` database and its tables and views. `sql/data.sql` inserts the sample records and commits them; run it once on a new database, since rerunning it causes duplicate-key errors. `sql/queries.sql` contains the application queries and reports. Its borrow/return/delete demonstration is rolled back so it does not retain test changes.

The schema uses `CREATE TABLE IF NOT EXISTS` and does not clear existing tables. If you only want to inspect or rerun the queries after setup, run `mysql -u root -p < sql/queries.sql`. Avoid `project/backup.sql` for normal setup: it contains destructive `DROP TABLE` statements.

### Run the full project with Docker

Prerequisites: Docker Desktop with Docker Compose enabled.

1. Open a terminal in the `project` folder.
2. Build and start the services:

   ```sh
   docker compose up --build -d
   ```

3. Initialize the schema and sample data inside the MySQL container:

   ```sh
   docker compose exec -T mysql mysql -uroot -proot123 < ../sql/schema.sql
   docker compose exec -T mysql mysql -uroot -proot123 < ../sql/data.sql
   ```

   Run `data.sql` only once on an empty database. The scripts provide 15 publishers, authors, books, members, and book-author links, plus 30 physical copies and 15 sample loans.

4. Visit:
   - Web application: <http://localhost:8081>
   - FastAPI documentation: <http://localhost:8000/docs>
   - MySQL host port: `127.0.0.1:3307`

Stop the services with `docker compose down`. The named MySQL volume keeps database data between restarts. `docker compose down -v` removes that volume and its data.

**Demo login:** [Enter verified sample member ID and password, or describe how to create a demo account.]



## Views, indexes, and transactions

- **`BOOK_AVAILABILITY`:** Provides book ISBN, title, and available-copy count.
- **`USER_BORROWED_BOOKS`:** Provides loan information and a calculated `LATE_FEE`. In the current view, an active loan accrues 20 per overdue day, while a returned loan shows 0. [Confirm currency and whether returned overdue loans should retain a fine.]
- **Indexes:** Primary-key, unique, and foreign-key definitions are present in the SQL schema. [Document any additional standalone indexes and their purpose.]
- **Transactions:** The API commits borrow/return updates and rolls them back when an operation fails. [Add the SQL transaction demonstration required for your presentation, if separate.]

## Project screenshots

### Home page

![Library management system home page](<./project/frontend/public/assets/demonstration/home-page.jpeg>)

### Book catalogue

![Library book catalogue page](<./project/frontend/public/assets/demonstration/book-catalogue.jpeg>)

### Member profile and borrowed books

![Member profile and borrowed books page](<./project/frontend/public/assets/demonstration/member-profile.jpeg>)

