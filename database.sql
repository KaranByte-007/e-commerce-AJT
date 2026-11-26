CREATE DATABASE IF NOT EXISTS karan_shop
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE karan_shop;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(190) NOT NULL,
    phone VARCHAR(30) NOT NULL DEFAULT '',
    password_hash VARCHAR(255) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_users_email UNIQUE (email),
    INDEX idx_users_active_created (active, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS admins (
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

CREATE TABLE IF NOT EXISTS categories (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(80) NOT NULL,
    description VARCHAR(500) NOT NULL DEFAULT '',
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_categories_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_id INT UNSIGNED NOT NULL,
    name VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT UNSIGNED NOT NULL DEFAULT 0,
    image_url VARCHAR(500) NOT NULL DEFAULT '',
    featured BOOLEAN NOT NULL DEFAULT FALSE,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT chk_products_price CHECK (price > 0),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id),
    INDEX idx_products_listing (active, created_at),
    INDEX idx_products_category (category_id, active),
    INDEX idx_products_stock (active, stock)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS addresses (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    label VARCHAR(50) NOT NULL DEFAULT 'Home',
    address_line1 VARCHAR(1000) NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_addresses_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_addresses_id_user UNIQUE (id,user_id),
    INDEX idx_addresses_user_default (user_id, is_default)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cart (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_cart_user UNIQUE (user_id),
    CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cart_items (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    cart_id BIGINT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_cart_items_product UNIQUE (cart_id, product_id),
    CONSTRAINT chk_cart_items_quantity CHECK (quantity > 0),
    CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES cart(id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_items_product FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_cart_items_product (product_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    address_id BIGINT UNSIGNED NOT NULL,
    total DECIMAL(12,2) NOT NULL,
    status ENUM('PENDING', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED')
        NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT chk_orders_total CHECK (total >= 0),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_orders_address_user FOREIGN KEY (address_id,user_id) REFERENCES addresses(id,user_id),
    INDEX idx_orders_user_date (user_id, created_at),
    INDEX idx_orders_status_date (status, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_items (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NULL,
    product_name VARCHAR(180) NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_items_unit_price CHECK (unit_price >= 0),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    INDEX idx_order_items_order (order_id),
    INDEX idx_order_items_product (product_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    method ENUM('CASH_ON_DELIVERY', 'CARD', 'UPI', 'OTHER') NOT NULL,
    status ENUM('PENDING', 'PAID', 'FAILED', 'REFUNDED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    amount DECIMAL(12,2) NOT NULL,
    transaction_reference VARCHAR(150) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_payments_order UNIQUE (order_id),
    CONSTRAINT chk_payments_amount CHECK (amount >= 0),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    INDEX idx_payments_status_created (status, created_at)
) ENGINE=InnoDB;

INSERT INTO categories(name,description,active) VALUES
    ('Home & Living','Thoughtful everyday pieces for a comfortable home.',TRUE),
    ('Work Essentials','Practical tools and accessories for focused work.',TRUE),
    ('Accessories','Finishing touches for daily use and personal style.',TRUE),
    ('Kitchen','Useful essentials for preparing and storing food.',TRUE),
    ('Electronics','Reliable everyday electronics for work and home.',TRUE),
    ('Fashion','Versatile clothing and style essentials for everyday wear.',TRUE),
    ('Footwear','Comfortable footwear for daily routines and special plans.',TRUE),
    ('Bags & Backpacks','Everyday bags and backpacks for work, school and travel.',TRUE),
    ('Beauty & Personal Care','Personal care and beauty essentials for everyday routines.',TRUE),
    ('Sports & Fitness','Equipment and accessories to support active routines.',TRUE),
    ('Books & Stationery','Books, writing tools and stationery for learning and ideas.',TRUE),
    ('Home Decor','Decorative details to make a space feel personal.',TRUE),
    ('Kitchen & Dining','Cookware, serveware and dining pieces for shared meals.',TRUE),
    ('Travel Essentials','Useful travel accessories for easier journeys.',TRUE),
    ('Watches','Timepieces for everyday use and considered occasions.',TRUE),
    ('Toys & Games','Playful toys and games for fun at home and on the go.',TRUE),
    ('Mobile Accessories','Chargers, cases and useful add-ons for mobile devices.',TRUE),
    ('Computer Accessories','Helpful accessories for computers and workstations.',TRUE),
    ('Storage & Organization','Simple solutions for keeping everyday spaces organized.',TRUE)
ON DUPLICATE KEY UPDATE name=VALUES(name);

-- Demo password for both sample accounts: KaranShop123!
-- These are development-only credentials; replace them before any public deployment.
INSERT INTO users(name,email,phone,password_hash) VALUES
    ('Demo Customer','customer@karanshop.example','', '$2a$12$GZND3IHOLWB8vFgxKFkDy.plIh.dlXCjaYx9vuLekojegywEa0BgO')
ON DUPLICATE KEY UPDATE email=VALUES(email);

INSERT INTO admins(name,email,password_hash) VALUES
    ('Shop Administrator','admin@karanshop.example',
     '$2a$12$GZND3IHOLWB8vFgxKFkDy.plIh.dlXCjaYx9vuLekojegywEa0BgO')
ON DUPLICATE KEY UPDATE email=VALUES(email);

INSERT INTO addresses(user_id,label,address_line1,is_default)
SELECT u.id,'Home','12 Example Street, Sample City',TRUE
FROM users u
WHERE u.email='customer@karanshop.example'
  AND NOT EXISTS (SELECT 1 FROM addresses a WHERE a.user_id=u.id);

INSERT INTO products(category_id,name,description,price,stock,image_url,featured)
SELECT c.id, p.name, p.description, p.price, p.stock, p.image_url, p.featured
FROM (
    SELECT 'Home & Living' AS category, 'Everyday Ceramic Mug' AS name,
           'A comfortable, sturdy stoneware mug for slow mornings and desk-side coffee.' AS description,
           449.00 AS price, 24 AS stock,
           'https://images.unsplash.com/photo-1514228742587-6b1558fcca3d?auto=format&fit=crop&w=900&q=85' AS image_url,
           TRUE AS featured
    UNION ALL SELECT 'Work Essentials','Canvas Desk Organizer',
           'Keep the small things in their place with a simple, durable cotton canvas organizer.',
           699.00,18,'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Accessories','Classic Cotton Tote',
           'A roomy everyday tote made for errands, books and everything in between.',
           599.00,32,'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Kitchen','Oak Serving Board',
           'A practical serving board in a warm natural finish. Hand wash and dry after use.',
           1199.00,12,'https://images.unsplash.com/photo-1603199506016-b9a594b593c0?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Home & Living','Soft Woven Cushion Cover',
           'A textured cushion cover in a neutral tone, designed to sit comfortably in any room.',
           899.00,15,'https://images.unsplash.com/photo-1584100936595-c0654b55a2e2?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Work Essentials','Minimal Notebook Set',
           'A set of two thoughtfully simple notebooks for plans, lists and notes.',
           349.00,40,'https://images.unsplash.com/photo-1531346878377-a5be20888e57?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Kitchen','Insulated Steel Water Bottle',
           'A reusable insulated bottle designed to keep drinks close at hand throughout the day.',
           549.00,26,'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Work Essentials','Adjustable Desk Lamp',
           'A clean-lined desk lamp with an adjustable head for focused reading and work.',
           1299.00,11,'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Work Essentials','Undated Weekly Planner',
           'An undated planner with space for priorities, notes and a flexible weekly plan.',
           399.00,35,'https://images.unsplash.com/photo-1517842645767-c639042777db?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Accessories','Portable Bluetooth Speaker',
           'A compact wireless speaker for clear everyday listening at home or on the go.',
           1799.00,9,'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Accessories','Everyday Travel Backpack',
           'A practical carry-all backpack with a roomy main compartment and simple profile.',
           2199.00,14,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Accessories','Classic Frame Sunglasses',
           'Lightweight everyday sunglasses with a timeless frame and comfortable fit.',
           999.00,18,'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Home & Living','Terracotta Table Planter',
           'A simple planter to bring a little greenery to a shelf, desk or windowsill.',
           749.00,16,'https://images.unsplash.com/photo-1485955900006-10f4d324d411?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Home & Living','Soft Cotton Throw',
           'A soft, easy-layer throw for a sofa, reading chair or the end of a bed.',
           1599.00,10,'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Kitchen','Glass Storage Jar Set',
           'A set of reusable glass jars that keeps pantry staples neat and easy to reach.',
           699.00,22,'https://images.unsplash.com/photo-1603199506016-b9a594b593c0?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Accessories','Leather Card Holder',
           'A slim everyday card holder that keeps essential cards together without bulk.',
           799.00,20,'https://images.unsplash.com/photo-1627123424574-724758594e93?auto=format&fit=crop&w=900&q=85',FALSE
) AS p
JOIN categories c ON c.name=p.category
WHERE NOT EXISTS (SELECT 1 FROM products existing WHERE existing.name=p.name);
