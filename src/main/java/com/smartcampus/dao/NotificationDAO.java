package com.smartcampus.dao;

import com.smartcampus.model.Notification;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the 'notifications' table.
 * Persists transit alerts and dispatches role-targeted announcements.
 */
public class NotificationDAO {

    /** Get all notifications, newest first */
    public List<Notification> getAllNotifications() {
        List<Notification> list = new ArrayList<>();
        String sql = "SELECT * FROM notifications ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] getAllNotifications() error: " + e.getMessage());
        }
        return list;
    }

    /** Get notifications applicable to students */
    public List<Notification> getStudentNotifications() {
        List<Notification> list = new ArrayList<>();
        String sql = "SELECT * FROM notifications WHERE target_role IN ('ALL', 'STUDENT') ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] getStudentNotifications() error: " + e.getMessage());
        }
        return list;
    }

    /** Get notifications for a specific event */
    public List<Notification> getNotificationsForEvent(int eventId) {
        List<Notification> list = new ArrayList<>();
        String sql = "SELECT * FROM notifications WHERE event_id = ? ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] getNotificationsForEvent() error: " + e.getMessage());
        }
        return list;
    }

    /** Get notifications for a specific bus */
    public List<Notification> getNotificationsForBus(int busId) {
        List<Notification> list = new ArrayList<>();
        String sql = "SELECT * FROM notifications WHERE bus_id = ? ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, busId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] getNotificationsForBus() error: " + e.getMessage());
        }
        return list;
    }

    /** Helper method to quickly emit a notification */
    public boolean emit(String title, String message, String type, Integer eventId, Integer busId, String targetRole) {
        Notification n = new Notification(title, message, type, eventId, busId, targetRole);
        return createNotification(n);
    }

    /** Save a notification to DB */
    public boolean createNotification(Notification n) {
        String sql = "INSERT INTO notifications (title, message, notification_type, event_id, bus_id, user_id, target_role, is_read) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, n.getTitle());
            ps.setString(2, n.getMessage());
            ps.setString(3, n.getNotificationType() != null ? n.getNotificationType() : "GENERAL");
            if (n.getEventId() != null && n.getEventId() > 0) ps.setInt(4, n.getEventId());
            else ps.setNull(4, Types.INTEGER);
            if (n.getBusId() != null && n.getBusId() > 0) ps.setInt(5, n.getBusId());
            else ps.setNull(5, Types.INTEGER);
            if (n.getUserId() != null && n.getUserId() > 0) ps.setInt(6, n.getUserId());
            else ps.setNull(6, Types.INTEGER);
            ps.setString(7, n.getTargetRole() != null ? n.getTargetRole() : "ALL");
            ps.setBoolean(8, n.isRead());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] createNotification() error: " + e.getMessage());
        }
        return false;
    }

    /** Mark a notification as read */
    public boolean markAsRead(int notificationId) {
        String sql = "UPDATE notifications SET is_read = TRUE WHERE notification_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, notificationId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] markAsRead() error: " + e.getMessage());
        }
        return false;
    }

    /** Count unread notifications for students */
    public int getUnreadCount() {
        String sql = "SELECT COUNT(*) FROM notifications WHERE is_read = FALSE AND target_role IN ('ALL', 'STUDENT')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            System.err.println("[NotificationDAO] getUnreadCount() error: " + e.getMessage());
        }
        return 0;
    }

    private Notification mapRow(ResultSet rs) throws SQLException {
        Notification n = new Notification();
        n.setNotificationId(rs.getInt("notification_id"));
        n.setTitle(rs.getString("title"));
        n.setMessage(rs.getString("message"));
        n.setNotificationType(rs.getString("notification_type"));
        n.setCreatedAt(rs.getTimestamp("created_at"));
        n.setRead(rs.getBoolean("is_read"));
        int eid = rs.getInt("event_id");
        if (!rs.wasNull()) n.setEventId(eid);
        int bid = rs.getInt("bus_id");
        if (!rs.wasNull()) n.setBusId(bid);
        int uid = rs.getInt("user_id");
        if (!rs.wasNull()) n.setUserId(uid);
        try {
            n.setTargetRole(rs.getString("target_role"));
        } catch (SQLException ignored) {
            n.setTargetRole("ALL");
        }
        return n;
    }
}
