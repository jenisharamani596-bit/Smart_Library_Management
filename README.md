# 📚 Smart Library Management System

**A MySQL project that manages books, authors, members, and borrowing transactions using CRUD operations, JOINs, subqueries, window functions, and `CASE` logic.**

---

## 📑 Table of Contents

1. [Overview](#-overview)
2. [Objectives](#-objectives)
3. [Key Features](#-key-features)
4. [Technologies Used](#️-technologies-used)
5. [Database Design](#-database-design)
6. [Project Workflow](#️-project-workflow)
7. [Getting Started](#-getting-started)
8. [Query Showcase](#-query-showcase)
9. [Table Details](#-table-details)
10. [Tasks Covered](#-tasks-covered)
11. [Sample Results](#-sample-results)
12. [Important Logic](#-important-logic)
13. [Project Structure](#-project-structure)
14. [Learning Outcomes](#-learning-outcomes)
15. [Future Improvements](#-future-improvements)
16. [Author](#-author)

---

## 📌 Overview

**Smart Library Management System** is a MySQL database project for a librarian. It stores authors, books, members, and transactions, tracks borrowing and returns, calculates late fines, and analyses book and member data.

## 🎯 Objectives

- Design a relational database with Primary and Foreign Keys.
- Manage books and members using CRUD operations.
- Track borrow dates, return dates, and fines.
- Analyse data using aggregates, subqueries, and window functions.
- Categorise members and books using `CASE`.

## ✨ Key Features

| Area | What the project does |
|---|---|
| 🗂️ Database design | Four related tables with keys and constraints |
| ✏️ CRUD | Borrow, return, and delete inactive members |
| 🔗 Joins | `INNER`, `LEFT`, `RIGHT`, and simulated `FULL OUTER JOIN` |
| 🔍 Subqueries | Most borrowed book and members who never borrowed |
| 📅 Date functions | `YEAR()`, `CURDATE()`, `DATEDIFF()`, `DATE_FORMAT()` |
| 🔤 String functions | `UPPER()`, `TRIM()`, `COALESCE()` for missing values |
| 📈 Window functions | Book ranking, cumulative count, and moving average |
| ⚡ Conditional logic | Membership status and book category |

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| MySQL 8.0+ | Relational database management |
| SQL | Creating, retrieving, and analysing data |
| VS Code | Writing the SQL script |
| MySQL Command Line | Running the script |
| Git & GitHub | Version control and project hosting |

## 🧩 Database Design

| Table | Description |
|---|---|
| `Authors` | Author names and emails |
| `Books` | Book details, price, and available copies |
| `Members` | Member details and membership dates |
| `Transactions` | Borrow dates, return dates, and fines |

```mermaid
erDiagram
    AUTHORS ||--o{ BOOKS : writes
    MEMBERS ||--o{ TRANSACTIONS : makes
    BOOKS ||--o{ TRANSACTIONS : appears_in

    AUTHORS {
        int author_id PK
        varchar name
        varchar email
    }
    BOOKS {
        int book_id PK
        varchar title
        int author_id FK
        varchar category
        varchar isbn
        date published_date
        decimal price
        int available_copies
    }
    MEMBERS {
        int member_id PK
        varchar name
        varchar email
        varchar phone_number
        date membership_date
    }
    TRANSACTIONS {
        int transaction_id PK
        int member_id FK
        int book_id FK
        date borrow_date
        date return_date
        decimal fine_amount
    }
```

## ⚙️ Project Workflow

```mermaid
flowchart TD
    A([🚀 Start]) --> B[Create smart_library Database]
    B --> C[Create Tables]
    C --> D[Insert Sample Records]
    D --> E[CRUD Operations]
    E --> F[Filtering, Sorting and Aggregates]
    F --> G[Joins and Subqueries]
    G --> H[Date and String Functions]
    H --> I[Window Functions]
    I --> J[CASE Expressions]
    J --> K([📊 Analyse Results])
```

## 🚀 Getting Started

1. Open MySQL Command Line Client and enter your password.
2. Run the script with the `source` command:

```sql
source D:/Smart_Library_Management/library_management.sql
```

> Change the path to the folder where the file is saved.

> **Note:** The script drops and recreates the `smart_library` database each time it runs.

### Verify the Setup

```sql
USE smart_library;
SHOW TABLES;
```

### Fine Rule

The first 14 days are free. After that, the fine is Rs. 5 per day. This rate is an assumption made for this project.

## 🔍 Query Showcase

### 1. Most Borrowed Book

```sql
SELECT b.book_id, b.title, COUNT(*) AS times_borrowed
FROM Books b JOIN Transactions t ON b.book_id = t.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC LIMIT 1;
```

### 2. Rank Books by Borrow Count

```sql
SELECT b.title, COUNT(t.transaction_id) AS times_borrowed,
       RANK() OVER (ORDER BY COUNT(t.transaction_id) DESC) AS book_rank
FROM Books b LEFT JOIN Transactions t ON b.book_id = t.book_id
GROUP BY b.book_id, b.title;
```

### 3. Categorise Books

```sql
SELECT title,
       CASE WHEN YEAR(published_date) > 2020 THEN 'New Arrival'
            WHEN YEAR(published_date) < 2000 THEN 'Classic'
            ELSE 'Regular'
       END AS book_category
FROM Books;
```

## 📋 Table Details

| Table | Column | Constraint / Purpose |
|---|---|---|
| Authors | `author_id` | Primary Key, auto increment |
| Authors | `name`, `email` | Name is required, email is optional |
| Books | `book_id` | Primary Key, auto increment |
| Books | `author_id` | Foreign Key to `Authors` |
| Books | `isbn` | Unique |
| Books | `available_copies` | Cannot be negative |
| Members | `member_id` | Primary Key, auto increment |
| Members | `membership_date` | Required |
| Transactions | `member_id` | Foreign Key to `Members`, `ON DELETE CASCADE` |
| Transactions | `book_id` | Foreign Key to `Books` |
| Transactions | `return_date` | `NULL` until the book is returned |

## 📝 Tasks Covered

| No. | Task | What is done |
|---|---|---|
| 1 | CRUD | Insert records, borrow and return books, delete inactive members |
| 2 | `WHERE`, `HAVING`, `LIMIT` | Recent books, top 5 costly books, older members |
| 3 | `AND`, `OR`, `NOT` | Science books under 500, unavailable books |
| 4 | `ORDER BY`, `GROUP BY` | Sorted titles, books borrowed per member |
| 5 | Aggregates | Category totals, average price, total fines |
| 6 | Keys | Books with authors, members with transactions |
| 7 | Joins | Inner, left, right, and full outer join |
| 8 | Subqueries | Most borrowed book, members who never borrowed |
| 9 | Date functions | Publication year, late fine, date formatting |
| 10 | String functions | Uppercase titles, trimmed names, missing emails |
| 11 | Window functions | Ranking, cumulative count, moving average |
| 12 | `CASE` | Active or Inactive members, book categories |

## 📊 Sample Results

| Result | Value |
|---|---|
| Average book price | 437.13 |
| Most borrowed book | A Brief History of Time (3 times) |
| Book never borrowed | Unstoppable Us |
| Member who never borrowed | New Member |
| New Arrival book | Unstoppable Us |

> All query results are available in `output.txt`.

## 🧠 Important Logic

- **Borrowing:** a transaction is added and `available_copies` goes down by 1.
- **Returning:** the return date and fine are saved and `available_copies` goes up by 1.
- **Inactive members:** members older than one year with no borrowing in the last year are deleted.
- **Full outer join:** MySQL does not support it, so `LEFT JOIN`, `UNION`, and `RIGHT JOIN` are used.
- **Sample dates:** transaction dates are relative to `CURDATE()`, so date results change with the day of running.

## 📁 Project Structure

```text
Smart_Library_Management/
│
├── library_management.sql   # Main SQL script
├── output.txt               # Query results
└── README.md                # Project documentation
```

## 🎓 Learning Outcomes

- Designing related tables with keys and constraints.
- Using transactions for borrowing and returning books.
- Writing JOINs and subqueries.
- Using date, string, and window functions.
- Applying conditional logic with `CASE`.

## 🔮 Future Improvements

- [ ] Add triggers to update available copies automatically
- [ ] Create views and stored procedures
- [ ] Connect the database with a Python dashboard

## 👩‍💻 Author

**Jenisha Ramani**

BCA Student | Aspiring Data Analyst

---

⭐ If you find this project useful, consider giving the repository a star.
