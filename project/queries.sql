USE library_management;

-- Available copies of each book.
SELECT ISBN, TITLE, AVAILABLE_COPIES
FROM BOOK_AVAILABILITY
ORDER BY TITLE;

-- Current loans and late fees for one member.
SELECT USER_ID, Transaction_ID, BOOK_ID, Borrowed_Date,
       Return_by_date, Return_date, LATE_FEE
FROM USER_BORROWED_BOOKS
WHERE USER_ID = 2024394
  AND Return_date IS NULL;

-- Most frequently borrowed books.
SELECT B.ISBN, B.Title, COUNT(T.Transaction_ID) AS borrow_count
FROM BOOKS AS B
JOIN BOOKS_STOCK AS BS ON BS.ISBN = B.ISBN
JOIN `Transaction` AS T ON T.BOOK_ID = BS.BOOK_ID
GROUP BY B.ISBN, B.Title
ORDER BY borrow_count DESC, B.Title;

-- Borrowing history for one member.
SELECT U.USER_ID, U.First_Name, U.Last_Name, B.Title,
       T.Borrowed_Date, T.Return_by_date, T.Return_date
FROM USERS AS U
JOIN `Transaction` AS T ON T.USER_ID = U.USER_ID
JOIN BOOKS_STOCK AS BS ON BS.BOOK_ID = T.BOOK_ID
JOIN BOOKS AS B ON B.ISBN = BS.ISBN
WHERE U.USER_ID = 2024394
ORDER BY T.Borrowed_Date DESC;

-- Overdue active loans.
SELECT USER_ID, Transaction_ID, BOOK_ID, Return_by_date, LATE_FEE
FROM USER_BORROWED_BOOKS
WHERE Return_date IS NULL
  AND Return_by_date < CURDATE()
ORDER BY Return_by_date;

-- Catalogue with authors and publisher.
SELECT B.ISBN, B.Title, B.Genre, B.Published_Year,
       P.Publisher_NAME,
       GROUP_CONCAT(A.AUTHOR_NAME ORDER BY A.AUTHOR_NAME SEPARATOR ', ') AS Authors
FROM BOOKS AS B
JOIN PUBLISHER AS P ON P.PUBLISHER_ID = B.PUBLISHER_ID
LEFT JOIN BOOK_AUTHOR AS BA ON BA.ISBN = B.ISBN
LEFT JOIN AUTHOR AS A ON A.AUTHOR_ID = BA.Author_ID
GROUP BY B.ISBN, B.Title, B.Genre, B.Published_Year, P.Publisher_NAME
ORDER BY B.Title;

-- Example of borrowing an available copy in a transaction.
-- Replace the IDs with a member and available copy from your database.
-- START TRANSACTION;
-- INSERT INTO `Transaction` (BOOK_ID, USER_ID, Borrowed_Date, Return_by_date)
-- VALUES (2, 2024394, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY));
-- COMMIT;
