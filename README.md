# Karan Shop

A server-rendered e-commerce college project using Java 17, Jakarta Servlets/JSP, JDBC, MySQL and Apache Tomcat 10.1. It follows MVC with Servlets in `controller`, database access in `dao`, entity and view models in `model`, shared security/database helpers in `util`, and request security filters in `filter`.

## Features

- Product home page, category filtering, search, price sorting and product detail
- Registration saves customer accounts in MySQL and signs customers in after signup; login is required to browse or shop
- Logout, BCrypt password hashing and session-based authentication
- Session shopping bag with stock checks and quantity updates
- Transactional checkout, stored order history, order detail and permitted cancellation
- Demo card/UPI checkout records a paid payment and demo reference; it does not charge real money
- Profile, saved delivery address and password update
- Separate admin sign-in and session, sales dashboard and reports
- Admin product/category/inventory management, customer account controls and order status workflow
- Prepared SQL statements, request validation, CSRF tokens, output escaping and security headers
- Responsive HTML/CSS interface; no frontend framework

## Requirements

- JDK 17 or newer
- Apache Maven 3.9+
- Apache Tomcat 10.1 (Jakarta Servlet 6.0)
- MySQL 8+ (or XAMPP MySQL)

## Setup

1. For a new installation, import the complete [database.sql](./database.sql) file in MySQL or phpMyAdmin. For an existing installation, apply `database/migrations/002_admin_features.sql` if it has not already been applied, then apply `database/migrations/003_normalized_tables.sql` once, `database/migrations/004_add_storefront_products.sql` to add the sample catalog items, and `database/migrations/005_expand_categories.sql` once to add category descriptions, status and any missing categories.
2. Set database connection environment variables (or JVM properties) before starting Tomcat:

   ```text
   KARANSHOP_DB_URL=jdbc:mysql://localhost:3306/karan_shop?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
   KARANSHOP_DB_USER=your_mysql_user
   KARANSHOP_DB_PASSWORD=your_mysql_password
   ```

   The JDBC URL defaults to a local XAMPP-style MySQL server. The application requires an explicit database username and password from environment variables or JVM properties (`karanshop.db.user` and `karanshop.db.password`); credentials are not embedded in source.

3. Build the deployable WAR:

   ```sh
   mvn clean package
   ```

4. Configure the database variables in the Tomcat service environment, copy `target/karan-shop.war` to Tomcat's `webapps` directory and start Tomcat. Open `http://localhost:8080/karan-shop/`.

   To run from the project directory with the Tomcat Maven plugin (optional), configure that plugin separately; deployment of the generated WAR works with a standard Tomcat install.

## Create an administrator

The SQL seed creates `admin@karanshop.example` and `customer@karanshop.example`, both with the development-only password `KaranShop123!`. Change these sample credentials before deployment. Administrators sign in separately at `/shop?action=admin-login`. Admins can see product/customer/order totals, non-cancelled revenue, monthly sales, best sellers and low-stock products; manage categories and product visibility; review customer accounts; and advance order status through `PENDING → PROCESSING → SHIPPED → DELIVERED` or cancel eligible orders. Uploaded JPEG/PNG product images (up to 5 MB) are written to the deployed web application's `assets/uploads` directory; ensure that directory is writable by Tomcat.

## Project structure

```text
database.sql                         Normalized schema and sample data
database/migrations/                 Upgrade scripts for an existing database
src/main/java/com/karanshop/controller/  Servlet controllers
src/main/java/com/karanshop/model/       Product, user, order and report models
src/main/java/com/karanshop/dao/         JDBC repository / DAO
src/main/java/com/karanshop/util/        JDBC connection and password utilities
src/main/java/com/karanshop/filter/      Security headers filter
src/main/webapp/WEB-INF/views/       JSP views (not directly web-accessible)
src/main/webapp/assets/              Responsive CSS, JavaScript and uploaded product images
pom.xml                              Maven WAR build and dependencies
```

New passwords use BCrypt (cost 12). Existing PBKDF2 password hashes are verified during sign-in and upgraded to BCrypt after a successful login. Passwords are limited to 72 UTF-8 bytes to avoid BCrypt's silent truncation limit. Products are seeded with remote HTTPS image URLs. Admins may also use local `/assets/...` paths. Checkout in this student project records an order and address; it does not integrate a payment gateway, email delivery, or carrier tracking API.
