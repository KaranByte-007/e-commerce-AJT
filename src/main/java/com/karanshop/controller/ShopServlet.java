package com.karanshop.controller;

import com.karanshop.dao.ShopRepository;
import com.karanshop.model.Admin;
import com.karanshop.model.Order;
import com.karanshop.model.Product;
import com.karanshop.model.User;
import com.karanshop.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import jakarta.servlet.annotation.MultipartConfig;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Base64;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@WebServlet("/shop")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 6 * 1024 * 1024)
public class ShopServlet extends HttpServlet {
    private static final String USER_KEY = "shopUser";
    private static final String ADMIN_KEY = "adminUser";
    private static final String CART_KEY = "shopCart";
    private static final String CSRF_KEY = "csrfToken";
    private final ShopRepository repository = new ShopRepository();
    private final SecureRandom random = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        request.setAttribute("csrfToken", csrfToken(request.getSession()));
        try {
            String action = request.getParameter("action");
            if (action == null || action.isBlank()) action = "home";
            switch (action) {
                case "home" -> {
                    if (requireUser(request, response) == null) return;
                    home(request, response);
                }
                case "products" -> {
                    if (requireUser(request, response) == null) return;
                    products(request, response);
                }
                case "product" -> {
                    if (requireUser(request, response) == null) return;
                    product(request, response);
                }
                case "login", "register" -> forward(request, response, action);
                case "admin-login" -> forward(request, response, "admin-login");
                case "cart" -> {
                    if (requireUser(request, response) == null) return;
                    cartView(request);
                    forward(request, response, "cart");
                }
                case "checkout" -> {
                    if (requireUser(request, response) == null) return;
                    cartView(request);
                    if (cart(request.getSession()).isEmpty()) {
                        response.sendRedirect(url(request, "cart", "error", "Your cart is empty."));
                        return;
                    }
                    forward(request, response, "checkout");
                }
                case "orders" -> {
                    User user = requireUser(request, response);
                    if (user != null) {
                        request.setAttribute("orders", repository.ordersForUser(user.id()));
                        forward(request, response, "orders");
                    }
                }
                case "order" -> orderDetail(request, response);
                case "profile" -> profile(request, response);
                case "admin" -> admin(request, response);
                case "admin-edit" -> adminEdit(request, response);
                case "admin-customer" -> adminCustomer(request, response);
                default -> {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
            }
        } catch (IllegalArgumentException ex) {
            error(request, response, HttpServletResponse.SC_BAD_REQUEST, ex.getMessage());
        } catch (SQLException ex) {
            getServletContext().log("Karan Shop database request failed", ex);
            error(request, response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "We could not load that page right now. Please try again.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String submittedToken = request.getParameter("_csrf");
        String expectedToken = csrfToken(session);
        if (submittedToken == null || !MessageDigest.isEqual(
                submittedToken.getBytes(StandardCharsets.UTF_8), expectedToken.getBytes(StandardCharsets.UTF_8))) {
            error(request, response, HttpServletResponse.SC_FORBIDDEN,
                    "Your session token expired. Refresh the page and try again.");
            return;
        }
        try {
            String action = request.getParameter("action");
            if (action == null) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            switch (action) {
                case "register" -> register(request, response);
                case "login" -> login(request, response);
                case "admin-login" -> adminLogin(request, response);
                case "logout" -> logout(request, response);
                case "admin-logout" -> adminLogout(request, response);
                case "add-to-cart" -> addToCart(request, response);
                case "update-cart" -> updateCart(request, response);
                case "remove-from-cart" -> removeFromCart(request, response);
                case "place-order" -> placeOrder(request, response);
                case "cancel-order" -> cancelOrder(request, response);
                case "update-profile" -> updateProfile(request, response);
                case "change-password" -> changePassword(request, response);
                case "save-product" -> saveProduct(request, response);
                case "delete-product" -> deleteProduct(request, response);
                case "toggle-product" -> toggleProduct(request, response);
                case "update-order" -> updateOrder(request, response);
                case "save-category" -> saveCategory(request, response);
                case "delete-category" -> deleteCategory(request, response);
                case "toggle-customer" -> toggleCustomer(request, response);
                default -> response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            }
        } catch (IllegalArgumentException ex) {
            error(request, response, HttpServletResponse.SC_BAD_REQUEST, ex.getMessage());
        } catch (IllegalStateException ex) {
            error(request, response, HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE,
                    "The upload is too large. Product images must be 5 MB or smaller.");
        } catch (SQLException ex) {
            getServletContext().log("Karan Shop database request failed", ex);
            error(request, response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The request could not be completed. Please try again.");
        }
    }

    private void home(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        request.setAttribute("categories", repository.categories());
        request.setAttribute("featuredProducts", repository.products(null, null, null, true));
        request.setAttribute("latestProducts", repository.latestProducts(8));
        request.setAttribute("bestSellerProducts", repository.bestSellerProducts(4));
        forward(request, response, "home");
    }

    private void products(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        String search = request.getParameter("q");
        String category = request.getParameter("category");
        Integer categoryId = category == null || category.isBlank() ? null : parsePositiveInt(category, "category");
        BigDecimal minPrice = optionalPrice(request.getParameter("minPrice"), "minimum price");
        BigDecimal maxPrice = optionalPrice(request.getParameter("maxPrice"), "maximum price");
        if (minPrice != null && maxPrice != null && minPrice.compareTo(maxPrice) > 0)
            throw new IllegalArgumentException("Minimum price cannot be greater than maximum price.");
        request.setAttribute("products", repository.products(search, categoryId,
                request.getParameter("sort"), false, minPrice, maxPrice));
        request.setAttribute("categories", repository.categories());
        forward(request, response, "products");
    }

    private void product(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        Product product = repository.product(parsePositiveInt(request.getParameter("id"), "product"))
                .orElse(null);
        if (product == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("product", product);
        forward(request, response, "product");
    }

    private void orderDetail(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        Admin admin = adminUser(request);
        if (admin != null) {
            if (!repository.adminIsActive(admin.id())) {
                request.getSession().invalidate();
                response.sendRedirect(url(request, "admin-login", "notice", "Please sign in as an administrator."));
                return;
            }
            int id = parsePositiveInt(request.getParameter("id"), "order");
            Order order = repository.order(id).orElse(null);
            if (order == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("order", order);
            request.setAttribute("orderLines", repository.orderLines(id));
            request.setAttribute("adminView", true);
            forward(request, response, "order");
            return;
        }
        User user = requireUser(request, response);
        if (user == null) return;
        int id = parsePositiveInt(request.getParameter("id"), "order");
        Optional<Order> order = repository.orderForUser(id, user.id());
        if (order.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("order", order.get());
        request.setAttribute("orderLines", repository.orderLines(id));
        request.setAttribute("adminView", false);
        forward(request, response, "order");
    }

    private void profile(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        User user = requireUser(request, response);
        if (user == null) return;
        request.setAttribute("user", repository.userById(user.id()).orElse(user));
        forward(request, response, "profile");
    }

    private void admin(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        if (!requireAdmin(request, response)) return;
        request.setAttribute("stats", repository.dashboardStats());
        request.setAttribute("products", repository.adminProducts());
        request.setAttribute("categories", repository.adminCategories());
        request.setAttribute("orders", repository.recentOrders(8));
        request.setAttribute("lowStockProducts", repository.lowStockProducts(5));
        request.setAttribute("customers", repository.customers());
        request.setAttribute("monthlyRevenue", repository.monthlyRevenue(12));
        request.setAttribute("bestSellers", repository.bestSellers(5));
        forward(request, response, "admin");
    }

    private void adminEdit(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        if (!requireAdmin(request, response)) return;
        request.setAttribute("categories", repository.adminCategories());
        String id = request.getParameter("id");
        if (id != null && !id.isBlank()) {
            Product product = repository.adminProduct(parsePositiveInt(id, "product")).orElse(null);
            if (product == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("editProduct", product);
        }
        forward(request, response, "admin-edit");
    }

    private void adminCustomer(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        if (!requireAdmin(request, response)) return;
        var customer = repository.customer(parsePositiveInt(request.getParameter("id"), "customer")).orElse(null);
        if (customer == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("customer", customer);
        request.setAttribute("orders", repository.ordersForUser(customer.id()));
        forward(request, response, "admin-customer");
    }

    private void register(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        String name = required(request, "name", 100);
        String email = required(request, "email", 190).toLowerCase(Locale.ROOT);
        String phone = optional(request, "phone", 30);
        char[] password = request.getParameter("password") == null ? new char[0]
                : request.getParameter("password").toCharArray();
        if (!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            forwardWithError(request, response, "register", "Enter a valid email address.");
            return;
        }
        if (!PasswordUtil.isValidLength(password)) {
            forwardWithError(request, response, "register", "Password must be at least 8 characters and no more than 72 UTF-8 bytes.");
            return;
        }
        User createdUser;
        try {
            if (repository.emailInUse(email)) {
                forwardWithError(request, response, "register", "An account with that email already exists.");
                return;
            }
            createdUser = repository.createUser(name, email, phone, PasswordUtil.hash(password));
        } catch (SQLException ex) {
            if (ex.getErrorCode() == 1062) {
                forwardWithError(request, response, "register", "An account with that email already exists.");
                return;
            }
            throw ex;
        } finally {
            java.util.Arrays.fill(password, '\0');
        }
        authenticateUser(request, response, createdUser);
    }

    private void login(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        String email = required(request, "email", 190).toLowerCase(Locale.ROOT);
        char[] password = request.getParameter("password") == null ? new char[0]
                : request.getParameter("password").toCharArray();
        Optional<User> candidate = repository.userByEmail(email);
        boolean valid;
        try {
            valid = candidate.isPresent() && PasswordUtil.verify(password, candidate.get().passwordHash());
            if (valid && PasswordUtil.needsRehash(candidate.get().passwordHash())
                    && PasswordUtil.isValidLength(password)) {
                repository.updatePassword(candidate.get().id(), PasswordUtil.hash(password));
            }
        } finally {
            java.util.Arrays.fill(password, '\0');
        }
        if (!valid) {
            forwardWithError(request, response, "login", "Email or password is incorrect.");
            return;
        }
        authenticateUser(request, response, candidate.get());
    }

    private void authenticateUser(HttpServletRequest request, HttpServletResponse response, User user)
            throws SQLException, IOException {
        HttpSession oldSession = request.getSession();
        Object existingCart = oldSession.getAttribute(CART_KEY);
        oldSession.invalidate();
        HttpSession newSession = request.getSession(true);
        newSession.setAttribute(USER_KEY, withoutPasswordHash(user));
        if (existingCart != null) newSession.setAttribute(CART_KEY, existingCart);
        Map<Integer, Integer> savedCart = repository.cartItems(user.id());
        Map<Integer, Integer> cart = cart(newSession);
        savedCart.forEach((productId, quantity) -> cart.merge(productId, quantity, Math::max));
        repository.saveCartItems(user.id(), cart);
        csrfToken(newSession);
        response.sendRedirect(request.getContextPath() + "/shop");
    }

    private void adminLogin(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        String email = required(request, "email", 190).toLowerCase(Locale.ROOT);
        char[] password = request.getParameter("password") == null ? new char[0]
                : request.getParameter("password").toCharArray();
        Optional<Admin> candidate = repository.adminByEmail(email);
        boolean valid;
        try {
            valid = candidate.isPresent() && PasswordUtil.verify(password, candidate.get().passwordHash());
            if (valid && PasswordUtil.needsRehash(candidate.get().passwordHash())
                    && PasswordUtil.isValidLength(password)) {
                repository.updateAdminPassword(candidate.get().id(), PasswordUtil.hash(password));
            }
        } finally {
            java.util.Arrays.fill(password, '\0');
        }
        if (!valid) {
            forwardWithError(request, response, "admin-login", "Admin email or password is incorrect.");
            return;
        }
        HttpSession oldSession = request.getSession();
        Object existingCart = oldSession.getAttribute(CART_KEY);
        oldSession.invalidate();
        HttpSession newSession = request.getSession(true);
        Admin admin = candidate.get();
        newSession.setAttribute(ADMIN_KEY, new Admin(admin.id(), admin.name(), admin.email(), ""));
        if (existingCart != null) newSession.setAttribute(CART_KEY, existingCart);
        csrfToken(newSession);
        response.sendRedirect(request.getContextPath() + "/shop?action=admin");
    }

    private void logout(HttpServletRequest request, HttpServletResponse response) throws IOException {
        request.getSession().invalidate();
        response.sendRedirect(request.getContextPath() + "/shop");
    }

    private void adminLogout(HttpServletRequest request, HttpServletResponse response) throws IOException {
        request.getSession().invalidate();
        response.sendRedirect(request.getContextPath() + "/shop?action=admin-login");
    }

    private void addToCart(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (requireUser(request, response) == null) return;
        Product product = repository.product(parsePositiveInt(request.getParameter("productId"), "product"))
                .orElseThrow(() -> new IllegalArgumentException("That product is no longer available."));
        int quantity = request.getParameter("quantity") == null ? 1
                : parsePositiveInt(request.getParameter("quantity"), "quantity");
        Map<Integer, Integer> cart = cart(request.getSession());
        int existing = cart.getOrDefault(product.id(), 0);
        if (quantity > product.stock() - existing)
            throw new IllegalArgumentException("Only " + product.stock() + " are available.");
        int updated = existing + quantity;
        cart.put(product.id(), updated);
        persistCart(request.getSession());
        response.sendRedirect(url(request, "cart", "notice", "Added to your cart."));
    }

    private void updateCart(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (requireUser(request, response) == null) return;
        Map<Integer, Integer> cart = cart(request.getSession());
        Map<Integer, Integer> updated = new LinkedHashMap<>();
        for (String key : request.getParameterMap().keySet()) {
            if (!key.startsWith("quantity-")) continue;
            int id = parsePositiveInt(key.substring("quantity-".length()), "product");
            int quantity;
            try {
                quantity = Integer.parseInt(request.getParameter(key));
            } catch (NumberFormatException ex) {
                throw new IllegalArgumentException("Enter a valid quantity.");
            }
            if (quantity < 0) throw new IllegalArgumentException("Quantity cannot be negative.");
            if (quantity == 0) continue;
            Product product = repository.product(id)
                    .orElseThrow(() -> new IllegalArgumentException("A product in your cart is no longer available."));
            if (quantity > product.stock())
                throw new IllegalArgumentException("Only " + product.stock() + " of " + product.name() + " are available.");
            updated.put(id, quantity);
        }
        cart.clear();
        cart.putAll(updated);
        persistCart(request.getSession());
        response.sendRedirect(url(request, "cart", "notice", "Cart updated."));
    }

    private void removeFromCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {
        if (requireUser(request, response) == null) return;
        cart(request.getSession()).remove(parsePositiveInt(request.getParameter("productId"), "product"));
        persistCart(request.getSession());
        response.sendRedirect(url(request, "cart", "notice", "Product removed from cart."));
    }

    private void placeOrder(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        User user = requireUser(request, response);
        if (user == null) return;
        Map<Integer, Integer> cart = cart(request.getSession());
        if (cart.isEmpty()) {
            response.sendRedirect(url(request, "cart", "error", "Your cart is empty."));
            return;
        }
        String address = required(request, "address", 1000);
        String paymentMethod = required(request, "paymentMethod", 16).toUpperCase(Locale.ROOT);
        if (!List.of("CARD", "UPI").contains(paymentMethod)) {
            response.sendRedirect(url(request, "checkout", "error", "Choose a valid demo payment method."));
            return;
        }
        List<int[]> items = cart.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(e -> new int[]{e.getKey(), e.getValue()}).toList();
        int orderId;
        try {
            orderId = repository.placeOrder(user, address, items, paymentMethod);
        } catch (IllegalArgumentException ex) {
            response.sendRedirect(url(request, "cart", "error", ex.getMessage()));
            return;
        }
        cart.clear();
        response.sendRedirect(request.getContextPath() + "/shop?action=order&id=" + orderId
                + "&notice=" + encode("Order placed successfully."));
    }

    private void cancelOrder(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        User user = requireUser(request, response);
        if (user == null) return;
        int id = parsePositiveInt(request.getParameter("orderId"), "order");
        boolean cancelled = repository.cancelCustomerOrder(id, user.id());
        response.sendRedirect(url(request, "orders", cancelled ? "notice" : "error",
                cancelled ? "Order cancelled." : "This order can no longer be cancelled."));
    }

    private void updateProfile(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        User user = requireUser(request, response);
        if (user == null) return;
        User updated = repository.updateProfile(user.id(), required(request, "name", 100),
                optional(request, "phone", 30), optional(request, "address", 1000));
        request.getSession().setAttribute(USER_KEY, withoutPasswordHash(updated));
        response.sendRedirect(url(request, "profile", "notice", "Profile updated."));
    }

    private void changePassword(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        User user = requireUser(request, response);
        if (user == null) return;
        char[] current = request.getParameter("currentPassword") == null ? new char[0]
                : request.getParameter("currentPassword").toCharArray();
        char[] next = request.getParameter("newPassword") == null ? new char[0]
                : request.getParameter("newPassword").toCharArray();
        boolean verified = PasswordUtil.verify(current, repository.userById(user.id())
                .orElseThrow(() -> new IllegalArgumentException("Account not found.")).passwordHash());
        java.util.Arrays.fill(current, '\0');
        if (!verified || !PasswordUtil.isValidLength(next)) {
            java.util.Arrays.fill(next, '\0');
            forwardWithError(request, response, "profile",
                    !verified ? "Current password is incorrect."
                            : "New password must be at least 8 characters and no more than 72 UTF-8 bytes.");
            return;
        }
        try {
            repository.updatePassword(user.id(), PasswordUtil.hash(next));
        } finally {
            java.util.Arrays.fill(next, '\0');
        }
        response.sendRedirect(url(request, "profile", "notice", "Password changed."));
    }

    private void saveProduct(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        if (!requireAdmin(request, response)) return;
        String name = required(request, "name", 180);
        String description = required(request, "description", 5000);
        BigDecimal price;
        int stock;
        try {
            price = new BigDecimal(required(request, "price", 20));
            stock = Integer.parseInt(required(request, "stock", 10));
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException("Enter a valid price and stock quantity.");
        }
        if (price.signum() <= 0 || price.scale() > 2 || stock < 0)
            throw new IllegalArgumentException("Price must be positive (up to two decimals) and stock cannot be negative.");
        String category = required(request, "category", 80);
        String imageUrl = optional(request, "imageUrl", 500);
        String id = request.getParameter("id");
        if (id != null && !id.isBlank() && imageUrl.isBlank()) {
            imageUrl = repository.adminProduct(parsePositiveInt(id, "product"))
                    .map(Product::imageUrl).orElse("");
        }
        Part image = request.getPart("image");
        if (image != null && image.getSize() > 0) imageUrl = saveProductImage(image);
        if (!imageUrl.isBlank() && !(imageUrl.startsWith("https://")
                || imageUrl.startsWith("/assets/") && !imageUrl.contains("..")
                && !imageUrl.contains("\\") && !imageUrl.contains("?") && !imageUrl.contains("#")))
            throw new IllegalArgumentException("Product images must use an https URL or a local /assets/ path.");
        repository.saveProduct(id == null || id.isBlank() ? null : parsePositiveInt(id, "product"),
                name, description, price, stock, imageUrl, category,
                request.getParameter("featured") != null, request.getParameter("active") != null);
        response.sendRedirect(url(request, "admin", "notice", "Product saved."));
    }

    private void deleteProduct(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (!requireAdmin(request, response)) return;
        repository.deleteProduct(parsePositiveInt(request.getParameter("productId"), "product"));
        response.sendRedirect(url(request, "admin", "notice", "Product deleted."));
    }

    private void toggleProduct(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (!requireAdmin(request, response)) return;
        int id = parsePositiveInt(request.getParameter("productId"), "product");
        boolean active = Boolean.parseBoolean(request.getParameter("active"));
        repository.setProductActive(id, active);
        response.sendRedirect(url(request, "admin", "notice",
                active ? "Product activated." : "Product deactivated."));
    }

    private void saveCategory(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (!requireAdmin(request, response)) return;
        String name = required(request, "name", 80);
        String rawDescription = request.getParameter("description");
        boolean descriptionProvided = rawDescription != null;
        String description = descriptionProvided ? required(request, "description", 500) : "";
        boolean active = request.getParameter("active") != null;
        String rawId = request.getParameter("id");
        boolean activeProvided = request.getParameter("activeField") != null
                || (rawId == null || rawId.isBlank()) && request.getParameter("active") != null;
        try {
            repository.saveCategory(rawId == null || rawId.isBlank() ? null : parsePositiveInt(rawId, "category"),
                    name, description, descriptionProvided, active, activeProvided);
        } catch (SQLException ex) {
            if (ex.getErrorCode() == 1062) throw new IllegalArgumentException("That category name already exists.");
            throw ex;
        }
        response.sendRedirect(url(request, "admin", "notice", "Category saved."));
    }

    private void deleteCategory(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (!requireAdmin(request, response)) return;
        boolean deleted = repository.deleteCategory(parsePositiveInt(request.getParameter("categoryId"), "category"));
        response.sendRedirect(url(request, "admin", deleted ? "notice" : "error",
                deleted ? "Category deleted." : "Move or remove its products before deleting this category."));
    }

    private void toggleCustomer(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (!requireAdmin(request, response)) return;
        int id = parsePositiveInt(request.getParameter("customerId"), "customer");
        boolean active = Boolean.parseBoolean(request.getParameter("active"));
        repository.setCustomerActive(id, active);
        response.sendRedirect(url(request, "admin", "notice",
                active ? "Customer account activated." : "Customer account deactivated."));
    }

    private void updateOrder(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        if (!requireAdmin(request, response)) return;
        int id = parsePositiveInt(request.getParameter("orderId"), "order");
        String status = required(request, "status", 20).toUpperCase();
        if (!List.of("PENDING", "PROCESSING", "SHIPPED", "DELIVERED", "CANCELLED").contains(status))
            throw new IllegalArgumentException("Invalid order status.");
        boolean updated = repository.updateOrderStatus(id, status);
        response.sendRedirect(url(request, "admin", updated ? "notice" : "error",
                updated ? "Order status updated." : "Order status could not be changed."));
    }

    private void cartView(HttpServletRequest request) throws SQLException {
        Map<Integer, Integer> cart = cart(request.getSession());
        List<CartLine> lines = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;
        for (var entry : new ArrayList<>(cart.entrySet())) {
            Optional<Product> product = repository.product(entry.getKey());
            if (product.isEmpty()) {
                cart.remove(entry.getKey());
                continue;
            }
            Product p = product.get();
            int quantity = entry.getValue();
            BigDecimal lineTotal = p.price().multiply(BigDecimal.valueOf(quantity));
            lines.add(new CartLine(p, quantity, lineTotal));
            subtotal = subtotal.add(lineTotal);
        }
        request.setAttribute("cartLines", lines);
        request.setAttribute("subtotal", subtotal);
        request.setAttribute("cartQuantity", cart.values().stream().mapToInt(Integer::intValue).sum());
        persistCart(request.getSession());
    }

    public record CartLine(Product product, int quantity, BigDecimal lineTotal) {
        public Product getProduct() { return product; }
        public int getQuantity() { return quantity; }
        public BigDecimal getLineTotal() { return lineTotal; }
    }

    @SuppressWarnings("unchecked")
    private Map<Integer, Integer> cart(HttpSession session) {
        Object value = session.getAttribute(CART_KEY);
        if (value == null) {
            Map<Integer, Integer> created = new LinkedHashMap<>();
            session.setAttribute(CART_KEY, created);
            return created;
        }
        return (Map<Integer, Integer>) value;
    }

    private User requireUser(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {
        User user = (User) request.getSession().getAttribute(USER_KEY);
        if (user == null) {
            response.sendRedirect(url(request, "login", "notice", "Please sign in to continue."));
            return null;
        }
        if (!repository.customerIsActive(user.id())) {
            request.getSession().invalidate();
            response.sendRedirect(url(request, "login", "notice", "This customer account is inactive."));
            return null;
        }
        return user;
    }

    private boolean requireAdmin(HttpServletRequest request, HttpServletResponse response)
            throws IOException, SQLException {
        Admin admin = adminUser(request);
        if (admin != null && repository.adminIsActive(admin.id())) return true;
        if (admin != null) request.getSession().invalidate();
        response.sendRedirect(url(request, "admin-login", "notice", "Please sign in as an administrator."));
        return false;
    }

    private Admin adminUser(HttpServletRequest request) {
        return (Admin) request.getSession().getAttribute(ADMIN_KEY);
    }

    private void persistCart(HttpSession session) throws SQLException {
        User user = (User) session.getAttribute(USER_KEY);
        if (user != null) repository.saveCartItems(user.id(), cart(session));
    }

    private User withoutPasswordHash(User user) {
        return new User(user.id(), user.name(), user.email(), user.phone(), user.address(), user.role(), "");
    }

    private String csrfToken(HttpSession session) {
        String token = (String) session.getAttribute(CSRF_KEY);
        if (token == null) {
            byte[] bytes = new byte[32];
            random.nextBytes(bytes);
            token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
            session.setAttribute(CSRF_KEY, token);
        }
        return token;
    }

    private static int parsePositiveInt(String value, String field) {
        try {
            int parsed = Integer.parseInt(value);
            if (parsed > 0) return parsed;
        } catch (NumberFormatException ignored) {
            // Report the same validation message for missing, malformed, and non-positive values.
        }
        throw new IllegalArgumentException("Enter a valid " + field + ".");
    }

    private static BigDecimal optionalPrice(String value, String field) {
        if (value == null || value.isBlank()) return null;
        try {
            BigDecimal price = new BigDecimal(value.trim());
            if (price.signum() < 0 || price.compareTo(new BigDecimal("99999999.99")) > 0
                    || price.stripTrailingZeros().scale() > 2)
                throw new IllegalArgumentException("Enter a valid " + field + ".");
            return price;
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException("Enter a valid " + field + ".");
        }
    }

    private static String required(HttpServletRequest request, String name, int maxLength) {
        String value = request.getParameter(name);
        if (value == null || value.isBlank()) throw new IllegalArgumentException("Please complete all required fields.");
        value = value.trim();
        if (value.length() > maxLength) throw new IllegalArgumentException("A form value is too long.");
        return value;
    }

    private static String optional(HttpServletRequest request, String name, int maxLength) {
        String value = request.getParameter(name);
        if (value == null || value.isBlank()) return "";
        value = value.trim();
        if (value.length() > maxLength) throw new IllegalArgumentException("A form value is too long.");
        return value;
    }

    private static String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    private String url(HttpServletRequest request, String action, String param, String value) {
        return request.getContextPath() + "/shop?action=" + encode(action) + "&" + encode(param) + "=" + encode(value);
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response,
                                  String page, String message) throws ServletException, IOException {
        request.setAttribute("errorMessage", message);
        request.setAttribute("csrfToken", csrfToken(request.getSession()));
        if ("profile".equals(page)) {
            User user = (User) request.getSession().getAttribute(USER_KEY);
            request.setAttribute("user", user);
        }
        forward(request, response, page);
    }

    private String saveProductImage(Part part) throws IOException {
        if (part.getSize() > 5L * 1024 * 1024) {
            throw new IllegalArgumentException("Product images must be 5 MB or smaller.");
        }
        String contentType = part.getContentType();
        String extension = switch (contentType == null ? "" : contentType.toLowerCase(Locale.ROOT)) {
            case "image/jpeg" -> ".jpg";
            case "image/png" -> ".png";
            default -> throw new IllegalArgumentException("Upload a JPEG or PNG product image.");
        };
        String format = extension.equals(".jpg") ? "jpeg" : "png";
        int width;
        int height;
        try (InputStream input = part.getInputStream();
             ImageInputStream imageInput = ImageIO.createImageInputStream(input)) {
            if (imageInput == null) throw new IllegalArgumentException("The selected image is invalid.");
            Iterator<ImageReader> readers = ImageIO.getImageReaders(imageInput);
            if (!readers.hasNext()) throw new IllegalArgumentException("The selected image is invalid.");
            ImageReader reader = readers.next();
            try {
                reader.setInput(imageInput, true, true);
                if (!format.equalsIgnoreCase(reader.getFormatName()))
                    throw new IllegalArgumentException("Image contents do not match the selected file type.");
                width = reader.getWidth(0);
                height = reader.getHeight(0);
            } finally {
                reader.dispose();
            }
        }
        if (width < 1 || height < 1 || (long) width * height > 25_000_000L) {
            throw new IllegalArgumentException("The selected image is invalid or too large.");
        }
        String realPath = getServletContext().getRealPath("/assets/uploads");
        if (realPath == null) throw new IOException("The application server does not expose a writable upload directory.");
        Path uploadDirectory = Path.of(realPath).toAbsolutePath().normalize();
        Files.createDirectories(uploadDirectory);
        String fileName = UUID.randomUUID() + extension;
        Path destination = uploadDirectory.resolve(fileName).normalize();
        if (!destination.getParent().equals(uploadDirectory)) throw new IOException("Invalid upload destination");
        try (InputStream input = part.getInputStream()) {
            Files.copy(input, destination);
        }
        return "/assets/uploads/" + fileName;
    }

    private void error(HttpServletRequest request, HttpServletResponse response, int status, String message)
            throws ServletException, IOException {
        response.setStatus(status);
        request.setAttribute("errorMessage", message);
        request.setAttribute("csrfToken", csrfToken(request.getSession()));
        forward(request, response, "error");
    }

    private void forward(HttpServletRequest request, HttpServletResponse response, String page)
            throws ServletException, IOException {
        request.setAttribute("headerCartCount", cart(request.getSession()).values().stream()
                .mapToInt(Integer::intValue).sum());
        request.setAttribute("adminSessionUser", adminUser(request));
        request.getRequestDispatcher("/WEB-INF/views/" + page + ".jsp").forward(request, response);
    }
}
