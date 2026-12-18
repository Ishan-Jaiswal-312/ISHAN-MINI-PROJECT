package com.smartcampus.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * ============================================================================
 * ENGINE: DBMS Engine / Utility Layer
 * ============================================================================
 * Class: DBConnection
 * Description: Singleton database connection utility class that manages JDBC
 *              connections to the MySQL database. Provides a centralized,
 *              thread-safe mechanism to obtain active database connections
 *              for all Data Access Objects (DAOs).
 *
 * Project: Smart Campus Event Transportation and Dynamic Route Recommendation System
 * Institution: KLE Technological University
 * ============================================================================
 */
public class DBConnection {

    // Database connection parameters
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String URL = "jdbc:mysql://localhost:3306/smart_campus_transport?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "";  // XAMPP MySQL default: empty password

    // Private constructor to prevent instantiation (Singleton pattern)
    private DBConnection() {
    }

    // Static initialization block to pre-load the MySQL JDBC Driver
    static {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            System.err.println("[DBMS Engine] Error loading MySQL JDBC Driver: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * Establishes and returns a new connection to the MySQL database.
     * Each calling DAO method should manage this connection within a
     * try-with-resources block to guarantee proper resource release.
     *
     * @return java.sql.Connection an active JDBC connection
     * @throws SQLException if a database access error occurs or credentials fail
     */
    public static Connection getConnection() throws SQLException {
        // Ensure the driver class is registered
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver (" + DRIVER + ") not found in classpath.", e);
        }

        // Return a fresh connection from DriverManager
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
