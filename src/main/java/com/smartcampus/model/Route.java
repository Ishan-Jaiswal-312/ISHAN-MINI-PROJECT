package com.smartcampus.model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * ============================================================================
 * ENGINE: DBMS Engine / Model Layer
 * ============================================================================
 * Class: Route
 * Description: Entity model representing a defined campus transit corridor.
 *              Maps directly to the 'routes' table in the MySQL database.
 *              Used by the DSA Graph Engine to build vertex/edge networks
 *              of interconnected bus stops.
 *
 * Project: Smart Campus Event Transportation and Dynamic Route Recommendation System
 * Institution: KLE Technological University
 * ============================================================================
 */
public class Route implements Serializable {

    private static final long serialVersionUID = 1L;

    // Attributes mapped to 'routes' table
    private int routeId;
    private String routeName;
    private String origin;
    private String destination;
    private String description;

    // Associated stops along this route, ordered sequentially (stop_order)
    private List<Stop> stops = new ArrayList<>();

    /**
     * Default constructor for JavaBean serialization.
     */
    public Route() {
    }

    /**
     * Parameterized constructor without routeId (for new route creation).
     *
     * @param routeName   descriptive route title (e.g. "Main Gate to Tech Park")
     * @param origin      starting point / terminal
     * @param destination final drop-off terminal
     * @param description route details and landmarks
     */
    public Route(String routeName, String origin, String destination, String description) {
        this.routeName = routeName;
        this.origin = origin;
        this.destination = destination;
        this.description = description;
    }

    /**
     * Full parameterized constructor (for records retrieved from MySQL).
     *
     * @param routeId     primary key identifier
     * @param routeName   descriptive route title
     * @param origin      starting point / terminal
     * @param destination final drop-off terminal
     * @param description route details and landmarks
     */
    public Route(int routeId, String routeName, String origin, String destination, String description) {
        this.routeId = routeId;
        this.routeName = routeName;
        this.origin = origin;
        this.destination = destination;
        this.description = description;
    }

    // ==========================================
    // Getters and Setters
    // ==========================================

    public int getRouteId() {
        return routeId;
    }

    public void setRouteId(int routeId) {
        this.routeId = routeId;
    }

    public String getRouteName() {
        return routeName;
    }

    public void setRouteName(String routeName) {
        this.routeName = routeName;
    }

    public String getOrigin() {
        return origin;
    }

    public void setOrigin(String origin) {
        this.origin = origin;
    }

    public String getDestination() {
        return destination;
    }

    public void setDestination(String destination) {
        this.destination = destination;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public List<Stop> getStops() {
        return stops;
    }

    public void setStops(List<Stop> stops) {
        this.stops = stops;
    }

    /**
     * Helper method to append a stop to this route.
     *
     * @param stop the Stop entity to add
     */
    public void addStop(Stop stop) {
        if (this.stops == null) {
            this.stops = new ArrayList<>();
        }
        this.stops.add(stop);
    }

    @Override
    public String toString() {
        return "Route{" +
                "routeId=" + routeId +
                ", routeName='" + routeName + '\'' +
                ", origin='" + origin + '\'' +
                ", destination='" + destination + '\'' +
                ", description='" + description + '\'' +
                ", stopsCount=" + (stops != null ? stops.size() : 0) +
                '}';
    }
}
