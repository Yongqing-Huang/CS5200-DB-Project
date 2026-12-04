USE OnlineShoppingDB;

DROP TRIGGER IF EXISTS BeforeInventoryUpdate;

CREATE TRIGGER BeforeInventoryUpdate
    BEFORE UPDATE ON Inventory
    FOR EACH ROW
    SET NEW.last_updated = CURRENT_TIMESTAMP;


START TRANSACTION;

SELECT *
FROM Inventory
WHERE warehouse_id = 1 AND sku_id = 1;
# OUTPUT 1


UPDATE Inventory
SET quantity = quantity + 10
WHERE warehouse_id = 1 AND sku_id = 1;


SELECT *
FROM Inventory
WHERE warehouse_id = 1 AND sku_id = 1;
# OUTPUT 2

ROLLBACK;