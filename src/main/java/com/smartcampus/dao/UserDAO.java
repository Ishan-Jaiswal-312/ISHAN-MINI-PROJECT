package com.smartcampus.dao;

import com.smartcampus.model.User;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the 'users' table.
 * All database operations for User authentication and registration.
 * Uses PreparedStatements to prevent SQL injection and SHA-256 password hashing.
 */
public class UserDAO {

    /**
     * Authenticate a user by username and password.
     * The password is encrypted as SHA-256 in MySQL.
     * Checks if the user is approved.
     *
     * @param username  Username entered
     * @param password  Plain-text password
     * @return User object if credentials match and account is approved, null otherwise
     */
    public User authenticate(String identifier, String password) {
        String sql = "SELECT * FROM users WHERE (username = ? OR srn = ? OR email = ?) AND password = SHA2(?, 256) AND approved = TRUE";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            String id = identifier != null ? identifier.trim() : "";
            ps.setString(1, id);
            ps.setString(2, id.toUpperCase());
            ps.setString(3, id);
            ps.setString(4, password);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] authenticate() error: " + e.getMessage());
        }
        return null;
    }

    /**
     * Register a new student account.
     */
    public boolean registerStudent(String username, String password, String fullName, String email, String srn) {
        String sql = "INSERT INTO users (username, password, role, full_name, email, srn, approved) " +
                     "VALUES (?, SHA2(?, 256), 'STUDENT', ?, ?, ?, TRUE)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username.trim());
            ps.setString(2, password);
            ps.setString(3, fullName.trim());
            ps.setString(4, email.trim());
            ps.setString(5, srn != null ? srn.trim().toUpperCase() : null);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO] registerStudent() error: " + e.getMessage());
        }
        return false;
    }

    /**
     * Register a new coordinator account (Admin approved by default or flagged).
     */
    public boolean registerCoordinator(String username, String password, String fullName, String email) {
        String sql = "INSERT INTO users (username, password, role, full_name, email, srn, approved) " +
                     "VALUES (?, SHA2(?, 256), 'COORDINATOR', ?, ?, NULL, TRUE)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username.trim());
            ps.setString(2, password);
            ps.setString(3, fullName.trim());
            ps.setString(4, email.trim());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO] registerCoordinator() error: " + e.getMessage());
        }
        return false;
    }

    public boolean isUsernameTaken(String username) {
        String sql = "SELECT 1 FROM users WHERE username = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] isUsernameTaken() error: " + e.getMessage());
        }
        return false;
    }

    public boolean isEmailTaken(String email) {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] isEmailTaken() error: " + e.getMessage());
        }
        return false;
    }

    public boolean isSrnTaken(String srn) {
        if (srn == null || srn.trim().isEmpty()) return false;
        String sql = "SELECT 1 FROM users WHERE srn = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, srn.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] isSrnTaken() error: " + e.getMessage());
        }
        return false;
    }

    public User getUserById(int userId) {
        String sql = "SELECT * FROM users WHERE user_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] getUserById() error: " + e.getMessage());
        }
        return null;
    }

    public List<User> getAllStudents() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'STUDENT' ORDER BY full_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[UserDAO] getAllStudents() error: " + e.getMessage());
        }
        return list;
    }

    public List<User> getAllCoordinators() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'COORDINATOR' ORDER BY full_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[UserDAO] getAllCoordinators() error: " + e.getMessage());
        }
        return list;
    }

    public boolean deleteUser(int userId) {
        String sql = "DELETE FROM users WHERE user_id = ? AND role != 'ADMIN'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO] deleteUser() error: " + e.getMessage());
        }
        return false;
    }

    public boolean approveUser(int userId) {
        String sql = "UPDATE users SET approved = TRUE WHERE user_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO] approveUser() error: " + e.getMessage());
        }
        return false;
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("user_id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setRole(rs.getString("role"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        try {
            u.setSrn(rs.getString("srn"));
            u.setApproved(rs.getBoolean("approved"));
        } catch (SQLException ignored) {
            u.setApproved(true);
        }
        return u;
    }
}
