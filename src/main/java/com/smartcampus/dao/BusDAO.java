package com.smartcampus.dao;

import com.smartcampus.model.Bus;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the 'buses' table.
 * Manages all bus fleet database operations.
 * Bus numbers are identified as 'Bus 1', 'Bus 2', 'Bus 3', etc.
 * Capacity has been removed as per system specifications.
 */
public class BusDAO {

    /** Get every bus in the fleet */
    public List<Bus> getAllBuses() {
        List<Bus> list = new ArrayList<>();
        String sql = "SELECT * FROM buses ORDER BY bus_id ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[BusDAO] getAllBuses() error: " + e.getMessage());
        }
        return list;
    }

    /** Get only buses with status AVAILABLE */
    public List<Bus> getAvailableBuses() {
        List<Bus> list = new ArrayList<>();
        String sql = "SELECT * FROM buses WHERE status = 'AVAILABLE' ORDER BY bus_id ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[BusDAO] getAvailableBuses() error: " + e.getMessage());
        }
        return list;
    }

    /** Get one bus by its ID */
    public Bus getBusById(int busId) {
        String sql = "SELECT * FROM buses WHERE bus_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, busId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[BusDAO] getBusById() error: " + e.getMessage());
        }
        return null;
    }

    /** Get one bus by its bus number (e.g. 'Bus 1') */
    public Bus getBusByNumber(String busNumber) {
        if (busNumber == null) return null;
        String sql = "SELECT * FROM buses WHERE LOWER(TRIM(bus_number)) = LOWER(TRIM(?)) " +
                     "OR LOWER(TRIM(bus_number)) = LOWER(CONCAT('Bus ', TRIM(?)))";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, busNumber);
            ps.setString(2, busNumber.replaceFirst("(?i)bus\\s*", ""));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[BusDAO] getBusByNumber() error: " + e.getMessage());
        }
        return null;
    }

    /** Search buses by query */
    public List<Bus> searchBuses(String query) {
        List<Bus> list = new ArrayList<>();
        if (query == null || query.trim().isEmpty()) return list;
        String sql = "SELECT * FROM buses WHERE bus_number LIKE ? OR driver_name LIKE ? ORDER BY bus_id ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            String q = "%" + query.trim() + "%";
            ps.setString(1, q);
            ps.setString(2, q);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[BusDAO] searchBuses() error: " + e.getMessage());
        }
        return list;
    }

    /** Insert a new bus (Bus 1, Bus 2, etc.) */
    public boolean createBus(Bus bus) {
        String sql = "INSERT INTO buses (bus_number, driver_name, driver_phone, status) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, bus.getBusNumber().trim());
            ps.setString(2, bus.getDriverName() != null ? bus.getDriverName().trim() : "Driver Assigned");
            ps.setString(3, bus.getDriverPhone() != null ? bus.getDriverPhone().trim() : "");
            ps.setString(4, bus.getStatus() != null ? bus.getStatus() : "AVAILABLE");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[BusDAO] createBus() error: " + e.getMessage());
        }
        return false;
    }

    /** Update bus details */
    public boolean updateBus(Bus bus) {
        String sql = "UPDATE buses SET bus_number = ?, driver_name = ?, driver_phone = ?, status = ? WHERE bus_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, bus.getBusNumber().trim());
            ps.setString(2, bus.getDriverName() != null ? bus.getDriverName().trim() : "");
            ps.setString(3, bus.getDriverPhone() != null ? bus.getDriverPhone().trim() : "");
            ps.setString(4, bus.getStatus() != null ? bus.getStatus() : "AVAILABLE");
            ps.setInt(5, bus.getBusId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[BusDAO] updateBus() error: " + e.getMessage());
        }
        return false;
    }

    /** Delete a bus */
    public boolean deleteBus(int busId) {
        String sql = "DELETE FROM buses WHERE bus_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, busId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[BusDAO] deleteBus() error: " + e.getMessage());
        }
        return false;
    }

    /** Set bus status to CANCELLED */
    public boolean cancelBus(int busId) {
        return updateBusStatus(busId, "CANCELLED");
    }

    /** Generic status update: AVAILABLE, ASSIGNED, or CANCELLED */
    public boolean updateBusStatus(int busId, String status) {
        String sql = "UPDATE buses SET status = ? WHERE bus_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, busId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[BusDAO] updateBusStatus() error: " + e.getMessage());
        }
        return false;
    }

    private Bus mapRow(ResultSet rs) throws SQLException {
        Bus b = new Bus();
        b.setBusId(rs.getInt("bus_id"));
        b.setBusNumber(rs.getString("bus_number"));
        b.setDriverName(rs.getString("driver_name"));
        try {
            b.setDriverPhone(rs.getString("driver_phone"));
        } catch (SQLException ignored) {}
        b.setStatus(rs.getString("status"));
        return b;
    }
}
