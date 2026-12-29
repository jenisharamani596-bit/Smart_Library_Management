DROP DATABASE IF EXISTS smart_library;
CREATE DATABASE smart_library;
USE smart_library;

-- Tables
CREATE TABLE Authors (
author_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100)
);

CREATE TABLE Books (
book_id INT AUTO_INCREMENT PRIMARY KEY,
title VARCHAR(150) NOT NULL,
author_id INT NOT NULL,
category VARCHAR(50),
isbn VARCHAR(20) UNIQUE,
published_date DATE,
price DECIMAL(8,2),
available_copies INT NOT NULL DEFAULT 0 CHECK (available_copies >= 0),
FOREIGN KEY (author_id) REFERENCES Authors(author_id)
);

CREATE TABLE Members (
member_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100),
phone_number VARCHAR(15),
membership_date DATE NOT NULL
);

CREATE TABLE Transactions (
transaction_id INT AUTO_INCREMENT PRIMARY KEY,
member_id INT NOT NULL,
book_id INT NOT NULL,
borrow_date DATE NOT NULL,
return_date DATE,
fine_amount DECIMAL(8,2) DEFAULT 0,
FOREIGN KEY (member_id) REFERENCES Members(member_id) ON DELETE CASCADE,
FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

INSERT INTO Authors (name, email) VALUES
('  R. K. Narayan ', 'rk@example.com'),
('Stephen Hawking', 'hawking@example.com'),
('Chetan Bhagat', NULL),
('Yuval Noah Harari', 'harari@example.com'),
('James Clear', 'james@example.com');

INSERT INTO Books (title, author_id, category, isbn, published_date, price, available_copies) VALUES
('Malgudi Days', 1, 'Fiction', 'ISBN001', '1943-01-01', 250, 4),
('A Brief History of Time', 2, 'Science', 'ISBN002', '1988-04-01', 450, 3),
('The Grand Design', 2, 'Science', 'ISBN003', '2010-09-07', 550, 0),
('Five Point Someone', 3, 'Fiction', 'ISBN004', '2004-05-01', 199, 5),
('Sapiens', 4, 'History', 'ISBN005', '2015-02-10', 600, 2),
('21 Lessons', 4, 'History', 'ISBN006', '2018-08-30', 499, 3),
('Atomic Habits', 5, 'Self Help', 'ISBN007', '2018-10-16', 550, 6),
('Unstoppable Us', 4, 'Science', 'ISBN008', '2022-10-18', 399, 2);

INSERT INTO Members (name, email, phone_number, membership_date) VALUES
('Aarav Patel', 'aarav@example.com', '9000000001', '2019-06-15'),
('Diya Shah', 'diya@example.com', '9000000002', '2021-03-10'),
('Kavya Mehta', NULL, '9000000003', '2023-07-22'),
('Rohan Joshi', 'rohan@example.com', '9000000004', '2024-01-05'),
('Old Member', 'old@example.com', '9000000005', '2018-02-01'),
('New Member', NULL, '9000000006', CURDATE());

INSERT INTO Transactions (member_id, book_id, borrow_date, return_date, fine_amount) VALUES
(1, 2, CURDATE() - INTERVAL 150 DAY, CURDATE() - INTERVAL 140 DAY, 0),
(1, 5, CURDATE() - INTERVAL 100 DAY, CURDATE() - INTERVAL 80 DAY, 30),
(1, 7, CURDATE() - INTERVAL 70 DAY, CURDATE() - INTERVAL 60 DAY, 0),
(1, 1, CURDATE() - INTERVAL 20 DAY, NULL, 0),
(2, 2, CURDATE() - INTERVAL 65 DAY, CURDATE() - INTERVAL 40 DAY, 55),
(2, 7, CURDATE() - INTERVAL 35 DAY, CURDATE() - INTERVAL 25 DAY, 0),
(3, 2, CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 30 DAY, 0),
(3, 3, CURDATE() - INTERVAL 10 DAY, NULL, 0),
(4, 4, CURDATE() - INTERVAL 300 DAY, CURDATE() - INTERVAL 290 DAY, 0);

-- QUESTION-1
-- CRUD OPERATION 
-- Borrow book
START TRANSACTION;
INSERT INTO Transactions (member_id, book_id, borrow_date) VALUES (4, 6, CURDATE());
UPDATE Books SET available_copies = available_copies - 1 WHERE book_id = 6 AND available_copies > 0;
COMMIT;

-- Return book
START TRANSACTION;
UPDATE Transactions
SET return_date = CURDATE(),
fine_amount = GREATEST(DATEDIFF(CURDATE(), borrow_date) - 14, 0) * 5
WHERE member_id = 1 AND book_id = 1 AND return_date IS NULL;
UPDATE Books SET available_copies = available_copies + 1 WHERE book_id = 1;
COMMIT;

-- Delete inactive members
DELETE FROM Members
WHERE membership_date < CURDATE() - INTERVAL 1 YEAR
AND member_id NOT IN (SELECT member_id FROM Transactions
WHERE borrow_date >= CURDATE() - INTERVAL 1 YEAR);

-- Available books
SELECT * FROM Books WHERE available_copies > 0;

-- QUESTION-2 
-- WHERE, HAVING, LIMIT
SELECT * FROM Books WHERE YEAR(published_date) > 2015;

SELECT * FROM Books ORDER BY price DESC LIMIT 5;

SELECT * FROM Members WHERE membership_date < '2022-01-01';

SELECT category, COUNT(*) AS total FROM Books GROUP BY category HAVING COUNT(*) > 1;

-- QUESTION-3
--  AND, OR, NOT
SELECT * FROM Books WHERE category = 'Science' AND price < 500;
SELECT * FROM Books WHERE NOT available_copies > 0;
SELECT * FROM Members
WHERE membership_date > '2020-12-31'
OR member_id IN (SELECT member_id FROM Transactions
GROUP BY member_id HAVING COUNT(*) > 3);

-- QUESTION-4
-- ORDER BY, GROUP BY
SELECT * FROM Books ORDER BY title;

SELECT m.member_id, m.name, COUNT(t.transaction_id) AS books_borrowed
FROM Members m LEFT JOIN Transactions t ON m.member_id = t.member_id
GROUP BY m.member_id, m.name;
SELECT category, COUNT(*) AS total_books FROM Books GROUP BY category;

-- QUESTION-5
-- Aggregates
SELECT category, COUNT(*) AS total_books FROM Books GROUP BY category;
SELECT ROUND(AVG(price), 2) AS average_price FROM Books;
SELECT b.book_id, b.title, COUNT(*) AS times_borrowed
FROM Books b JOIN Transactions t ON b.book_id = t.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC LIMIT 1;
SELECT SUM(fine_amount) AS total_fines FROM Transactions;

-- QUESTION-6
-- Keys
SELECT b.book_id, b.title, a.author_id, a.name AS author_name
FROM Books b INNER JOIN Authors a ON b.author_id = a.author_id;

SELECT m.member_id, m.name, t.transaction_id, t.book_id, t.borrow_date, t.return_date
FROM Members m INNER JOIN Transactions t ON m.member_id = t.member_id
ORDER BY m.member_id;

SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'smart_library' AND REFERENCED_TABLE_NAME IS NOT NULL;

-- QUESTION-7 
-- Joins

-- Inner join
SELECT b.title, a.name AS author_name
FROM Books b INNER JOIN Authors a ON b.author_id = a.author_id;

-- Left join
SELECT m.member_id, m.name, m.email, t.book_id, t.borrow_date
FROM Members m LEFT JOIN Transactions t ON m.member_id = t.member_id
WHERE t.transaction_id IS NOT NULL;

-- Right join
SELECT b.book_id, b.title
FROM Transactions t RIGHT JOIN Books b ON t.book_id = b.book_id
WHERE t.transaction_id IS NULL;

-- Full outer join
SELECT m.member_id, m.name
FROM Members m LEFT JOIN Transactions t ON m.member_id = t.member_id
WHERE t.transaction_id IS NULL
UNION
SELECT m.member_id, m.name
FROM Members m RIGHT JOIN Transactions t ON m.member_id = t.member_id
WHERE t.transaction_id IS NULL;

-- QUESTION 8
-- Subqueries
SELECT book_id, title FROM Books
WHERE book_id IN (SELECT book_id FROM Transactions WHERE member_id IN
(SELECT member_id FROM Members WHERE membership_date > '2022-12-31'));

SELECT book_id, title FROM Books
WHERE book_id IN (
SELECT book_id FROM Transactions
GROUP BY book_id
HAVING COUNT(*) = (SELECT MAX(cnt) FROM
(SELECT COUNT(*) AS cnt FROM Transactions GROUP BY book_id) AS counts)
);

SELECT member_id, name FROM Members
WHERE member_id NOT IN (SELECT member_id FROM Transactions);

-- QUESTION-9
-- Date functions
SELECT YEAR(published_date) AS publish_year, COUNT(*) AS total_books
FROM Books GROUP BY YEAR(published_date) ORDER BY publish_year;

SELECT transaction_id, member_id, book_id, borrow_date, return_date,
       DATEDIFF(COALESCE(return_date, CURDATE()), borrow_date) AS days_kept,
       GREATEST(DATEDIFF(COALESCE(return_date, CURDATE()), borrow_date) - 14, 0) * 5 AS late_fine
FROM Transactions;

SELECT transaction_id, DATE_FORMAT(borrow_date, '%d-%m-%Y') AS formatted_borrow_date
FROM Transactions;

-- QUESTION-10
-- String functions
SELECT book_id, UPPER(title) AS title_upper FROM Books;

SELECT author_id, TRIM(name) AS author_name FROM Authors;

SELECT member_id, name, COALESCE(email, 'Not Provided') AS email FROM Members;

SELECT author_id, TRIM(name) AS name, COALESCE(email, 'Not Provided') AS email FROM Authors;

-- QUESTION-11
-- Window functions
SELECT b.title, COUNT(t.transaction_id) AS times_borrowed,
RANK() OVER (ORDER BY COUNT(t.transaction_id) DESC) AS book_rank
FROM Books b LEFT JOIN Transactions t ON b.book_id = t.book_id
GROUP BY b.book_id, b.title;

-- Running total
SELECT member_id, borrow_date,
COUNT(*) OVER (PARTITION BY member_id ORDER BY borrow_date, transaction_id) AS cumulative_books
FROM Transactions;


-- Moving average
WITH RECURSIVE months AS (
SELECT DATE_FORMAT(CURDATE() - INTERVAL 5 MONTH, '%Y-%m-01') + INTERVAL 0 DAY AS month_start
UNION ALL
SELECT month_start + INTERVAL 1 MONTH FROM months
WHERE month_start + INTERVAL 1 MONTH <= CURDATE()
),
monthly AS (
SELECT m.month_start, COUNT(t.transaction_id) AS books_borrowed
FROM months m
LEFT JOIN Transactions t
ON t.borrow_date >= m.month_start
AND t.borrow_date < m.month_start + INTERVAL 1 MONTH
GROUP BY m.month_start
)
SELECT DATE_FORMAT(month_start, '%m-%Y') AS month, books_borrowed,
ROUND(AVG(books_borrowed) OVER (ORDER BY month_start
ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3_months
FROM monthly
ORDER BY month_start;

-- QUESTION-12
-- CASE
SELECT m.member_id, m.name,
       CASE WHEN EXISTS (SELECT 1 FROM Transactions t
          WHERE t.member_id = m.member_id
                           AND t.borrow_date >= CURDATE() - INTERVAL 6 MONTH)
            THEN 'Active' ELSE 'Inactive'
       END AS Membership_Status
FROM Members m;


SELECT book_id, title, published_date,
       CASE WHEN YEAR(published_date) > 2020 THEN 'New Arrival'
            WHEN YEAR(published_date) < 2000 THEN 'Classic'
            ELSE 'Regular'
       END AS book_category
FROM Books;