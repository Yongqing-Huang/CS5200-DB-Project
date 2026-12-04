USE OnlineShoppingDB;

DROP PROCEDURE IF EXISTS CalculateCartTotal;

CREATE OR REPLACE PROCEDURE CalculateCartTotal(
    IN p_cart_id BIGINT UNSIGNED,
    OUT p_total DECIMAL(12,2)
)
BEGIN
    DECLARE v_quantity INT;
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_done BOOLEAN DEFAULT FALSE;

    DECLARE CartCursor CURSOR FOR
        SELECT quantity, price_when_added
        FROM Cart_Item
        WHERE cart_id = p_cart_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    SET p_total = 0;

    OPEN CartCursor;

    CartLoop: LOOP
        FETCH CartCursor INTO v_quantity, v_price;

        IF v_done THEN
            LEAVE CartLoop;
        END IF;

        SET p_total = p_total + v_quantity * v_price;
    END LOOP;

    CLOSE CartCursor;
END;

CALL CalculateCartTotal(1, @total);

