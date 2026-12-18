package com.smartcampus.dao;

import com.smartcampus.model.GPSLocation;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ENGINE: GPS Tracking + OS (Synchronization)
 * Data Access Object for the 'gps_locations' table.
 *
 * IMPORTANT OS CONCEPT:
 * All methods in this class are 'synchronized', meaning only ONE thread
 * can access them at a time. This simulates a Mutex Lock in an OS -
 * preventing race conditions when multiple GPS updates arrive simultaneously.
 */
public class GPSLocationDAO {

    /**
     * Insert or update a bus's GPS location.
     * MySQL's ON DUPLICATE KEY UPDATE is used because bus_id is UNIQUE.
     * This is an atomic upsert operation - either INSERT or UPDATE.
     *
     * OS Concept: synchronized ensures thread-safe access.
     */
    public synchronized boolean upsertLocation(GPSLocation loc) {
        // ON DUPLICATE KEY UPDATE: if bus_id already exists, update the row
        String sql = "INSERT INTO gps_locations (bus_id, latitude, longitude) VALUES (?, ?, ?) "
                   + "ON DUPLICATE KEY UPDATE latitude=VALUES(latitude), longitude=VALUES(longitude), updated_at=CURRENT_TIMESTAMP";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, loc.getBusId());
            ps.setDouble(2, loc.getLatitude());
            ps.setDouble(3, loc.getLongitude());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[GPSLocationDAO] upsertLocation() error: " + e.getMessage());
        }
        return false;
    }

    /**
     * Get the latest GPS location for a specific bus.
     * JOINs with buses table to get bus_number for display.
     */
    public synchronized GPSLocation getLatestLocationForBus(int busId) {
        String sql = "SELECT g.*, b.bus_number FROM gps_locations g "
                   + "JOIN buses b ON g.bus_id = b.bus_id WHERE g.bus_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, busId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[GPSLocationDAO] getLatestLocationForBus() error: " + e.getMessage());
        }
        return null;
    }

    /**
     * Get GPS locations for all buses assigned to a given event.
     * JOINs schedules -> buses -> gps_locations to find the bus for this event.
     */
    public synchronized List<GPSLocation> getLocationsForEvent(int eventId) {
        List<GPSLocation> list = new ArrayList<>();
        String sql = "SELECT g.*, b.bus_number FROM gps_locations g "
                   + "JOIN buses b ON g.bus_id = b.bus_id "
                   + "JOIN schedules s ON s.bus_id = b.bus_id "
                   + "WHERE s.event_id = ? AND s.status='SCHEDULED'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[GPSLocationDAO] getLocationsForEvent() error: " + e.getMessage());
        }
        return list;
    }

    private GPSLocation mapRow(ResultSet rs) throws SQLException {
        GPSLocation g = new GPSLocation();
        g.setLocationId(rs.getInt("location_id"));
        g.setBusId(rs.getInt("bus_id"));
        g.setLatitude(rs.getDouble("latitude"));
        g.setLongitude(rs.getDouble("longitude"));
        g.setUpdatedAt(rs.getTimestamp("updated_at"));
        g.setBusNumber(rs.getString("bus_number"));
        return g;
    }
}
