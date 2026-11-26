package com.karanshop.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class DBConnection {
    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/karan_shop?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException exception) {
            throw new ExceptionInInitializerError(exception);
        }
    }

    private DBConnection() { }

    public static Connection getConnection() throws SQLException {
        String url = setting("KARANSHOP_DB_URL", "karanshop.db.url", DEFAULT_URL);
        String user = setting("KARANSHOP_DB_USER", "karanshop.db.user", null);
        String password = setting("KARANSHOP_DB_PASSWORD", "karanshop.db.password", null);
        if (user == null || user.isBlank() || password == null) {
            throw new SQLException("Configure KARANSHOP_DB_USER and KARANSHOP_DB_PASSWORD "
                    + "(or matching JVM system properties) before connecting to MySQL.");
        }
        return DriverManager.getConnection(url, user, password);
    }

    private static String setting(String environmentName, String propertyName, String defaultValue) {
        String value = System.getProperty(propertyName);
        if (value == null || value.isBlank()) value = System.getenv(environmentName);
        return value == null ? defaultValue : value;
    }
}
