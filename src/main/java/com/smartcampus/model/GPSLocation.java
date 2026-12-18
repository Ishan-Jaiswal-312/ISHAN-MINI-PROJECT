package com.smartcampus.model;

import java.sql.Timestamp;

/**
 * ENGINE: GPS Tracking + DBMS
 * Model class representing a GPS Location record for a bus.
 * Stores the latest latitude/longitude of each bus in the system.
 * The gps_locations table uses UNIQUE(bus_id) so each bus has exactly one row
 * that is updated in-place using ON DUPLICATE KEY UPDATE.
 */
public class GPSLocation {

    /** Primary key */
    private int locationId;

    /** Foreign key to buses table */
    private int busId;

    /** Latitude coordinate (e.g. 15.3647 for KLE Tech) */
    private double latitude;

    /** Longitude coordinate (e.g. 75.1240 for KLE Tech) */
    private double longitude;

    /** When this location was last updated */
    private Timestamp updatedAt;

    /** Bus number - joined from buses table for display */
    private String busNumber;

    // ---- Constructors ----

    public GPSLocation() {}

    public GPSLocation(int busId, double latitude, double longitude) {
        this.busId = busId;
        this.latitude = latitude;
        this.longitude = longitude;
    }

    // ---- Getters and Setters ----

    public int getLocationId() { return locationId; }
    public void setLocationId(int locationId) { this.locationId = locationId; }

    public int getBusId() { return busId; }
    public void setBusId(int busId) { this.busId = busId; }

    public double getLatitude() { return latitude; }
    public void setLatitude(double latitude) { this.latitude = latitude; }

    public double getLongitude() { return longitude; }
    public void setLongitude(double longitude) { this.longitude = longitude; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getBusNumber() { return busNumber; }
    public void setBusNumber(String busNumber) { this.busNumber = busNumber; }

    @Override
    public String toString() {
        return "GPSLocation{busId=" + busId + ", lat=" + latitude + ", lng=" + longitude + "}";
    }
}
