package com.smartcampus.model;

import java.io.Serializable;

/**
 * Entity model representing a physical bus stop / transit station.
 * Maps directly to the 'stops' table in MySQL.
 * Also holds 'stopOrder' and individual 'arrivalTime' when mapped from 'route_stops'.
 */
public class Stop implements Serializable {

    private static final long serialVersionUID = 1L;

    private int stopId;
    private String stopName;
    private String location;
    private double latitude;
    private double longitude;

    // Sequence order and arrival time when mapped for a specific route
    private int stopOrder;
    private String arrivalTime; // e.g. "07:15 AM"

    public Stop() {
    }

    public Stop(String stopName, String location, double latitude, double longitude) {
        this.stopName = stopName;
        this.location = location;
        this.latitude = latitude;
        this.longitude = longitude;
    }

    public Stop(int stopId, String stopName, String location, double latitude, double longitude) {
        this.stopId = stopId;
        this.stopName = stopName;
        this.location = location;
        this.latitude = latitude;
        this.longitude = longitude;
    }

    public Stop(int stopId, String stopName, String location, double latitude, double longitude, int stopOrder) {
        this.stopId = stopId;
        this.stopName = stopName;
        this.location = location;
        this.latitude = latitude;
        this.longitude = longitude;
        this.stopOrder = stopOrder;
    }

    public Stop(int stopId, String stopName, String location, double latitude, double longitude, int stopOrder, String arrivalTime) {
        this.stopId = stopId;
        this.stopName = stopName;
        this.location = location;
        this.latitude = latitude;
        this.longitude = longitude;
        this.stopOrder = stopOrder;
        this.arrivalTime = arrivalTime;
    }

    public int getStopId() {
        return stopId;
    }

    public void setStopId(int stopId) {
        this.stopId = stopId;
    }

    public String getStopName() {
        return stopName;
    }

    public void setStopName(String stopName) {
        this.stopName = stopName;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public double getLatitude() {
        return latitude;
    }

    public void setLatitude(double latitude) {
        this.latitude = latitude;
    }

    public double getLongitude() {
        return longitude;
    }

    public void setLongitude(double longitude) {
        this.longitude = longitude;
    }

    public int getStopOrder() {
        return stopOrder;
    }

    public void setStopOrder(int stopOrder) {
        this.stopOrder = stopOrder;
    }

    public String getArrivalTime() {
        return arrivalTime;
    }

    public void setArrivalTime(String arrivalTime) {
        this.arrivalTime = arrivalTime;
    }

    @Override
    public String toString() {
        return "Stop{" +
                "stopId=" + stopId +
                ", stopName='" + stopName + '\'' +
                ", location='" + location + '\'' +
                ", latitude=" + latitude +
                ", longitude=" + longitude +
                ", stopOrder=" + stopOrder +
                ", arrivalTime='" + arrivalTime + '\'' +
                '}';
    }
}
