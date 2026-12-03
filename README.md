# Library Management System

A relational Library Management System developed using **MySQL** to manage books, users, book issuing, returns, and borrowing history.

## Project Overview

This project uses a relational database to maintain library records and manage book transactions efficiently. It helps track book availability, record borrowing details, and maintain transaction history.

## Features

- Manage book records and user details.
- Issue books to registered users.
- Return previously issued books.
- Automatically update available book copies.
- Calculate book due dates (14 days from issue date).
- Track issued and returned transactions.
- View book availability and borrowing history.
- Validate records using constraints and foreign keys.

## Database Structure

The database contains three main tables:

| Table | Description |
|---|---|
| Books | Stores book details and copy availability |
| Users | Stores registered user information |
| Transactions | Stores book issue and return records |

### Relationships

- One book can have multiple transaction records.
- One user can have multiple transaction records.
- Transactions contains foreign keys referencing Books and Users.

## Technologies Used

- **Database:** MySQL
- **Tool:** MySQL Workbench
- **Language:** SQL

## SQL Concepts Implemented

- Database and table creation
- Primary keys and foreign keys
- NOT NULL, UNIQUE and CHECK constraints
- Indexes
- INSERT, UPDATE and SELECT queries
- Stored procedures
- Transactions and rollback handling
- Views
- JOIN operations
- Date functions

## Stored Procedures

- `IssueBook(book_id, user_id)` – Issues a book, checks availability, creates a transaction, and reduces available copies.
- `ReturnBook(transaction_id)` – Records a return and increases available copies.

## Database Views

- `Book_Availability` – Displays total, available, and issued copies.
- `Borrowing_History` – Displays borrowing details, user and book information, and overdue days.

## ER Diagram

![Library Management ER Diagram](Library_Management_ER_Diagram.drawio.png)

## Project Files

| File | Description |
|---|---|
| `01_Library_Management_Main.sql` | Main database creation and implementation script |
| `02_Issue_Return_Testing.mysql-notebook` | Issue and return testing |
| `03_SQL_Query_Testing.mysql-notebook` | SQL query testing |
| `04_Borrowing_History_Testing.mysql-notebook` | Borrowing history testing |
| `05_database_verification.mysql-notebook` | Database verification |
| `06_Foreign_Key_Verification.mysql-notebook` | Foreign key verification |
| `Library_Management_ER_Diagram.drawio.png` | ER diagram |

## How to Run

1. Install MySQL Server and MySQL Workbench.
2. Open MySQL Workbench and connect to your database server.
3. Open `01_Library_Management_Main.sql`.
4. Execute the script.
5. The database `LibraryManagement_Final` will be created.
6. Verify the tables, stored procedures, and views.
7. Use the testing notebooks for additional verification.

## Author

**Abirami V.**

BE Computer Science and Engineering

---

*This project was developed as a database management project using MySQL.*
