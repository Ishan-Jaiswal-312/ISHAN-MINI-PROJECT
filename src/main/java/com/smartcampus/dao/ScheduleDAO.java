package com.smartcampus.dao;

import com.smartcampus.model.Schedule;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the 'schedules' table.
 * Schedules link Events, Buses, and Routes together.
 * Used by DSA engine (ScheduleConflictDetector) to verify resource availability.
 */
public class ScheduleDAO {

    /** Get active SCHEDULED dispatch for a specific event */
    public Schedule getScheduleForEvent(int eventId) {
        String sql = "SELECT * FROM schedules WHERE event_id = ? AND status = 'SCHEDULED' ORDER BY schedule_id DESC LIMIT 1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] getScheduleForEvent() error: " + e.getMessage());
        }
        return null;
    }

    /** Get the most recent schedule for an event regardless of status (including CANCELLED) */
    public Schedule getLatestScheduleForEvent(int eventId) {
        String sql = "SELECT * FROM schedules WHERE event_id = ? ORDER BY schedule_id DESC LIMIT 1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] getLatestScheduleForEvent() error: " + e.getMessage());
        }
        return null;
    }

    /** Get schedule by primary key ID */
    public Schedule getScheduleById(int scheduleId) {
        String sql = "SELECT * FROM schedules WHERE schedule_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, scheduleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] getScheduleById() error: " + e.getMessage());
        }
        return null;
    }

    /** Get all schedules */
    public List<Schedule> getAllSchedules() {
        List<Schedule> list = new ArrayList<>();
        String sql = "SELECT * FROM schedules ORDER BY schedule_date DESC, departure_time DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] getAllSchedules() error: " + e.getMessage());
        }
        return list;
    }

    /** Create a new schedule */
    public boolean createSchedule(Schedule schedule) {
        String sql = "INSERT INTO schedules (event_id, bus_id, route_id, schedule_date, departure_time, arrival_time, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, 'SCHEDULED')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, schedule.getEventId());
            ps.setInt(2, schedule.getBusId());
            ps.setInt(3, schedule.getRouteId());
            ps.setDate(4, schedule.getScheduleDate());
            ps.setString(5, schedule.getDepartureTime());
            ps.setString(6, schedule.getArrivalTime());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] createSchedule() error: " + e.getMessage());
        }
        return false;
    }

    /** Update an existing schedule */
    public boolean updateSchedule(Schedule schedule) {
        String sql = "UPDATE schedules SET event_id = ?, bus_id = ?, route_id = ?, schedule_date = ?, " +
                     "departure_time = ?, arrival_time = ?, status = ? WHERE schedule_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, schedule.getEventId());
            ps.setInt(2, schedule.getBusId());
            ps.setInt(3, schedule.getRouteId());
            ps.setDate(4, schedule.getScheduleDate());
            ps.setString(5, schedule.getDepartureTime());
            ps.setString(6, schedule.getArrivalTime());
            ps.setString(7, schedule.getStatus());
            ps.setInt(8, schedule.getScheduleId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] updateSchedule() error: " + e.getMessage());
        }
        return false;
    }

    /** Delete a schedule */
    public boolean deleteSchedule(int scheduleId) {
        String sql = "DELETE FROM schedules WHERE schedule_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, scheduleId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] deleteSchedule() error: " + e.getMessage());
        }
        return false;
    }

    /** Cancel a schedule by setting status to CANCELLED */
    public boolean cancelSchedule(int scheduleId) {
        String sql = "UPDATE schedules SET status = 'CANCELLED' WHERE schedule_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, scheduleId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] cancelSchedule() error: " + e.getMessage());
        }
        return false;
    }

    /** Get active schedules for a specific bus (non-cancelled) */
    public List<Schedule> getSchedulesForBus(int busId) {
        List<Schedule> list = new ArrayList<>();
        String sql = "SELECT * FROM schedules WHERE bus_id = ? AND status != 'CANCELLED'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, busId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] getSchedulesForBus() error: " + e.getMessage());
        }
        return list;
    }

    /** Get all schedules for a specific bus (any status) */
    public List<Schedule> getAllSchedulesForBus(int busId) {
        List<Schedule> list = new ArrayList<>();
        String sql = "SELECT * FROM schedules WHERE bus_id = ? ORDER BY schedule_date DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, busId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ScheduleDAO] getAllSchedulesForBus() error: " + e.getMessage());
        }
        return list;
    }

    private Schedule mapRow(ResultSet rs) throws SQLException {
        Schedule s = new Schedule();
        s.setScheduleId(rs.getInt("schedule_id"));
        s.setEventId(rs.getInt("event_id"));
        s.setBusId(rs.getInt("bus_id"));
        s.setRouteId(rs.getInt("route_id"));
        s.setScheduleDate(rs.getDate("schedule_date"));
        s.setDepartureTime(rs.getString("departure_time"));
        s.setArrivalTime(rs.getString("arrival_time"));
        s.setStatus(rs.getString("status"));
        return s;
    }
}
