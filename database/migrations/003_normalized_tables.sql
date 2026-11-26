USE karan_shop;

-- Apply once after 002_admin_features.sql to migrate the original project schema.
CREATE TABLE admins (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(190) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_admins_email UNIQUE (email),
    INDEX idx_admins_active_email (active, email)
) ENGINE=InnoDB;

INSERT INTO admins(name,email,password_hash,active)
SELECT name,email,password_hash,active FROM users WHERE role='ADMIN';

CREATE TABLE addresses (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    label VARCHAR(50) NOT NULL DEFAULT 'Home',
    address_line1 VARCHAR(1000) NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_addresses_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_addresses_id_user UNIQUE (id,user_id),
    INDEX idx_addresses_user_default (user_id, is_default)
) ENGINE=InnoDB;

INSERT INTO addresses(user_id,label,address_line1,is_default)
SELECT id,'Home',address,TRUE FROM users WHERE address<>'';

ALTER TABLE orders
    ADD COLUMN address_id BIGINT UNSIGNED NULL AFTER user_id;

INSERT INTO addresses(user_id,label,address_line1,is_default)
SELECT user_id,CONCAT('Order ',id),shipping_address,FALSE FROM orders;

UPDATE orders o
JOIN addresses a ON a.user_id=o.user_id AND a.label=CONCAT('Order ',o.id)
SET o.address_id=a.id;

ALTER TABLE orders
    MODIFY COLUMN address_id BIGINT UNSIGNED NOT NULL,
    ADD CONSTRAINT fk_orders_address_user FOREIGN KEY (address_id,user_id) REFERENCES addresses(id,user_id),
    ADD INDEX idx_orders_status_date (status,created_at),
    DROP COLUMN shipping_address;

CREATE TABLE cart (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_cart_user UNIQUE (user_id),
    CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE cart_items (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    cart_id BIGINT UNSIGNED NOT NULL,
    product_id INT NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_cart_items_product UNIQUE (cart_id,product_id),
    CONSTRAINT chk_cart_items_quantity CHECK (quantity>0),
    CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES cart(id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_items_product FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_cart_items_product (product_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id INT NOT NULL,
    method ENUM('CASH_ON_DELIVERY','CARD','UPI','OTHER') NOT NULL,
    status ENUM('PENDING','PAID','FAILED','REFUNDED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    amount DECIMAL(12,2) NOT NULL,
    transaction_reference VARCHAR(150) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_payments_order UNIQUE (order_id),
    CONSTRAINT chk_payments_amount CHECK (amount>=0),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    INDEX idx_payments_status_created (status,created_at)
) ENGINE=InnoDB;

INSERT INTO payments(order_id,method,status,amount)
SELECT id,'CASH_ON_DELIVERY',
       IF(status='CANCELLED','CANCELLED','PENDING'),total
FROM orders;

ALTER TABLE users DROP COLUMN address;
