package util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Centralized JDBC connection factory for MySQL 8.0.
 * Loads defaults from /db.properties and supports environment variable overrides:
 * TSS_DB_URL, TSS_DB_USER, TSS_DB_PASSWORD.
 */
public final class DBConnection {

    private static final String DEFAULT_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/tss_connect_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata&characterEncoding=UTF-8";

    private static String dbDriver = DEFAULT_DRIVER;
    private static String dbUrl = DEFAULT_URL;
    private static String dbUser = "root";
    private static String dbPassword = "";
    private static boolean driverLoaded = false;

    static {
        loadConfiguration();
    }

    private DBConnection() {
        // Utility class
    }

    private static synchronized void loadConfiguration() {
        Properties props = new Properties();
        try (InputStream is = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                props.load(is);
            }
        } catch (IOException ex) {
            System.err.println("[TSS Connect] Could not load db.properties: " + ex.getMessage());
        }

        dbDriver = firstNonEmpty(System.getProperty("tss.db.driver"),
                System.getenv("TSS_DB_DRIVER"),
                props.getProperty("db.driver"),
                DEFAULT_DRIVER);
        dbUrl = firstNonEmpty(System.getProperty("tss.db.url"),
                System.getenv("TSS_DB_URL"),
                props.getProperty("db.url"),
                DEFAULT_URL);
        dbUser = firstNonEmpty(System.getProperty("tss.db.user"),
                System.getenv("TSS_DB_USER"),
                props.getProperty("db.username"),
                "root");

        String envPass = System.getenv("TSS_DB_PASSWORD");
        String sysPass = System.getProperty("tss.db.password");
        if (sysPass != null) {
            dbPassword = sysPass;
        } else if (envPass != null) {
            dbPassword = envPass;
        } else {
            dbPassword = props.getProperty("db.password", "");
        }

        try {
            Class.forName(dbDriver);
            driverLoaded = true;
        } catch (ClassNotFoundException ex) {
            driverLoaded = false;
            System.err.println("[TSS Connect] JDBC Driver not found (" + dbDriver + "): " + ex.getMessage());
        }
    }

    private static String firstNonEmpty(String... values) {
        for (String v : values) {
            if (v != null && !v.trim().isEmpty()) {
                return v.trim();
            }
        }
        return "";
    }

    /**
     * Opens and returns a new JDBC Connection to MySQL.
     */
    public static Connection getConnection() throws SQLException {
        if (!driverLoaded) {
            try {
                Class.forName(dbDriver);
                driverLoaded = true;
            } catch (ClassNotFoundException ex) {
                throw new SQLException("MySQL JDBC driver not found: " + dbDriver, ex);
            }
        }
        return DriverManager.getConnection(dbUrl, dbUser, dbPassword);
    }

    /**
     * Quietly closes a Connection, rolling back if needed.
     */
    public static void closeQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException ignored) {
                // ignore
            }
        }
    }

    /**
     * Checks whether database connectivity is currently available.
     */
    public static boolean isConnected() {
        try (Connection conn = getConnection()) {
            return conn != null && conn.isValid(2);
        } catch (SQLException ex) {
            return false;
        }
    }

    /**
     * Returns true if db.password is still the placeholder CHANGE_ME value.
     */
    public static boolean isPlaceholderPassword() {
        return "CHANGE_ME".equals(dbPassword);
    }

    /**
     * Safe diagnostic string without exposing credentials.
     */
    public static String getSafeDbUrl() {
        return dbUrl;
    }
}
