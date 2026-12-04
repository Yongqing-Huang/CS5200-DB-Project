USE OnlineShoppingDB;

DROP PROCEDURE IF EXISTS SearchCustomersByProduct;

DELIMITER $$

CREATE PROCEDURE SearchCustomersByProduct(
    IN p_product_name VARCHAR(255)
)

BEGIN
    SELECT
        o.order_id,
        c.customer_id,
        CONCAT (c.first_name,
                ' ',
                c.last_name)
        AS NAME,
        o.order_date,
        p.product_name,
        i.quantity,
        i.unit_price,
        o.order_status
    FROM Customer_Order as o
             JOIN Customer AS c
                  ON o.customer_id = c.customer_id
             JOIN Order_Item as i
                  ON o.order_id = i.order_id
             JOIN Product_SKU as s
                  ON i.sku_id = s.sku_id
             JOIN Product as p
                  ON p.product_id = s.product_id
    WHERE p.product_name
              LIKE CONCAT('%', p_product_name, '%');
END $$

DELIMITER ;

CALL SearchCustomersByProduct('Baby Spinach');

SELECT o.order_id,
       s.product_name
FROM Order_Item AS o
    JOIN Product_SKU AS p
        ON o.sku_id = p.sku_id
    JOIN Product AS s
        ON p.product_id = s.product_id
;