USE library_lab;

USE library_lab;

SET @book_id = 101;

SET @title = NULL, @isbn = NULL;

SELECT title, isbn
INTO @title, @isbn
FROM books
WHERE book_id = @book_id;
SELECT
    @book_id AS book_id,
    @title AS book_title,
    @isbn AS isbn;
    SELECT
    @book_id AS requested_id,
    @title AS old_title,
    @isbn AS old_isbn;
    DROP PROCEDURE IF EXISTS e12_lookup;

DELIMITER //

CREATE PROCEDURE e12_lookup(IN p_book_id INT)
BEGIN
    DECLARE v_title VARCHAR(161);
    DECLARE v_isbn VARCHAR(161);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    SELECT title, isbn
    INTO v_title, v_isbn
    FROM books
    WHERE book_id = p_book_id;

    IF v_found THEN

        SELECT
            p_book_id AS book_id,
            v_title AS book_title,
            v_isbn AS isbn;

    ELSE

        SELECT
            p_book_id AS book_id,
            'Book not found' AS message;

    END IF;

END //
CALL e12_course(101);
CALL e12_course(999);

SELECT COUNT(*) AS practice_rows
FROM books
WHERE book_id = 9900;
SELECT *
FROM books
WHERE isbn = '97801300009900';
DROP PROCEDURE IF EXISTS e12_practice;

DELIMITER //

CREATE PROCEDURE e12_practice(IN p_price DECIMAL(10,2))
BEGIN

    DECLARE added INT;
    DECLARE changed INT;
    DECLARE removed INT;

    DECLARE first_price DECIMAL(10,2);
    DECLARE last_price DECIMAL(10,2);

    INSERT INTO books
        (book_id, title, isbn, price, stock)
    VALUES
        (9900, 'Experiment 12 Practice Book',
         '97801300009900', p_price, 5);

    SET added = ROW_COUNT();

    SELECT price INTO first_price
    FROM books
    WHERE book_id = 9900;

    UPDATE books
    SET price = 88.00
    WHERE book_id = 9900;

    SET changed = ROW_COUNT();

    SELECT price INTO last_price
    FROM books
    WHERE book_id = 9900;

    DELETE FROM books
    WHERE book_id = 9900;

    SET removed = ROW_COUNT();

    SELECT
        added,
        first_price,
        changed,
        last_price,
        removed;

END //

DELIMITER ;
START TRANSACTION;

CALL e12_practice(84.00);

ROLLBACK;
SELECT COUNT(*) AS practice_rows
FROM books
WHERE book_id = 9900;

DROP PROCEDURE IF EXISTS e12_task3;

DELIMITER //

CREATE PROCEDURE e12_task3()
BEGIN
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE v_stock INT;

    DECLARE book_count INT DEFAULT 0;
    DECLARE stock_total INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT stock FROM books ORDER BY book_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = TRUE;

    OPEN cur;

    read_books: LOOP
        FETCH cur INTO v_stock;

        IF done THEN
            LEAVE read_books;
        END IF;

        SET book_count = book_count + 1;

        IF v_stock IS NOT NULL THEN
            SET stock_total = stock_total + v_stock;
        END IF;
    END LOOP;

    CLOSE cur;

    SELECT book_count AS total_books,
           stock_total AS total_stock;
END //

DELIMITER ;

CALL e12_task3();

SELECT COUNT(*) AS total_books,
       COALESCE(SUM(stock), 0) AS total_stock
FROM books;
