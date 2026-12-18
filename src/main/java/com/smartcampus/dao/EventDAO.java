package com.smartcampus.dao;

import com.smartcampus.model.Event;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ENGINE: DBMS
 * Data Access Object for the 'events' table.
 * Manages CRUD operations for campus events.
 */
public class EventDAO {

    /**
     * Get all active events (status = 'ACTIVE').
     * Only active events are shown to students.
     */
    public List<Event> getAllActiveEvents() {
        List<Event> list = new ArrayList<>();
        String sql = "SELECT * FROM events WHERE status='ACTIVE' ORDER BY event_date ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[EventDAO] getAllActiveEvents() error: " + e.getMessage());
        }
        return list;
    }

    /**
     * Get all events regardless of status (for admin view).
     */
    public List<Event> getAllEvents() {
        List<Event> list = new ArrayList<>();
        String sql = "SELECT * FROM events ORDER BY event_date ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[EventDAO] getAllEvents() error: " + e.getMessage());
        }
        return list;
    }

    /**
     * Get a single event by its ID.
     */
    public Event getEventById(int eventId) {
        String sql = "SELECT * FROM events WHERE event_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO] getEventById() error: " + e.getMessage());
        }
        return null;
    }

    /**
     * Insert a new event into the database.
     */
    public boolean createEvent(Event event) {
        String sql = "INSERT INTO events (event_name, description, venue, event_date, event_time) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, event.getEventName());
            ps.setString(2, event.getDescription());
            ps.setString(3, event.getVenue());
            ps.setDate(4, event.getEventDate());
            ps.setString(5, event.getEventTime());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[EventDAO] createEvent() error: " + e.getMessage());
        }
        return false;
    }

    /**
     * Update an existing event's details.
     */
    public boolean updateEvent(Event event) {
        String sql = "UPDATE events SET event_name=?, description=?, venue=?, event_date=?, event_time=? WHERE event_id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, event.getEventName());
            ps.setString(2, event.getDescription());
            ps.setString(3, event.getVenue());
            ps.setDate(4, event.getEventDate());
            ps.setString(5, event.getEventTime());
            ps.setInt(6, event.getEventId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[EventDAO] updateEvent() error: " + e.getMessage());
        }
        return false;
    }

    /**
     * Permanently delete an event.
     */
    public boolean deleteEvent(int eventId) {
        String sql = "DELETE FROM events WHERE event_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[EventDAO] deleteEvent() error: " + e.getMessage());
        }
        return false;
    }

    /**
     * Cancel an event (soft delete - sets status to CANCELLED).
     */
    public boolean cancelEvent(int eventId) {
        String sql = "UPDATE events SET status='CANCELLED' WHERE event_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[EventDAO] cancelEvent() error: " + e.getMessage());
        }
        return false;
    }

    /**
     * Search events by name, description, or venue.
     */
    public List<Event> searchEvents(String query) {
        List<Event> list = new ArrayList<>();
        if (query == null || query.trim().isEmpty()) return list;
        String sql = "SELECT * FROM events WHERE event_name LIKE ? OR venue LIKE ? OR description LIKE ? ORDER BY event_date ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            String q = "%" + query.trim() + "%";
            ps.setString(1, q);
            ps.setString(2, q);
            ps.setString(3, q);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO] searchEvents() error: " + e.getMessage());
        }
        return list;
    }

    /** Map ResultSet row to Event object */
    private Event mapRow(ResultSet rs) throws SQLException {
        Event e = new Event();
        e.setEventId(rs.getInt("event_id"));
        e.setEventName(rs.getString("event_name"));
        e.setDescription(rs.getString("description"));
        e.setVenue(rs.getString("venue"));
        e.setEventDate(rs.getDate("event_date"));
        e.setEventTime(rs.getString("event_time"));
        e.setStatus(rs.getString("status"));
        return e;
    }
}
