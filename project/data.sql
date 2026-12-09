USE library_management;

-- Seed data matches the IDs and foreign-key relationships in schema.sql.
-- Run this file once after schema.sql on a new database.
START TRANSACTION;

INSERT INTO PUBLISHER (PUBLISHER_ID, Publisher_NAME, PUBLISHER_JOIN_DATE) VALUES
(201, 'Penguin Random House', '2015-07-01'),
(202, 'HarperCollins', '2018-03-12'),
(203, 'Simon & Schuster', '2019-06-20'),
(204, 'Macmillan Publishers', '2020-01-15'),
(205, 'Hachette Book Group', '2017-09-10'),
(206, 'Oxford University Press', '2016-04-22'),
(207, 'Cambridge University Press', '2021-02-18'),
(208, 'Pearson Education', '2022-08-05'),
(209, 'Scholastic', '2023-05-14'),
(210, 'Bloomsbury Publishing', '2014-11-25'),
(211, 'Ananda Publishers', '2020-07-19'),
(212, 'Prothoma Prokashon', '2021-03-08'),
(213, 'Bangla Academy', '2018-12-16'),
(214, 'Pathak Shamabesh', '2022-06-11'),
(215, 'University Press Limited', '2019-10-30');

INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, AUTHOR_DOB) VALUES
(101, 'J.K. Rowling', '1965-07-31'),
(102, 'George Orwell', '1903-06-25'),
(103, 'J.R.R. Tolkien', '1892-01-03'),
(104, 'Agatha Christie', '1890-09-15'),
(105, 'Dan Brown', '1964-06-22'),
(106, 'Stephen King', '1947-09-21'),
(107, 'Paulo Coelho', '1947-08-24'),
(108, 'Khaled Hosseini', '1965-03-04'),
(109, 'Humayun Ahmed', '1948-11-13'),
(110, 'Zafar Iqbal', '1952-12-23'),
(111, 'Rabindranath Tagore', '1861-05-07'),
(112, 'Kazi Nazrul Islam', '1899-05-24'),
(113, 'Jane Austen', '1775-12-16'),
(114, 'Charles Dickens', '1812-02-07'),
(115, 'Fyodor Dostoevsky', '1821-11-11');

INSERT INTO BOOKS (ISBN, Title, Genre, Published_Year, PUBLISHER_ID, cover) VALUES
('9780000000001', 'Harry Potter and the Philosopher Stone', 'Fantasy', 1997, 210, 'harry-potter'),
('9780000000002', '1984', 'Dystopian', 1949, 201, '1984'),
('9780000000003', 'The Hobbit', 'Fantasy', 1937, 202, 'the-hobbit'),
('9780000000004', 'Murder on the Orient Express', 'Mystery', 1934, 203, 'orient-express'),
('9780000000005', 'The Da Vinci Code', 'Thriller', 2003, 204, 'da-vinci-code'),
('9780000000006', 'The Shining', 'Horror', 1977, 205, 'the-shining'),
('9780000000007', 'The Alchemist', 'Fiction', 1988, 201, 'the-alchemist'),
('9780000000008', 'The Kite Runner', 'Drama', 2003, 206, 'kite-runner'),
('9780000000009', 'Nondito Noroke', 'Fiction', 1972, 211, 'nondito-noroke'),
('9780000000010', 'Ami Topu', 'Science Fiction', 1990, 212, 'ami-topu'),
('9780000000011', 'Gitanjali', 'Poetry', 1910, 213, 'gitanjali'),
('9780000000012', 'Agnibeena', 'Poetry', 1922, 214, 'agnibeena'),
('9780000000013', 'Pride and Prejudice', 'Romance', 1813, 207, 'pride-and-prejudice'),
('9780000000014', 'Oliver Twist', 'Classic', 1838, 208, 'oliver-twist'),
('9780000000015', 'Crime and Punishment', 'Philosophical', 1866, 209, 'crime-and-punishment');

INSERT INTO BOOK_AUTHOR (ISBN, Author_ID) VALUES
('9780000000001', 101),
('9780000000002', 102),
('9780000000003', 103),
('9780000000004', 104),
('9780000000005', 105),
('9780000000006', 106),
('9780000000007', 107),
('9780000000008', 108),
('9780000000009', 109),
('9780000000010', 110),
('9780000000011', 111),
('9780000000012', 112),
('9780000000013', 113),
('9780000000014', 114),
('9780000000015', 115);

INSERT INTO BOOKS_STOCK (BOOK_ID, ISBN) VALUES
(1, '9780000000001'), (2, '9780000000001'),
(3, '9780000000002'), (4, '9780000000002'),
(5, '9780000000003'), (6, '9780000000003'),
(7, '9780000000004'), (8, '9780000000004'),
(9, '9780000000005'), (10, '9780000000005'),
(11, '9780000000006'), (12, '9780000000006'),
(13, '9780000000007'), (14, '9780000000007'),
(15, '9780000000008'), (16, '9780000000008'),
(17, '9780000000009'), (18, '9780000000009'),
(19, '9780000000010'), (20, '9780000000010'),
(21, '9780000000011'), (22, '9780000000011'),
(23, '9780000000012'), (24, '9780000000012'),
(25, '9780000000013'), (26, '9780000000013'),
(27, '9780000000014'), (28, '9780000000014'),
(29, '9780000000015'), (30, '9780000000015');

INSERT INTO USERS (USER_ID, First_Name, Middle_Name, Last_Name, Password, Join_date) VALUES
(2019234, 'Adnan', 'Karim', 'Ahmed', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2019-08-09'),
(2020092, 'Faria', NULL, 'Sultana', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2020-12-20'),
(2020178, 'Mahin', 'Islam', 'Rafi', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2020-03-16'),
(2021193, 'Sumaiya', 'Akter', 'Khan', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2021-07-30'),
(2021345, 'Imran', NULL, 'Hossain', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2021-10-05'),
(2022076, 'Tanjim', 'Rahman', 'Siddique', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2022-02-14'),
(2022184, 'Mehedi', NULL, 'Hasan', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2022-06-19'),
(2023156, 'Arif', 'Hossain', 'Sarker', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2023-04-11'),
(2023289, 'Nabila', 'Tasnim', 'Ahmed', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2023-11-25'),
(2024115, 'Farhan', 'Mahmud', 'Chowdhury', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2024-01-08'),
(2024298, 'Sadia', NULL, 'Islam', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2024-09-17'),
(2024394, 'Shikdar Sabab', 'Al', 'Ahsan', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2024-10-15'),
(2025123, 'Nusrat', 'Jahan', 'Akter', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2025-03-21'),
(2025187, 'Tanvir', NULL, 'Rahman', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2025-05-12'),
(2026239, 'Rahim', 'Ahmed', 'Khan', '$2b$12$cIGypHp/AAjd/4KLdCXOsOT6HoFo8cDmr3L3/tuUxRwQwtdqgRhBi', '2026-01-15');

INSERT INTO `Transaction` (BOOK_ID, USER_ID, Borrowed_Date, Return_by_date, Return_date) VALUES
(1, 2024394, DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_SUB(CURDATE(), INTERVAL 16 DAY), DATE_SUB(CURDATE(), INTERVAL 18 DAY)),
(3, 2020092, DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_SUB(CURDATE(), INTERVAL 11 DAY), DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
(5, 2020178, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
(7, 2021193, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 4 DAY), NULL),
(9, 2021345, DATE_SUB(CURDATE(), INTERVAL 22 DAY), DATE_SUB(CURDATE(), INTERVAL 8 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(11, 2022076, DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 9 DAY), NULL),
(13, 2022184, DATE_SUB(CURDATE(), INTERVAL 18 DAY), DATE_SUB(CURDATE(), INTERVAL 4 DAY), DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(15, 2023156, DATE_SUB(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 7 DAY), NULL),
(17, 2023289, DATE_SUB(CURDATE(), INTERVAL 35 DAY), DATE_SUB(CURDATE(), INTERVAL 21 DAY), DATE_SUB(CURDATE(), INTERVAL 20 DAY)),
(19, 2024115, DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY), NULL),
(21, 2024298, DATE_SUB(CURDATE(), INTERVAL 40 DAY), DATE_SUB(CURDATE(), INTERVAL 26 DAY), DATE_SUB(CURDATE(), INTERVAL 24 DAY)),
(23, 2024394, DATE_SUB(CURDATE(), INTERVAL 21 DAY), DATE_SUB(CURDATE(), INTERVAL 7 DAY), NULL),
(25, 2025123, DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 11 DAY), NULL),
(27, 2025187, DATE_SUB(CURDATE(), INTERVAL 28 DAY), DATE_SUB(CURDATE(), INTERVAL 14 DAY), DATE_SUB(CURDATE(), INTERVAL 13 DAY)),
(29, 2026239, DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 13 DAY), NULL);

COMMIT;
