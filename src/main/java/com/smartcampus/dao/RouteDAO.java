package com.smartcampus.dao;

import com.smartcampus.model.Route;
import com.smartcampus.model.Stop;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for 'routes', 'stops', and 'route_stops' tables.
 * Manages route paths and individual stop arrival timings.
 */
public class RouteDAO {

    /** Get all routes */
    public List<Route> getAllRoutes() {
        List<Route> list = new ArrayList<>();
        String sql = "SELECT * FROM routes ORDER BY route_id ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRoute(rs));
        } catch (SQLException e) {
            System.err.println("[RouteDAO] getAllRoutes() error: " + e.getMessage());
        }
        return list;
    }

    /** Get one route by ID */
    public Route getRouteById(int routeId) {
        String sql = "SELECT * FROM routes WHERE route_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, routeId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRoute(rs);
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] getRouteById() error: " + e.getMessage());
        }
        return null;
    }

    /**
     * Get all stops for a route ordered by stop_order.
     * Includes individual arrival_time for each stop.
     */
    public List<Stop> getStopsForRoute(int routeId) {
        List<Stop> list = new ArrayList<>();
        String sql = "SELECT s.*, rs.stop_order, rs.arrival_time FROM stops s " +
                     "JOIN route_stops rs ON s.stop_id = rs.stop_id " +
                     "WHERE rs.route_id = ? ORDER BY rs.stop_order ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, routeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapStop(rs));
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] getStopsForRoute() error: " + e.getMessage());
        }
        return list;
    }

    /** Get all registered stops in the system */
    public List<Stop> getAllStops() {
        List<Stop> list = new ArrayList<>();
        String sql = "SELECT * FROM stops ORDER BY stop_name ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapStop(rs));
        } catch (SQLException e) {
            System.err.println("[RouteDAO] getAllStops() error: " + e.getMessage());
        }
        return list;
    }

    /** Get a stop by ID */
    public Stop getStopById(int stopId) {
        String sql = "SELECT * FROM stops WHERE stop_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, stopId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapStop(rs);
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] getStopById() error: " + e.getMessage());
        }
        return null;
    }

    /** Insert a new route */
    public boolean createRoute(Route route) {
        String sql = "INSERT INTO routes (route_name, origin, destination, description) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, route.getRouteName().trim());
            ps.setString(2, route.getOrigin().trim());
            ps.setString(3, route.getDestination().trim());
            ps.setString(4, route.getDescription() != null ? route.getDescription().trim() : "");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RouteDAO] createRoute() error: " + e.getMessage());
        }
        return false;
    }

    /** Update route details */
    public boolean updateRoute(Route route) {
        String sql = "UPDATE routes SET route_name = ?, origin = ?, destination = ?, description = ? WHERE route_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, route.getRouteName().trim());
            ps.setString(2, route.getOrigin().trim());
            ps.setString(3, route.getDestination().trim());
            ps.setString(4, route.getDescription() != null ? route.getDescription().trim() : "");
            ps.setInt(5, route.getRouteId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RouteDAO] updateRoute() error: " + e.getMessage());
        }
        return false;
    }

    /** Delete a route */
    public boolean deleteRoute(int routeId) {
        String sql = "DELETE FROM routes WHERE route_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, routeId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RouteDAO] deleteRoute() error: " + e.getMessage());
        }
        return false;
    }

    /** Register a new physical stop in the system */
    public int createStop(Stop stop) {
        String sql = "INSERT INTO stops (stop_name, location, latitude, longitude) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, stop.getStopName().trim());
            ps.setString(2, stop.getLocation() != null ? stop.getLocation().trim() : "");
            ps.setDouble(3, stop.getLatitude() != 0.0 ? stop.getLatitude() : 15.3647);
            ps.setDouble(4, stop.getLongitude() != 0.0 ? stop.getLongitude() : 75.1240);
            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] createStop() error: " + e.getMessage());
        }
        return -1;
    }

    /** Link a stop to a route with an explicit order and individual arrival time */
    public boolean addStopToRoute(int routeId, int stopId, int stopOrder, String arrivalTime) {
        String sql = "INSERT INTO route_stops (route_id, stop_id, stop_order, arrival_time) VALUES (?, ?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE stop_order = VALUES(stop_order), arrival_time = VALUES(arrival_time)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, routeId);
            ps.setInt(2, stopId);
            ps.setInt(3, stopOrder);
            ps.setString(4, arrivalTime != null && !arrivalTime.trim().isEmpty() ? arrivalTime.trim() : "08:00 AM");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RouteDAO] addStopToRoute() error: " + e.getMessage());
        }
        return false;
    }

    /** Update stop arrival time and order on a route */
    public boolean updateStopTiming(int routeId, int stopId, String arrivalTime, int stopOrder) {
        String sql = "UPDATE route_stops SET arrival_time = ?, stop_order = ? WHERE route_id = ? AND stop_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, arrivalTime != null ? arrivalTime.trim() : "08:00 AM");
            ps.setInt(2, stopOrder);
            ps.setInt(3, routeId);
            ps.setInt(4, stopId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RouteDAO] updateStopTiming() error: " + e.getMessage());
        }
        return false;
    }

    /** Remove a stop from a specific route */
    public boolean removeStopFromRoute(int routeId, int stopId) {
        String sql = "DELETE FROM route_stops WHERE route_id = ? AND stop_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, routeId);
            ps.setInt(2, stopId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RouteDAO] removeStopFromRoute() error: " + e.getMessage());
        }
        return false;
    }

    /** Find all routes that pass through a specific stop */
    public List<Route> getRoutesPassingThroughStop(int stopId) {
        List<Route> list = new ArrayList<>();
        String sql = "SELECT r.* FROM routes r JOIN route_stops rs ON r.route_id = rs.route_id WHERE rs.stop_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, stopId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRoute(rs));
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] getRoutesPassingThroughStop() error: " + e.getMessage());
        }
        return list;
    }

    /** Find stops by name search */
    public List<Stop> searchStops(String query) {
        List<Stop> list = new ArrayList<>();
        if (query == null || query.trim().isEmpty()) return list;
        String sql = "SELECT * FROM stops WHERE stop_name LIKE ? OR location LIKE ? ORDER BY stop_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            String q = "%" + query.trim() + "%";
            ps.setString(1, q);
            ps.setString(2, q);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapStop(rs));
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] searchStops() error: " + e.getMessage());
        }
        return list;
    }

    /** Find routes by name or endpoint search */
    public List<Route> searchRoutes(String query) {
        List<Route> list = new ArrayList<>();
        if (query == null || query.trim().isEmpty()) return list;
        String sql = "SELECT * FROM routes WHERE route_name LIKE ? OR origin LIKE ? OR destination LIKE ? ORDER BY route_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            String q = "%" + query.trim() + "%";
            ps.setString(1, q);
            ps.setString(2, q);
            ps.setString(3, q);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRoute(rs));
            }
        } catch (SQLException e) {
            System.err.println("[RouteDAO] searchRoutes() error: " + e.getMessage());
        }
        return list;
    }

    private Route mapRoute(ResultSet rs) throws SQLException {
        Route r = new Route();
        r.setRouteId(rs.getInt("route_id"));
        r.setRouteName(rs.getString("route_name"));
        r.setOrigin(rs.getString("origin"));
        r.setDestination(rs.getString("destination"));
        r.setDescription(rs.getString("description"));
        return r;
    }

    private Stop mapStop(ResultSet rs) throws SQLException {
        Stop s = new Stop();
        s.setStopId(rs.getInt("stop_id"));
        s.setStopName(rs.getString("stop_name"));
        s.setLocation(rs.getString("location"));
        s.setLatitude(rs.getDouble("latitude"));
        s.setLongitude(rs.getDouble("longitude"));
        try {
            s.setStopOrder(rs.getInt("stop_order"));
        } catch (SQLException ignored) {}
        try {
            s.setArrivalTime(rs.getString("arrival_time"));
        } catch (SQLException ignored) {}
        return s;
    }
}
