DROP DATABASE IF EXISTS OnlineShoppingDB;

CREATE DATABASE IF NOT EXISTS OnlineShoppingDB;
USE OnlineShoppingDB;



-- Products
CREATE TABLE Brand (
    brand_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    brand_name VARCHAR(150) NOT NULL,
    description TEXT,

    CONSTRAINT Brand_PK
        PRIMARY KEY (brand_id),

    CONSTRAINT Brand_AK1
        UNIQUE (brand_name)
);


CREATE TABLE Category (
    category_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(150) NOT NULL,
    description TEXT,

    CONSTRAINT Category_PK
        PRIMARY KEY (category_id),

    CONSTRAINT Category_AK1
        UNIQUE (category_name)
);


CREATE TABLE Product (
    product_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_id BIGINT UNSIGNED NOT NULL,
    brand_id BIGINT UNSIGNED,
    product_name VARCHAR(255) NOT NULL,
    description TEXT,
    product_status ENUM(
        'active',
        'inactive',
        'discontinued'
        ) NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Product_PK
        PRIMARY KEY (product_id),

    CONSTRAINT Product_FK1
        FOREIGN KEY (category_id)
            REFERENCES Category(category_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Product_FK2
        FOREIGN KEY (brand_id)
            REFERENCES Brand(brand_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION
);


CREATE TABLE Product_SKU (
    sku_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    product_id BIGINT UNSIGNED NOT NULL,
    sku_code VARCHAR(100) NOT NULL,
    variant_name VARCHAR(255),
    price DECIMAL(12,2) NOT NULL,
    sku_status ENUM(
        'active',
        'inactive',
        'discontinued'
        ) NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Product_SKU_PK
        PRIMARY KEY (sku_id),

    CONSTRAINT Product_SKU_AK1
        UNIQUE (sku_code),

    CONSTRAINT Product_SKU_FK1
        FOREIGN KEY (product_id)
            REFERENCES Product (product_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Product_SKU_CK1
        CHECK (price >= 0)
);



-- Admin
CREATE TABLE Admin (
    admin_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(150) NOT NULL,
    status ENUM(
        'active',
        'inactive'
        ) NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Admin_PK
        PRIMARY KEY (admin_id),

    CONSTRAINT Admin_AK1
        UNIQUE (username)
);


CREATE TABLE Product_Listing (
    listing_id BIGINT UNSIGNED AUTO_INCREMENT NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    admin_id BIGINT UNSIGNED NOT NULL,
    listing_status ENUM(
        'listed',
        'unlisted'
        ) NOT NULL,
    listing_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Product_Listing_PK
        PRIMARY KEY (listing_id),

    CONSTRAINT Product_Listing_FK1
        FOREIGN KEY (sku_id)
            REFERENCES Product_SKU(sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Product_Listing_FK2
        FOREIGN KEY (admin_id)
            REFERENCES Admin(admin_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION
);



-- Supply
CREATE TABLE Supplier (
    supplier_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    supplier_name VARCHAR(255) NOT NULL,
    contact_name VARCHAR(150),
    contact_email VARCHAR(255),
    phone VARCHAR(30),
    address VARCHAR(500),

    CONSTRAINT Supplier_PK
        PRIMARY KEY (supplier_id)
);


CREATE TABLE Supplier_SKU (
    supplier_id BIGINT UNSIGNED NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    purchase_price DECIMAL(12,2) NOT NULL,
    lead_time_days INT UNSIGNED,

    CONSTRAINT Supplier_SKU_PK
        PRIMARY KEY (supplier_id, sku_id),

    CONSTRAINT Supplier_SKU_FK1
        FOREIGN KEY (supplier_id)
            REFERENCES Supplier(supplier_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Supplier_SKU_FK2
        FOREIGN KEY (sku_id)
            REFERENCES Product_SKU(sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Supplier_SKU_CK1
        CHECK (purchase_price >= 0)
);


CREATE TABLE Purchase_Order (
    purchase_order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    supplier_id BIGINT UNSIGNED NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expected_delivery_date DATE,
    status ENUM(
        'pending',
        'ordered',
        'partially_received',
        'received',
        'cancelled'
        ) NOT NULL DEFAULT 'pending',

    CONSTRAINT Purchase_Order_PK
        PRIMARY KEY (purchase_order_id),

    CONSTRAINT Purchase_Order_FK1
        FOREIGN KEY (supplier_id)
            REFERENCES Supplier(supplier_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION
);


CREATE TABLE Purchase_Order_Item (
    purchase_order_id BIGINT UNSIGNED NOT NULL,
    line_number INT UNSIGNED NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_cost DECIMAL(12,2) NOT NULL,

    CONSTRAINT Purchase_Order_Item_PK
        PRIMARY KEY (purchase_order_id, line_number),

    CONSTRAINT Purchase_Order_Item_FK1
        FOREIGN KEY (purchase_order_id)
            REFERENCES Purchase_Order(purchase_order_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Purchase_Order_Item_FK2
        FOREIGN KEY (sku_id)
            REFERENCES Product_SKU(sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Purchase_Order_Item_CK1
        CHECK (quantity > 0),

    CONSTRAINT Purchase_Order_Item_CK2
        CHECK (unit_cost >= 0)
);



-- Warehouse and Inventory
CREATE TABLE Warehouse (
    warehouse_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    warehouse_name VARCHAR(150) NOT NULL,
    address VARCHAR(500),
    phone VARCHAR(30),

    CONSTRAINT Warehouse_PK
        PRIMARY KEY (warehouse_id)
);


CREATE TABLE Inventory (
    warehouse_id BIGINT UNSIGNED NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 0,
    reserved_quantity INT UNSIGNED NOT NULL DEFAULT 0,
    reorder_level INT UNSIGNED NOT NULL DEFAULT 10,
    last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Inventory_PK
        PRIMARY KEY (warehouse_id, sku_id),

    CONSTRAINT Inventory_FK1
        FOREIGN KEY (warehouse_id)
            REFERENCES Warehouse(warehouse_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Inventory_FK2
        FOREIGN KEY (sku_id)
            REFERENCES Product_SKU(sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Inventory_CK1
        CHECK (reserved_quantity <= quantity)
);


CREATE TABLE Goods_Receipt (
    receipt_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    purchase_order_id BIGINT UNSIGNED NOT NULL,
    warehouse_id BIGINT UNSIGNED NOT NULL,
    received_by_admin_id BIGINT UNSIGNED NOT NULL,
    receipt_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    receipt_status ENUM(
        'draft',
        'completed',
        'cancelled'
        ) NOT NULL DEFAULT 'draft',

    CONSTRAINT Goods_Receipt_PK
        PRIMARY KEY (receipt_id),

    CONSTRAINT Goods_Receipt_UQ1
        UNIQUE (receipt_id, purchase_order_id),

    CONSTRAINT Goods_Receipt_FK1
        FOREIGN KEY (purchase_order_id)
            REFERENCES Purchase_Order(purchase_order_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Goods_Receipt_FK2
        FOREIGN KEY (warehouse_id)
            REFERENCES Warehouse(warehouse_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Goods_Receipt_FK3
        FOREIGN KEY (received_by_admin_id)
            REFERENCES Admin(admin_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION
);


CREATE TABLE Goods_Receipt_Item (
    receipt_id BIGINT UNSIGNED NOT NULL,
    line_number INT UNSIGNED NOT NULL,
    purchase_order_id BIGINT UNSIGNED NOT NULL,
    purchase_order_line_number INT UNSIGNED NOT NULL,
    received_quantity INT UNSIGNED NOT NULL,

    CONSTRAINT Goods_Receipt_Item_PK
        PRIMARY KEY (receipt_id, line_number),

    CONSTRAINT Goods_Receipt_Item_FK1
        FOREIGN KEY (receipt_id, purchase_order_id)
            REFERENCES Goods_Receipt(receipt_id, purchase_order_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Goods_Receipt_Item_FK2
        FOREIGN KEY (purchase_order_id, purchase_order_line_number)
            REFERENCES Purchase_Order_Item(purchase_order_id, line_number)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Goods_Receipt_Item_CK1
        CHECK (received_quantity > 0)
);


CREATE TABLE Inventory_Batch (
    batch_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    receipt_id BIGINT UNSIGNED NOT NULL,
    receipt_line_number INT UNSIGNED NOT NULL,
    warehouse_id BIGINT UNSIGNED NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    received_quantity INT UNSIGNED NOT NULL,
    remaining_quantity INT UNSIGNED NOT NULL,
    received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Inventory_Batch_PK
        PRIMARY KEY (batch_id),

    CONSTRAINT Inventory_Batch_FK1
        FOREIGN KEY (receipt_id, receipt_line_number)
            REFERENCES Goods_Receipt_Item(receipt_id, line_number)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Inventory_Batch_FK2
        FOREIGN KEY (warehouse_id, sku_id)
            REFERENCES Inventory(warehouse_id, sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Inventory_Batch_CK1
        CHECK (received_quantity > 0),

    CONSTRAINT Inventory_Batch_CK2
        CHECK (remaining_quantity <= received_quantity)
);

-- Customer
CREATE TABLE Customer (
    customer_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(30),
    registration_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT Customer_PK
        PRIMARY KEY (customer_id),

    CONSTRAINT Customer_UQ1
        UNIQUE (email)
);


CREATE TABLE Customer_Address (
    address_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    customer_id BIGINT UNSIGNED NOT NULL,
    recipient_name VARCHAR(200),
    street_address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) NOT NULL,
    is_default TINYINT(1) NOT NULL DEFAULT 0,

    CONSTRAINT Customer_Address_PK
        PRIMARY KEY (address_id),

    CONSTRAINT Customer_Address_FK1
        FOREIGN KEY (customer_id)
            REFERENCES Customer(customer_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION
);


CREATE TABLE Shopping_Cart (
    cart_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    customer_id BIGINT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cart_status ENUM(
        'active',
        'converted',
        'abandoned'
        ) NOT NULL DEFAULT 'active',

    CONSTRAINT Shopping_Cart_PK
        PRIMARY KEY (cart_id),

    CONSTRAINT Shopping_Cart_FK1
        FOREIGN KEY (customer_id)
            REFERENCES Customer(customer_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION
);


CREATE TABLE Cart_Item (
    cart_id BIGINT UNSIGNED NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    price_when_added DECIMAL(12,2) NOT NULL,

    CONSTRAINT Cart_Item_PK
        PRIMARY KEY (cart_id, sku_id),

    CONSTRAINT Cart_Item_FK1
        FOREIGN KEY (cart_id)
            REFERENCES Shopping_Cart(cart_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Cart_Item_FK2
        FOREIGN KEY (sku_id)
            REFERENCES Product_SKU(sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Cart_Item_CK1
        CHECK (quantity > 0),

    CONSTRAINT Cart_Item_CK2
        CHECK (price_when_added >= 0)
);


-- Customer Orders
CREATE TABLE Customer_Order (
    order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    customer_id BIGINT UNSIGNED NOT NULL,
    shipping_address_id BIGINT UNSIGNED,
    pickup_warehouse_id BIGINT UNSIGNED,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    order_status ENUM(
        'pending',
        'confirmed',
        'processing',
        'shipped',
        'ready_for_pickup',
        'delivered',
        'picked_up',
        'cancelled'
        ) NOT NULL DEFAULT 'pending',

    payment_method ENUM(
        'simulated_online',
        'cash_on_delivery'
        ) NOT NULL,

    payment_status ENUM(
        'unpaid',
        'paid',
        'cod_pending',
        'collected',
        'cancelled'
        ) NOT NULL DEFAULT 'unpaid',

    paid_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    paid_time DATETIME,

    delivery_method ENUM(
        'courier',
        'pickup'
        ) NOT NULL,

    delivery_fee DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    receiver_name VARCHAR(150),
    receiver_phone VARCHAR(30),
    receiver_address VARCHAR(500),
    expected_delivery_time DATETIME,
    total_amount DECIMAL(12,2) NOT NULL,

    CONSTRAINT Customer_Order_PK
        PRIMARY KEY (order_id),

    CONSTRAINT Customer_Order_FK1
        FOREIGN KEY (customer_id)
            REFERENCES Customer(customer_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Customer_Order_FK2
        FOREIGN KEY (shipping_address_id)
            REFERENCES Customer_Address(address_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Customer_Order_FK3
        FOREIGN KEY (pickup_warehouse_id)
            REFERENCES Warehouse(warehouse_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Customer_Order_CK1
        CHECK (paid_amount >= 0),

    CONSTRAINT Customer_Order_CK2
        CHECK (delivery_fee >= 0),

    CONSTRAINT Customer_Order_CK3
        CHECK (total_amount >= 0),

    CONSTRAINT Customer_Order_CK4
        CHECK (
            (
                delivery_method = 'courier'
                AND receiver_address IS NOT NULL
                AND pickup_warehouse_id IS NULL
            )
            OR
            (
                delivery_method = 'pickup'
                AND pickup_warehouse_id IS NOT NULL
            )
        )
);


CREATE TABLE Order_Item (
    order_id BIGINT UNSIGNED NOT NULL,
    line_number INT UNSIGNED NOT NULL,
    sku_id BIGINT UNSIGNED NOT NULL,
    warehouse_id BIGINT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,

    CONSTRAINT Order_Item_PK
        PRIMARY KEY (order_id, line_number),

    CONSTRAINT Order_Item_FK1
        FOREIGN KEY (order_id)
            REFERENCES Customer_Order(order_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Order_Item_FK2
        FOREIGN KEY (warehouse_id, sku_id)
            REFERENCES Inventory(warehouse_id, sku_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Order_Item_CK1
        CHECK (quantity > 0),

    CONSTRAINT Order_Item_CK2
        CHECK (unit_price >= 0)
);



-- Shipping
CREATE TABLE Shipping_Company (
    shipping_company_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    company_name VARCHAR(150) NOT NULL,
    contact_email VARCHAR(255),
    phone VARCHAR(30),
    website VARCHAR(255),

    CONSTRAINT Shipping_Company_PK
        PRIMARY KEY (shipping_company_id),

    CONSTRAINT Shipping_Company_AK1
        UNIQUE (company_name)
);


CREATE TABLE Shipment (
    shipment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    shipping_company_id BIGINT UNSIGNED,
    warehouse_id BIGINT UNSIGNED NOT NULL,

    shipment_type ENUM(
        'courier',
        'pickup'
        ) NOT NULL,

    tracking_number VARCHAR(150),
    pickup_code VARCHAR(100),
    shipping_date DATETIME,
    estimated_delivery_date DATE,
    actual_delivery_date DATE,

    shipping_status ENUM(
        'preparing',
        'ready_for_pickup',
        'shipped',
        'in_transit',
        'delivered',
        'picked_up'
        ) NOT NULL DEFAULT 'preparing',

    CONSTRAINT Shipment_PK
        PRIMARY KEY (shipment_id),

    CONSTRAINT Shipment_UQ1
        UNIQUE (shipment_id, order_id),

    CONSTRAINT Shipment_UQ2
        UNIQUE (shipping_company_id, tracking_number),

    CONSTRAINT Shipment_FK1
        FOREIGN KEY (order_id)
            REFERENCES Customer_Order(order_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Shipment_FK2
        FOREIGN KEY (shipping_company_id)
            REFERENCES Shipping_Company(shipping_company_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Shipment_FK3
        FOREIGN KEY (warehouse_id)
            REFERENCES Warehouse(warehouse_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Shipment_CK1
        CHECK (
            shipment_type = 'pickup'
            OR shipping_company_id IS NOT NULL
        )
);


CREATE TABLE Shipment_Item (
    shipment_id BIGINT UNSIGNED NOT NULL,
    line_number INT UNSIGNED NOT NULL,
    order_id BIGINT UNSIGNED NOT NULL,
    order_line_number INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,

    CONSTRAINT Shipment_Item_PK
        PRIMARY KEY (shipment_id, line_number),

    CONSTRAINT Shipment_Item_FK1
        FOREIGN KEY (shipment_id, order_id)
            REFERENCES Shipment(shipment_id, order_id)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Shipment_Item_FK2
        FOREIGN KEY (order_id, order_line_number)
            REFERENCES Order_Item(order_id, line_number)
            ON UPDATE NO ACTION
            ON DELETE NO ACTION,

    CONSTRAINT Shipment_Item_CK1
        CHECK (quantity > 0)
);

