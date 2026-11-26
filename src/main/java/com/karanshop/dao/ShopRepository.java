package com.karanshop.dao;

import com.karanshop.util.DBConnection;
import com.karanshop.model.Admin;
import com.karanshop.model.BestSeller;
import com.karanshop.model.Category;
import com.karanshop.model.Customer;
import com.karanshop.model.DashboardStats;
import com.karanshop.model.MonthlyRevenue;
import com.karanshop.model.Order;
import com.karanshop.model.OrderLine;
import com.karanshop.model.Product;
import com.karanshop.model.User;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public class ShopRepository {
    private static final String PRODUCT_COLUMNS =
            "p.id,p.name,p.description,p.price,p.stock,p.image_url,p.featured,p.active,c.name AS category";

    public List<Category> categories() throws SQLException {
        List<Category> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT c.id,c.name,c.description,c.active,0 AS product_count,"
                     + "COALESCE((SELECT p.image_url FROM products p WHERE p.category_id=c.id AND p.active=1 "
                     + "AND p.image_url<>'' ORDER BY p.featured DESC,p.id LIMIT 1),'') AS image_url "
                     + "FROM categories c WHERE c.active=1 ORDER BY c.name");
             ResultSet r = s.executeQuery()) {
            while (r.next()) result.add(readCategory(r));
        }
        return result;
    }

    public List<Category> adminCategories() throws SQLException {
        List<Category> result = new ArrayList<>();
        String sql = "SELECT c.id,c.name,c.description,c.active,COUNT(p.id) AS product_count,'' AS image_url "
                + "FROM categories c LEFT JOIN products p ON p.category_id=c.id "
                + "GROUP BY c.id,c.name,c.description,c.active ORDER BY c.name";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement(sql);
             ResultSet r = s.executeQuery()) {
            while (r.next()) result.add(readCategory(r));
        }
        return result;
    }

    public List<Product> products(String search, Integer categoryId, String sort, boolean featuredOnly)
            throws SQLException {
        return products(search, categoryId, sort, featuredOnly, null, null);
    }

    public List<Product> products(String search, Integer categoryId, String sort, boolean featuredOnly,
                                  BigDecimal minPrice, BigDecimal maxPrice) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT ").append(PRODUCT_COLUMNS)
                .append(" FROM products p JOIN categories c ON c.id=p.category_id "
                        + "WHERE p.active=1 AND c.active=1");
        if (featuredOnly) sql.append(" AND p.featured=1");
        if (search != null && !search.isBlank()) sql.append(" AND (p.name LIKE ? OR p.description LIKE ?)");
        if (categoryId != null) sql.append(" AND p.category_id=?");
        if (minPrice != null) sql.append(" AND p.price>=?");
        if (maxPrice != null) sql.append(" AND p.price<=?");
        sql.append(switch (sort == null ? "" : sort) {
            case "price-asc" -> " ORDER BY p.price ASC,p.name";
            case "price-desc" -> " ORDER BY p.price DESC,p.name";
            case "name" -> " ORDER BY p.name";
            default -> " ORDER BY p.created_at DESC";
        });
        List<Product> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection(); PreparedStatement s = c.prepareStatement(sql.toString())) {
            int i = 1;
            if (search != null && !search.isBlank()) {
                s.setString(i++, "%" + search.trim() + "%");
                s.setString(i++, "%" + search.trim() + "%");
            }
            if (categoryId != null) s.setInt(i++, categoryId);
            if (minPrice != null) s.setBigDecimal(i++, minPrice);
            if (maxPrice != null) s.setBigDecimal(i, maxPrice);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(readProduct(r));
            }
        }
        return result;
    }

    public List<Product> latestProducts(int limit) throws SQLException {
        List<Product> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT " + PRODUCT_COLUMNS
                     + " FROM products p JOIN categories c ON c.id=p.category_id "
                     + "WHERE p.active=1 AND c.active=1 "
                     + "ORDER BY p.created_at DESC LIMIT ?")) {
            s.setInt(1, limit);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(readProduct(r));
            }
        }
        return result;
    }

    public List<Product> bestSellerProducts(int limit) throws SQLException {
        List<Product> result = new ArrayList<>();
        String sql = "SELECT " + PRODUCT_COLUMNS + " FROM products p "
                + "JOIN categories c ON c.id=p.category_id "
                + "JOIN (SELECT i.product_id,SUM(i.quantity) AS quantity_sold FROM order_items i "
                + "JOIN payments pm ON pm.order_id=i.order_id WHERE pm.status='PAID' "
                + "AND i.product_id IS NOT NULL GROUP BY i.product_id) sales ON sales.product_id=p.id "
                + "WHERE p.active=1 AND c.active=1 ORDER BY sales.quantity_sold DESC,p.created_at DESC LIMIT ?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement s = c.prepareStatement(sql)) {
            s.setInt(1, limit);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(readProduct(r));
            }
        }
        return result;
    }

    public Optional<Product> product(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT " + PRODUCT_COLUMNS
                     + " FROM products p JOIN categories c ON c.id=p.category_id "
                     + "WHERE p.id=? AND p.active=1 AND c.active=1")) {
            s.setInt(1, id);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(readProduct(r)) : Optional.empty();
            }
        }
    }

    public Optional<Product> adminProduct(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT " + PRODUCT_COLUMNS
                     + " FROM products p JOIN categories c ON c.id=p.category_id WHERE p.id=?")) {
            s.setInt(1, id);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(readProduct(r)) : Optional.empty();
            }
        }
    }

    public Optional<User> userByEmail(String email) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT id,name,email,phone,password_hash,"
                     + "COALESCE((SELECT address_line1 FROM addresses a WHERE a.user_id=u.id "
                     + "AND a.is_default=1 LIMIT 1),'') AS address FROM users u "
                     + "WHERE email=? AND active=1 AND NOT EXISTS "
                     + "(SELECT 1 FROM admins a WHERE a.email=u.email)")) {
            s.setString(1, email);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(readUser(r)) : Optional.empty();
            }
        }
    }

    public boolean emailInUse(String email) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT EXISTS(SELECT 1 FROM users WHERE email=?) "
                     + "OR EXISTS(SELECT 1 FROM admins WHERE email=?)")) {
            s.setString(1, email);
            s.setString(2, email);
            try (ResultSet r = s.executeQuery()) {
                return r.next() && r.getBoolean(1);
            }
        }
    }

    public User createUser(String name, String email, String phone, String hash) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement(
                     "INSERT INTO users(name,email,phone,password_hash) VALUES(?,?,?,?)",
                     Statement.RETURN_GENERATED_KEYS)) {
            s.setString(1, name);
            s.setString(2, email);
            s.setString(3, phone);
            s.setString(4, hash);
            s.executeUpdate();
            try (ResultSet keys = s.getGeneratedKeys()) {
                if (!keys.next()) throw new SQLException("Could not create user");
                return new User(keys.getInt(1), name, email, phone, "", "CUSTOMER", "");
            }
        }
    }

    public User updateProfile(int id, String name, String phone, String address) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("UPDATE users SET name=?,phone=? WHERE id=?")) {
            s.setString(1, name);
            s.setString(2, phone);
            s.setInt(3, id);
            if (s.executeUpdate() != 1) throw new SQLException("User not found");
        }
        saveDefaultAddress(id, address);
        return userById(id).orElseThrow(() -> new SQLException("User not found"));
    }

    public Optional<User> userById(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT id,name,email,phone,password_hash,"
                     + "COALESCE((SELECT address_line1 FROM addresses a WHERE a.user_id=u.id "
                     + "AND a.is_default=1 LIMIT 1),'') AS address FROM users u WHERE id=? "
                     + "AND NOT EXISTS (SELECT 1 FROM admins a WHERE a.email=u.email)")) {
            s.setInt(1, id);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(readUser(r)) : Optional.empty();
            }
        }
    }

    public Optional<Admin> adminByEmail(String email) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT id,name,email,password_hash FROM admins "
                     + "WHERE email=? AND active=1")) {
            s.setString(1, email);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(new Admin(r.getInt("id"), r.getString("name"),
                        r.getString("email"), r.getString("password_hash"))) : Optional.empty();
            }
        }
    }

    public boolean adminIsActive(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT active FROM admins WHERE id=?")) {
            s.setInt(1, id);
            try (ResultSet r = s.executeQuery()) {
                return r.next() && r.getBoolean(1);
            }
        }
    }

    private void saveDefaultAddress(int userId, String address) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int addressId = -1;
                try (PreparedStatement s = c.prepareStatement(
                        "SELECT id FROM addresses WHERE user_id=? AND is_default=1 LIMIT 1 FOR UPDATE")) {
                    s.setInt(1, userId);
                    try (ResultSet r = s.executeQuery()) {
                        if (r.next()) addressId = r.getInt(1);
                    }
                }
                if (addressId > 0) {
                    try (PreparedStatement s = c.prepareStatement(
                            "UPDATE addresses SET address_line1=? WHERE id=?")) {
                        s.setString(1, address);
                        s.setInt(2, addressId);
                        s.executeUpdate();
                    }
                } else {
                    try (PreparedStatement s = c.prepareStatement(
                            "INSERT INTO addresses(user_id,label,address_line1,is_default) VALUES(?,'Home',?,TRUE)")) {
                        s.setInt(1, userId);
                        s.setString(2, address);
                        s.executeUpdate();
                    }
                }
                c.commit();
            } catch (SQLException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public void updatePassword(int id, String hash) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("UPDATE users SET password_hash=? WHERE id=?")) {
            s.setString(1, hash);
            s.setInt(2, id);
            s.executeUpdate();
        }
    }

    public void updateAdminPassword(int id, String hash) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("UPDATE admins SET password_hash=? WHERE id=?")) {
            s.setString(1, hash);
            s.setInt(2, id);
            if (s.executeUpdate() != 1) throw new SQLException("Admin account not found");
        }
    }

    public int saveProduct(Integer id, String name, String description, BigDecimal price, int stock,
                           String imageUrl, String category, boolean featured, boolean active) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int categoryId;
                boolean categoryActive;
                try (PreparedStatement s = c.prepareStatement(
                        "SELECT id,active FROM categories WHERE name=? FOR UPDATE")) {
                    s.setString(1, category);
                    try (ResultSet r = s.executeQuery()) {
                        if (!r.next()) throw new IllegalArgumentException("Select an available category.");
                        categoryId = r.getInt("id");
                        categoryActive = r.getBoolean("active");
                    }
                }
                if (!categoryActive) {
                    if (id == null) throw new IllegalArgumentException("Select an active category.");
                    try (PreparedStatement s = c.prepareStatement(
                            "SELECT category_id FROM products WHERE id=? FOR UPDATE")) {
                        s.setInt(1, id);
                        try (ResultSet r = s.executeQuery()) {
                            if (!r.next() || r.getInt("category_id") != categoryId)
                                throw new IllegalArgumentException("Select an active category.");
                        }
                    }
                }
                if (id == null) {
                    try (PreparedStatement s = c.prepareStatement("INSERT INTO products"
                            + "(name,description,price,stock,image_url,category_id,featured,active) VALUES(?,?,?,?,?,?,?,?)",
                            Statement.RETURN_GENERATED_KEYS)) {
                        bindProduct(s, name, description, price, stock, imageUrl, categoryId, featured, active);
                        s.executeUpdate();
                        try (ResultSet keys = s.getGeneratedKeys()) {
                            if (!keys.next()) throw new SQLException("Could not create product");
                            id = keys.getInt(1);
                        }
                    }
                } else {
                    try (PreparedStatement s = c.prepareStatement("UPDATE products SET name=?,description=?,"
                            + "price=?,stock=?,image_url=?,category_id=?,featured=?,active=? WHERE id=?")) {
                        bindProduct(s, name, description, price, stock, imageUrl, categoryId, featured, active);
                        s.setInt(9, id);
                        if (s.executeUpdate() == 0) throw new SQLException("Product not found");
                    }
                }
                c.commit();
                return id;
            } catch (SQLException ex) {
                c.rollback();
                throw ex;
            } catch (RuntimeException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public void setProductActive(int id, boolean active) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("UPDATE products SET active=? WHERE id=?")) {
            s.setBoolean(1, active);
            s.setInt(2, id);
            s.executeUpdate();
        }
    }

    public void deleteProduct(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                try (PreparedStatement s = c.prepareStatement("DELETE FROM cart_items WHERE product_id=?")) {
                    s.setInt(1, id);
                    s.executeUpdate();
                }
                try (PreparedStatement s = c.prepareStatement("DELETE FROM products WHERE id=?")) {
                    s.setInt(1, id);
                    if (s.executeUpdate() != 1) throw new SQLException("Product not found");
                }
                c.commit();
            } catch (SQLException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public List<Product> adminProducts() throws SQLException {
        List<Product> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT " + PRODUCT_COLUMNS
                     + " FROM products p JOIN categories c ON c.id=p.category_id ORDER BY p.created_at DESC");
             ResultSet r = s.executeQuery()) {
            while (r.next()) result.add(readProduct(r));
        }
        return result;
    }

    public int placeOrder(User user, String address, List<int[]> cartItems, String paymentMethod)
            throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                BigDecimal total = BigDecimal.ZERO;
                List<Product> products = new ArrayList<>();
                for (int[] item : cartItems) {
                    try (PreparedStatement s = c.prepareStatement(
                            "SELECT id,name,description,price,stock,image_url,featured,active FROM products "
                                    + "WHERE id=? AND active=1 FOR UPDATE")) {
                        s.setInt(1, item[0]);
                        try (ResultSet r = s.executeQuery()) {
                            if (!r.next()) throw new IllegalArgumentException("A product in your cart is unavailable.");
                            Product p = new Product(r.getInt("id"), r.getString("name"), r.getString("description"),
                                    r.getBigDecimal("price"), r.getInt("stock"), r.getString("image_url"), "",
                                    r.getBoolean("featured"), r.getBoolean("active"));
                            if (item[1] < 1 || item[1] > p.stock())
                                throw new IllegalArgumentException("There is not enough stock for " + p.name() + ".");
                            products.add(p);
                            total = total.add(p.price().multiply(BigDecimal.valueOf(item[1])));
                        }
                    }
                }
                int orderId;
                int addressId;
                try (PreparedStatement s = c.prepareStatement(
                        "UPDATE addresses SET is_default=FALSE WHERE user_id=? AND is_default=TRUE")) {
                    s.setInt(1, user.id());
                    s.executeUpdate();
                }
                try (PreparedStatement s = c.prepareStatement(
                        "INSERT INTO addresses(user_id,label,address_line1,is_default) "
                                + "VALUES(?,'Checkout',?,TRUE)", Statement.RETURN_GENERATED_KEYS)) {
                    s.setInt(1, user.id());
                    s.setString(2, address);
                    s.executeUpdate();
                    try (ResultSet keys = s.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("Could not save shipping address");
                        addressId = keys.getInt(1);
                    }
                }
                try (PreparedStatement s = c.prepareStatement(
                        "INSERT INTO orders(user_id,address_id,total,status) VALUES(?,?,?,'PENDING')",
                        Statement.RETURN_GENERATED_KEYS)) {
                    s.setInt(1, user.id());
                    s.setInt(2, addressId);
                    s.setBigDecimal(3, total);
                    s.executeUpdate();
                    try (ResultSet keys = s.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("Could not create order");
                        orderId = keys.getInt(1);
                    }
                }
                try (PreparedStatement s = c.prepareStatement(
                        "INSERT INTO payments(order_id,method,status,amount,transaction_reference) "
                                + "VALUES(?,?,'PAID',?,?)")) {
                    s.setInt(1, orderId);
                    s.setString(2, paymentMethod);
                    s.setBigDecimal(3, total);
                    s.setString(4, "DEMO-" + UUID.randomUUID());
                    s.executeUpdate();
                }
                for (int i = 0; i < products.size(); i++) {
                    Product p = products.get(i);
                    int quantity = cartItems.get(i)[1];
                    try (PreparedStatement s = c.prepareStatement(
                            "INSERT INTO order_items(order_id,product_id,product_name,quantity,unit_price) "
                                    + "VALUES(?,?,?,?,?)")) {
                        s.setInt(1, orderId);
                        s.setInt(2, p.id());
                        s.setString(3, p.name());
                        s.setInt(4, quantity);
                        s.setBigDecimal(5, p.price());
                        s.executeUpdate();
                    }
                    try (PreparedStatement s = c.prepareStatement(
                            "UPDATE products SET stock=stock-? WHERE id=? AND stock>=?")) {
                        s.setInt(1, quantity);
                        s.setInt(2, p.id());
                        s.setInt(3, quantity);
                        if (s.executeUpdate() != 1) throw new IllegalArgumentException("Product stock changed. Please review your cart.");
                    }
                }
                try (PreparedStatement s = c.prepareStatement("DELETE ci FROM cart_items ci "
                        + "JOIN cart ca ON ca.id=ci.cart_id WHERE ca.user_id=?")) {
                    s.setInt(1, user.id());
                    s.executeUpdate();
                }
                c.commit();
                return orderId;
            } catch (SQLException | RuntimeException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public List<Order> ordersForUser(int userId) throws SQLException {
        return readOrders("WHERE o.user_id=? ORDER BY o.created_at DESC", userId);
    }

    public List<Order> allOrders() throws SQLException {
        return readOrders("ORDER BY o.created_at DESC", null);
    }

    public Map<Integer, Integer> cartItems(int userId) throws SQLException {
        Map<Integer, Integer> result = new LinkedHashMap<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT ci.product_id,ci.quantity FROM cart_items ci "
                     + "JOIN cart ca ON ca.id=ci.cart_id WHERE ca.user_id=?")) {
            s.setInt(1, userId);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.put(r.getInt("product_id"), r.getInt("quantity"));
            }
        }
        return result;
    }

    public void saveCartItems(int userId, Map<Integer, Integer> items) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                int cartId;
                try (PreparedStatement s = c.prepareStatement("INSERT INTO cart(user_id) VALUES(?) "
                        + "ON DUPLICATE KEY UPDATE id=LAST_INSERT_ID(id)", Statement.RETURN_GENERATED_KEYS)) {
                    s.setInt(1, userId);
                    s.executeUpdate();
                    try (ResultSet keys = s.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("Could not save cart");
                        cartId = keys.getInt(1);
                    }
                }
                try (PreparedStatement s = c.prepareStatement("DELETE FROM cart_items WHERE cart_id=?")) {
                    s.setInt(1, cartId);
                    s.executeUpdate();
                }
                try (PreparedStatement s = c.prepareStatement(
                        "INSERT INTO cart_items(cart_id,product_id,quantity) VALUES(?,?,?)")) {
                    for (var item : items.entrySet()) {
                        if (item.getValue() < 1) continue;
                        s.setInt(1, cartId);
                        s.setInt(2, item.getKey());
                        s.setInt(3, item.getValue());
                        s.addBatch();
                    }
                    s.executeBatch();
                }
                c.commit();
            } catch (SQLException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public Optional<Order> orderForUser(int orderId, int userId) throws SQLException {
        return readOrder("WHERE o.id=? AND o.user_id=?", orderId, userId);
    }

    public Optional<Order> order(int orderId) throws SQLException {
        return readOrder("WHERE o.id=?", orderId, null);
    }

    public List<OrderLine> orderLines(int orderId) throws SQLException {
        List<OrderLine> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT i.product_name,i.quantity,i.unit_price,"
                     + "COALESCE(p.image_url,'') AS image_url FROM order_items i "
                     + "LEFT JOIN products p ON p.id=i.product_id WHERE i.order_id=? ORDER BY i.id")) {
            s.setInt(1, orderId);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) {
                    BigDecimal price = r.getBigDecimal("unit_price");
                    int quantity = r.getInt("quantity");
                    result.add(new OrderLine(r.getString("product_name"), quantity, price,
                            price.multiply(BigDecimal.valueOf(quantity)), r.getString("image_url")));
                }
            }
        }
        return result;
    }

    public boolean cancelCustomerOrder(int orderId, int userId) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                boolean cancelled = changeOrderStatus(c, orderId, userId, "CANCELLED", true);
                c.commit();
                return cancelled;
            } catch (SQLException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public boolean updateOrderStatus(int orderId, String status) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                boolean changed = changeOrderStatus(c, orderId, null, status, false);
                c.commit();
                return changed;
            } catch (SQLException | RuntimeException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    private boolean changeOrderStatus(Connection c, int orderId, Integer userId, String status,
                                      boolean customerCancel) throws SQLException {
        String sql = "SELECT status FROM orders WHERE id=?" + (userId == null ? "" : " AND user_id=?") + " FOR UPDATE";
        String oldStatus;
        try (PreparedStatement s = c.prepareStatement(sql)) {
            s.setInt(1, orderId);
            if (userId != null) s.setInt(2, userId);
            try (ResultSet r = s.executeQuery()) {
                if (!r.next()) return false;
                oldStatus = r.getString(1);
            }
        }
        if ("CANCELLED".equals(oldStatus) || "DELIVERED".equals(oldStatus)) return false;
        boolean allowed = switch (oldStatus) {
            case "PENDING" -> "PROCESSING".equals(status) || "CANCELLED".equals(status);
            case "PROCESSING" -> "SHIPPED".equals(status) || "CANCELLED".equals(status);
            case "SHIPPED" -> "DELIVERED".equals(status);
            default -> false;
        };
        if (!allowed || customerCancel && !"PENDING".equals(oldStatus)) return false;
        if ("CANCELLED".equals(status)) {
            try (PreparedStatement s = c.prepareStatement("UPDATE products p JOIN order_items i "
                    + "ON i.product_id=p.id SET p.stock=p.stock+i.quantity WHERE i.order_id=?")) {
                s.setInt(1, orderId);
                s.executeUpdate();
            }
        }
        try (PreparedStatement s = c.prepareStatement("UPDATE orders SET status=? WHERE id=?")) {
            s.setString(1, status);
            s.setInt(2, orderId);
            boolean changed = s.executeUpdate() == 1;
            if (changed && "CANCELLED".equals(status)) {
                try (PreparedStatement payment = c.prepareStatement(
                        "UPDATE payments SET status=CASE WHEN status='PAID' THEN 'REFUNDED' ELSE 'CANCELLED' END "
                                + "WHERE order_id=? AND status IN ('PENDING','PAID')")) {
                    payment.setInt(1, orderId);
                    payment.executeUpdate();
                }
            }
            return changed;
        }
    }

    private List<Order> readOrders(String clause, Integer userId) throws SQLException {
        List<Order> result = new ArrayList<>();
        String sql = "SELECT o.id,o.total,o.status,o.created_at,a.address_line1 AS shipping_address,u.name,u.email,"
                + "COALESCE(p.method,'') AS payment_method,COALESCE(p.status,'') AS payment_status,"
                + "COALESCE(p.transaction_reference,'') AS payment_reference FROM orders o "
                + "JOIN users u ON u.id=o.user_id JOIN addresses a ON a.id=o.address_id "
                + "LEFT JOIN payments p ON p.order_id=o.id " + clause;
        try (Connection c = DBConnection.getConnection(); PreparedStatement s = c.prepareStatement(sql)) {
            if (userId != null) s.setInt(1, userId);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(readOrder(r));
            }
        }
        return result;
    }

    private Optional<Order> readOrder(String clause, int id, Integer userId) throws SQLException {
        String sql = "SELECT o.id,o.total,o.status,o.created_at,a.address_line1 AS shipping_address,u.name,u.email,"
                + "COALESCE(p.method,'') AS payment_method,COALESCE(p.status,'') AS payment_status,"
                + "COALESCE(p.transaction_reference,'') AS payment_reference FROM orders o "
                + "JOIN users u ON u.id=o.user_id JOIN addresses a ON a.id=o.address_id "
                + "LEFT JOIN payments p ON p.order_id=o.id " + clause;
        try (Connection c = DBConnection.getConnection(); PreparedStatement s = c.prepareStatement(sql)) {
            s.setInt(1, id);
            if (userId != null) s.setInt(2, userId);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(readOrder(r)) : Optional.empty();
            }
        }
    }

    private static Product readProduct(ResultSet r) throws SQLException {
        return new Product(r.getInt("id"), r.getString("name"), r.getString("description"),
                r.getBigDecimal("price"), r.getInt("stock"), r.getString("image_url"), r.getString("category"),
                r.getBoolean("featured"), r.getBoolean("active"));
    }

    private static Category readCategory(ResultSet r) throws SQLException {
        return new Category(r.getInt("id"), r.getString("name"), r.getString("description"),
                r.getBoolean("active"), r.getLong("product_count"), r.getString("image_url"));
    }

    private static User readUser(ResultSet r) throws SQLException {
        return new User(r.getInt("id"), r.getString("name"), r.getString("email"), r.getString("phone"),
                r.getString("address"), "CUSTOMER", r.getString("password_hash"));
    }

    private static Order readOrder(ResultSet r) throws SQLException {
        return new Order(r.getInt("id"), r.getBigDecimal("total"), r.getString("status"),
                r.getTimestamp("created_at").toLocalDateTime().toString().replace('T', ' '),
                r.getString("shipping_address"), r.getString("name"), r.getString("email"),
                r.getString("payment_method"), r.getString("payment_status"), r.getString("payment_reference"));
    }

    private static void bindProduct(PreparedStatement s, String name, String description, BigDecimal price,
                                    int stock, String imageUrl, int categoryId, boolean featured,
                                    boolean active) throws SQLException {
        s.setString(1, name);
        s.setString(2, description);
        s.setBigDecimal(3, price);
        s.setInt(4, stock);
        s.setString(5, imageUrl);
        s.setInt(6, categoryId);
        s.setBoolean(7, featured);
        s.setBoolean(8, active);
    }

    public DashboardStats dashboardStats() throws SQLException {
        String sql = "SELECT (SELECT COUNT(*) FROM products WHERE active=1) AS products,"
                + "(SELECT COUNT(*) FROM users u WHERE active=1 AND NOT EXISTS "
                + "(SELECT 1 FROM admins a WHERE a.email=u.email)) AS customers,"
                + "(SELECT COUNT(*) FROM orders) AS orders,"
                + "(SELECT COALESCE(SUM(amount),0) FROM payments WHERE status='PAID') AS revenue";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement(sql);
             ResultSet r = s.executeQuery()) {
            if (!r.next()) throw new SQLException("Could not load dashboard totals");
            return new DashboardStats(r.getLong("products"), r.getLong("customers"),
                    r.getLong("orders"), r.getBigDecimal("revenue"));
        }
    }

    public List<Product> lowStockProducts(int threshold) throws SQLException {
        List<Product> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT " + PRODUCT_COLUMNS
                     + " FROM products p JOIN categories c ON c.id=p.category_id "
                     + "WHERE p.active=1 AND p.stock<=? ORDER BY p.stock,p.name")) {
            s.setInt(1, threshold);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(readProduct(r));
            }
        }
        return result;
    }

    public List<MonthlyRevenue> monthlyRevenue(int months) throws SQLException {
        List<MonthlyRevenue> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT DATE_FORMAT(o.created_at,'%Y-%m') AS month,"
                     + "COALESCE(SUM(p.amount),0) AS revenue FROM orders o "
                     + "JOIN payments p ON p.order_id=o.id WHERE p.status='PAID' "
                     + "AND o.created_at>=DATE_SUB(CURRENT_DATE, INTERVAL ? MONTH) "
                     + "GROUP BY DATE_FORMAT(o.created_at,'%Y-%m') ORDER BY month")) {
            s.setInt(1, months);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(new MonthlyRevenue(r.getString("month"), r.getBigDecimal("revenue")));
            }
        }
        return result;
    }

    public List<BestSeller> bestSellers(int limit) throws SQLException {
        List<BestSeller> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT i.product_name,"
                     + "SUM(i.quantity) AS quantity_sold,SUM(i.quantity*i.unit_price) AS revenue "
                     + "FROM order_items i JOIN orders o ON o.id=i.order_id "
                     + "JOIN payments p ON p.order_id=o.id WHERE p.status='PAID' "
                     + "GROUP BY i.product_name ORDER BY quantity_sold DESC,revenue DESC LIMIT ?")) {
            s.setInt(1, limit);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(new BestSeller(r.getString("product_name"),
                        r.getLong("quantity_sold"), r.getBigDecimal("revenue")));
            }
        }
        return result;
    }

    public List<Customer> customers() throws SQLException {
        List<Customer> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT u.id,u.name,u.email,u.phone,"
                     + "COALESCE((SELECT address_line1 FROM addresses a WHERE a.user_id=u.id "
                     + "AND a.is_default=1 LIMIT 1),'') AS address,u.active,u.created_at FROM users u "
                     + "WHERE NOT EXISTS (SELECT 1 FROM admins a WHERE a.email=u.email) ORDER BY u.created_at DESC");
             ResultSet r = s.executeQuery()) {
            while (r.next()) result.add(readCustomer(r));
        }
        return result;
    }

    public Optional<Customer> customer(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT u.id,u.name,u.email,u.phone,"
                     + "COALESCE((SELECT address_line1 FROM addresses a WHERE a.user_id=u.id "
                     + "AND a.is_default=1 LIMIT 1),'') AS address,u.active,u.created_at FROM users u WHERE u.id=? "
                     + "AND NOT EXISTS (SELECT 1 FROM admins a WHERE a.email=u.email)")) {
            s.setInt(1, id);
            try (ResultSet r = s.executeQuery()) {
                return r.next() ? Optional.of(readCustomer(r)) : Optional.empty();
            }
        }
    }

    public void setCustomerActive(int id, boolean active) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("UPDATE users SET active=? "
                     +                      "WHERE id=? AND NOT EXISTS (SELECT 1 FROM admins a WHERE a.email=users.email)")) {
            s.setBoolean(1, active);
            s.setInt(2, id);
            if (s.executeUpdate() != 1) throw new SQLException("Customer not found");
        }
    }

    public boolean customerIsActive(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT active FROM users WHERE id=? "
                     + "AND NOT EXISTS (SELECT 1 FROM admins a WHERE a.email=users.email)")) {
            s.setInt(1, id);
            try (ResultSet r = s.executeQuery()) {
                return r.next() && r.getBoolean(1);
            }
        }
    }

    public int saveCategory(Integer id, String name, String description, boolean descriptionProvided,
                            boolean active, boolean activeProvided) throws SQLException {
        String sql = id == null
                ? "INSERT INTO categories(name,description,active) VALUES(?,?,?)"
                : "UPDATE categories SET name=?,description=IF(?,?,description),"
                        + "active=IF(?,?,active) WHERE id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = id == null
                     ? c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS) : c.prepareStatement(sql)) {
            s.setString(1, name);
            if (id == null) {
                s.setString(2, descriptionProvided ? description : "");
                s.setBoolean(3, activeProvided ? active : true);
            } else {
                s.setBoolean(2, descriptionProvided);
                s.setString(3, description);
                s.setBoolean(4, activeProvided);
                s.setBoolean(5, active);
                s.setInt(6, id);
            }
            if (s.executeUpdate() != 1) throw new SQLException("Category not found");
            if (id != null) return id;
            try (ResultSet keys = s.getGeneratedKeys()) {
                if (!keys.next()) throw new SQLException("Could not create category");
                return keys.getInt(1);
            }
        }
    }

    public boolean deleteCategory(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                try (PreparedStatement check = c.prepareStatement(
                        "SELECT id FROM products WHERE category_id=? LIMIT 1")) {
                    check.setInt(1, id);
                    try (ResultSet r = check.executeQuery()) {
                        if (r.next()) {
                            c.rollback();
                            return false;
                        }
                    }
                }
                try (PreparedStatement delete = c.prepareStatement("DELETE FROM categories WHERE id=?")) {
                    delete.setInt(1, id);
                    boolean deleted = delete.executeUpdate() == 1;
                    c.commit();
                    return deleted;
                }
            } catch (SQLException ex) {
                c.rollback();
                if ("23000".equals(ex.getSQLState())) return false;
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    public List<Order> recentOrders(int limit) throws SQLException {
        List<Order> result = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT o.id,o.total,o.status,o.created_at,"
                     + "a.address_line1 AS shipping_address,u.name,u.email,COALESCE(p.method,'') AS payment_method,"
                     + "COALESCE(p.status,'') AS payment_status,COALESCE(p.transaction_reference,'') AS payment_reference "
                     + "FROM orders o JOIN users u ON u.id=o.user_id JOIN addresses a ON a.id=o.address_id "
                     + "LEFT JOIN payments p ON p.order_id=o.id "
                     + "ORDER BY o.created_at DESC LIMIT ?")) {
            s.setInt(1, limit);
            try (ResultSet r = s.executeQuery()) {
                while (r.next()) result.add(readOrder(r));
            }
        }
        return result;
    }

    private static Customer readCustomer(ResultSet r) throws SQLException {
        return new Customer(r.getInt("id"), r.getString("name"), r.getString("email"), r.getString("phone"),
                r.getString("address"), r.getBoolean("active"),
                r.getTimestamp("created_at").toLocalDateTime().toString().replace('T', ' '));
    }
}













