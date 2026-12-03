
CREATE DATABASE IF NOT EXISTS LibraryManagement_Final;

USE LibraryManagement_Final;

CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    book_title VARCHAR(150) NOT NULL,
    author VARCHAR(100) NOT NULL,
    category VARCHAR(80) NOT NULL,
    publisher VARCHAR(100),
    isbn VARCHAR(20) UNIQUE,
    total_copies INT NOT NULL,
    available_copies INT NOT NULL,
    added_date DATE DEFAULT (CURRENT_DATE),
    CHECK (total_copies >= 0),
    CHECK (available_copies >= 0),
    CHECK (available_copies <= total_copies)
);

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(200),
    registration_date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE DEFAULT NULL,
    transaction_status ENUM('ISSUED', 'RETURNED')
        NOT NULL DEFAULT 'ISSUED',

    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),

    CHECK (due_date >= issue_date),
    CHECK (return_date IS NULL OR return_date >= issue_date),
    CHECK (
        (transaction_status = 'ISSUED' AND return_date IS NULL)
        OR
        (transaction_status = 'RETURNED' AND return_date IS NOT NULL)
    )
);

CREATE INDEX idx_book_title
ON Books(book_title);

CREATE INDEX idx_book_category
ON Books(category);

CREATE INDEX idx_user_email
ON Users(email);

CREATE INDEX idx_transaction_user
ON Transactions(user_id);

CREATE INDEX idx_transaction_book
ON Transactions(book_id);

CREATE INDEX idx_transaction_status_due
ON Transactions(transaction_status, due_date);

INSERT INTO Books
(book_title, author, category, publisher, isbn,
 total_copies, available_copies)
VALUES
('Java Programming', 'James Gosling', 'Programming',
 'Pearson', '9780000000001', 5, 5),

('Python Programming', 'Guido van Rossum', 'Programming',
 'McGraw Hill', '9780000000002', 4, 4),

('Database Management Systems', 'Ramez Elmasri', 'Database',
 'Pearson', '9780000000003', 3, 3),

('Clean Code', 'Robert C. Martin', 'Computer Science',
 'Prentice Hall', '9780000000004', 2, 2),

('Computer Networks', 'Andrew S. Tanenbaum', 'Networking',
 'Pearson', '9780000000005', 4, 4),

('Artificial Intelligence', 'Stuart Russell',
 'Artificial Intelligence', 'Pearson',
 '9780000000006', 3, 3),

('Operating Systems', 'Abraham Silberschatz',
 'Computer Science', 'Wiley',
 '9780000000007', 4, 4);

INSERT INTO Users
(user_name, email, phone, address)
VALUES
('Arun', 'arun@gmail.com', '9876543210', 'Chennai'),
('Priya', 'priya@gmail.com', '9876543211', 'Chennai'),
('Karthik', 'karthik@gmail.com', '9876543212', 'Ambattur'),
('Divya', 'divya@gmail.com', '9876543213', 'Avadi'),
('Rahul', 'rahul@gmail.com', '9876543214', 'Tambaram');

DELIMITER //

CREATE PROCEDURE IssueBook(
    IN p_book_id INT,
    IN p_user_id INT
)
BEGIN
    DECLARE v_available INT DEFAULT NULL;
    DECLARE v_user_count INT DEFAULT 0;
    DECLARE v_book_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_book_count
    FROM Books
    WHERE book_id = p_book_id;

    IF v_book_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book does not exist';
    END IF;

    SELECT available_copies
    INTO v_available
    FROM Books
    WHERE book_id = p_book_id
    FOR UPDATE;

    SELECT COUNT(*)
    INTO v_user_count
    FROM Users
    WHERE user_id = p_user_id;

    IF v_user_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User does not exist';
    END IF;

    IF v_available <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is not available';
    END IF;

    UPDATE Books
    SET available_copies = available_copies - 1
    WHERE book_id = p_book_id;

    INSERT INTO Transactions
    (book_id, user_id, issue_date, due_date, transaction_status)
    VALUES
    (
        p_book_id,
        p_user_id,
        CURDATE(),
        DATE_ADD(CURDATE(), INTERVAL 14 DAY),
        'ISSUED'
    );

    COMMIT;

    SELECT
        'Book issued successfully' AS message,
        LAST_INSERT_ID() AS transaction_id;

END //

CREATE PROCEDURE ReturnBook(
    IN p_transaction_id INT
)
BEGIN
    DECLARE v_book_id INT DEFAULT NULL;
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_count
    FROM Transactions
    WHERE transaction_id = p_transaction_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transaction does not exist';
    END IF;

    SELECT book_id, transaction_status
    INTO v_book_id, v_status
    FROM Transactions
    WHERE transaction_id = p_transaction_id
    FOR UPDATE;

    IF v_status = 'RETURNED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book has already been returned';
    END IF;

    UPDATE Transactions
    SET return_date = CURDATE(),
        transaction_status = 'RETURNED'
    WHERE transaction_id = p_transaction_id;

    UPDATE Books
    SET available_copies = available_copies + 1
    WHERE book_id = v_book_id;

    COMMIT;

    SELECT
        'Book returned successfully' AS message,
        p_transaction_id AS transaction_id;

END //

DELIMITER ;

CREATE VIEW Book_Availability AS
SELECT
    book_id,
    book_title,
    author,
    category,
    total_copies,
    available_copies,
    total_copies - available_copies AS issued_copies
FROM Books;

CREATE VIEW Borrowing_History AS
SELECT
    t.transaction_id,
    u.user_id,
    u.user_name,
    b.book_id,
    b.book_title,
    t.issue_date,
    t.due_date,
    t.return_date,
    t.transaction_status,
    GREATEST(
        DATEDIFF(
            COALESCE(t.return_date, CURDATE()),
            t.due_date
        ), 0
    ) AS overdue_days
FROM Transactions t
INNER JOIN Users u
    ON t.user_id = u.user_id
INNER JOIN Books b
    ON t.book_id = b.book_id;

SELECT * FROM Books;
SELECT * FROM Users;
SELECT * FROM Transactions;
SELECT * FROM Book_Availability;
SELECT * FROM Borrowing_History;
