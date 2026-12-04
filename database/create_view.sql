USE OnlineShoppingDB;

CREATE OR REPLACE VIEW ProductCatalogView AS
    SELECT
        p.product_id,
        s.sku_id,
        s.sku_code,
        p.product_name,
        c.category_name,
        b.brand_name,
        p.description,
        s.variant_name,
        s.price,
        l.listing_status,
        i.quantity AS stock_quantity
    FROM Product AS p
         JOIN Category AS c
             ON p.category_id = c.category_id
         LEFT JOIN Brand AS b
             ON p.brand_id = b.brand_id
         JOIN Product_SKU AS s
             ON p.product_id = s.product_id
         JOIN Product_Listing AS l
             ON s.sku_id = l.sku_id
        JOIN Inventory AS i
             ON i.sku_id = s.sku_id
    WHERE p.product_status = 'active'
        AND s.sku_status = 'active'
        AND l.listing_status = 'listed'
        AND l.listing_id = (
            SELECT MAX(pl.listing_id)
            FROM Product_Listing AS pl
            WHERE pl.sku_id = s.sku_id
);


SELECT *
FROM ProductCatalogView
LIMIT 5;