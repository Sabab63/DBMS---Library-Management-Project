USE library_management;

-- Sample values from data.sql. Change these when testing another account or book.
SET @user_id := 2024394;
SET @isbn := '9780000000001';

-- /names and /Borrow in main.py reference Name, which schema.sql does not define.

-- 1. User lookup used by get_user() during authentication.
SELECT USER_ID AS id, PASSWORD AS hashed_password
FROM USERS
WHERE USER_ID = @user_id;

-- 2. Book catalogue query used by GET /books.
SELECT
    BOOKS.ISBN,
    BOOKS.TITLE,
    BOOKS.Genre,
    BOOKS.Published_Year,
    PUBLISHER.PUBLISHER_NAME,
    GROUP_CONCAT(
        DISTINCT AUTHOR.AUTHOR_NAME
        SEPARATOR ', '
    ) AS AUTHORNAME,
    (
        SELECT COUNT(*)
        FROM BOOKS_STOCK AS BS
        WHERE BS.ISBN = BOOKS.ISBN
    ) - (
        SELECT COUNT(*)
        FROM BOOKS_STOCK AS BS
        INNER JOIN `Transaction` AS T ON BS.BOOK_ID = T.BOOK_ID
        WHERE BS.ISBN = BOOKS.ISBN
          AND T.RETURN_DATE IS NULL
    ) AS AVAILABLE_COPIES,
    (
        SELECT COUNT(T.TRANSACTION_ID)
        FROM BOOKS_STOCK AS BS
        LEFT JOIN `Transaction` AS T ON BS.BOOK_ID = T.BOOK_ID
        WHERE BS.ISBN = BOOKS.ISBN
    ) AS POPULARITY
FROM BOOKS
JOIN BOOK_AUTHOR ON BOOKS.ISBN = BOOK_AUTHOR.ISBN
JOIN AUTHOR ON AUTHOR.AUTHOR_ID = BOOK_AUTHOR.AUTHOR_ID
JOIN PUBLISHER ON PUBLISHER.PUBLISHER_ID = BOOKS.PUBLISHER_ID
JOIN BOOKS_STOCK ON BOOKS_STOCK.ISBN = BOOKS.ISBN
GROUP BY
    BOOKS.ISBN,
    BOOKS.TITLE,
    BOOKS.Genre,
    BOOKS.Published_Year,
    PUBLISHER.PUBLISHER_NAME;

-- 3. Availability check used before borrowing in POST /borrow.
SELECT AVAILABLE_COPIES
FROM BOOK_AVAILABILITY
WHERE ISBN = @isbn;

-- 4. Find an available physical copy for the requested ISBN.
-- The ISBN filter makes a separate book-matching aggregate unnecessary.
SELECT BS.BOOK_ID
FROM BOOKS AS B
RIGHT JOIN BOOKS_STOCK AS BS ON B.ISBN = BS.ISBN
LEFT JOIN `Transaction` AS T
    ON BS.BOOK_ID = T.BOOK_ID
   AND T.RETURN_DATE IS NULL
WHERE B.ISBN = @isbn
GROUP BY BS.BOOK_ID
HAVING COUNT(T.BOOK_ID) = 0
LIMIT 1;

-- 5. All borrowing history used by GET /users/me/borrowed-books.
SELECT
    UBB.Transaction_ID AS transaction_id,
    UBB.BOOK_ID AS book_id,
    BS.ISBN AS isbn,
    B.TITLE AS book_title,
    UBB.Borrowed_Date AS borrowed_date,
    UBB.Return_by_date AS return_by_date,
    UBB.Return_date AS return_date,
    UBB.LATE_FEE AS late_fee
FROM USER_BORROWED_BOOKS AS UBB
JOIN BOOKS_STOCK AS BS ON BS.BOOK_ID = UBB.BOOK_ID
JOIN BOOKS AS B ON B.ISBN = BS.ISBN
WHERE UBB.USER_ID = @user_id
ORDER BY UBB.Borrowed_Date DESC, UBB.Transaction_ID DESC;

-- 6. Currently borrowed books used by GET /onlyborrowedbooks.
SELECT
    UBB.Transaction_ID AS transaction_id,
    UBB.BOOK_ID AS book_id,
    BS.ISBN AS isbn,
    B.TITLE AS book_title,
    UBB.Borrowed_Date AS borrowed_date,
    UBB.Return_by_date AS return_by_date,
    UBB.Return_date AS return_date,
    UBB.LATE_FEE AS late_fee
FROM USER_BORROWED_BOOKS AS UBB
JOIN BOOKS_STOCK AS BS ON BS.BOOK_ID = UBB.BOOK_ID
JOIN BOOKS AS B ON B.ISBN = BS.ISBN
WHERE UBB.USER_ID = @user_id
  AND UBB.Return_date IS NULL
ORDER BY UBB.Borrowed_Date DESC, UBB.Transaction_ID DESC;

-- 7-10. Exercise the app's borrow, return, and delete operations safely.
-- The test changes are rolled back so the seeded database remains unchanged.
START TRANSACTION;
SET @available_copies := 0;
SET @available_book_id := NULL;
SET @demo_transaction_id := 0;

SELECT AVAILABLE_COPIES
INTO @available_copies
FROM BOOK_AVAILABILITY
WHERE ISBN = @isbn;

SELECT BS.BOOK_ID
INTO @available_book_id
FROM BOOKS AS B
RIGHT JOIN BOOKS_STOCK AS BS ON B.ISBN = BS.ISBN
LEFT JOIN `Transaction` AS T
    ON BS.BOOK_ID = T.BOOK_ID
   AND T.RETURN_DATE IS NULL
WHERE B.ISBN = @isbn
GROUP BY BS.BOOK_ID
HAVING COUNT(T.BOOK_ID) = 0
LIMIT 1;

-- 7. Borrow operation used by POST /borrow.
INSERT INTO `Transaction`
    (USER_ID, BOOK_ID, Borrowed_Date, Return_by_date, Return_date)
SELECT
    @user_id,
    @available_book_id,
    CURDATE(),
    DATE_ADD(CURDATE(), INTERVAL 3 WEEK),
    NULL
WHERE @available_copies > 0
  AND @available_book_id IS NOT NULL;

SET @demo_transaction_id :=
    IF(ROW_COUNT() = 0, 0, LAST_INSERT_ID());

-- 8. Return operation used by POST /transactions/{transaction_id}/return.
UPDATE `Transaction`
SET Return_date = CURDATE()
WHERE Transaction_ID = @demo_transaction_id
  AND USER_ID = @user_id
  AND Return_date IS NULL
  AND @demo_transaction_id > 0;

-- 9. Return-date verification performed by the return endpoint.
SELECT Return_date
FROM `Transaction`
WHERE Transaction_ID = @demo_transaction_id
  AND USER_ID = @user_id
  AND @demo_transaction_id > 0;

-- 10. Delete operation used by DELETE /transactions/{transaction_id}.
DELETE FROM `Transaction`
WHERE Transaction_ID = @demo_transaction_id
  AND USER_ID = @user_id
  AND Return_date IS NOT NULL
  AND @demo_transaction_id > 0;

ROLLBACK;

-- 11. Overdue active loans and calculated fines from USER_BORROWED_BOOKS.
SELECT USER_ID, Transaction_ID, BOOK_ID, Return_by_date, LATE_FEE
FROM USER_BORROWED_BOOKS
WHERE Return_date IS NULL
  AND Return_by_date < CURDATE()
ORDER BY Return_by_date;

-- 12. Most borrowed titles, matching the POPULARITY calculation in GET /books.
SELECT
    B.ISBN,
    B.TITLE,
    COUNT(T.TRANSACTION_ID) AS popularity
FROM BOOKS AS B
JOIN BOOKS_STOCK AS BS ON BS.ISBN = B.ISBN
LEFT JOIN `Transaction` AS T ON BS.BOOK_ID = T.BOOK_ID
GROUP BY B.ISBN, B.TITLE
ORDER BY popularity DESC, B.TITLE;

-- 13. Explain the indexed lookup used to find copies by ISBN.
EXPLAIN
SELECT BOOK_ID
FROM BOOKS_STOCK
WHERE ISBN = @isbn
ORDER BY BOOK_ID;

-- 14. Member details associated with the authenticated user ID.
SELECT USER_ID, First_Name, Middle_Name, Last_Name, Join_date
FROM USERS
WHERE USER_ID = @user_id;

-- 15. Query the user's current overdue loans and fines.
SELECT
    Transaction_ID,
    BOOK_ID,
    Borrowed_Date,
    Return_by_date,
    LATE_FEE
FROM USER_BORROWED_BOOKS
WHERE USER_ID = @user_id
  AND Return_date IS NULL
  AND Return_by_date < CURDATE()
ORDER BY Return_by_date;

-- POST /borrow and return/delete endpoints COMMIT successful writes in main.py.
-- data.sql also commits the seed. This file's test transaction uses ROLLBACK.
