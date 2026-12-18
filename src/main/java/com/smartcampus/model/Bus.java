package com.smartcampus.model;

import java.io.Serializable;

/**
 * Entity model representing a campus transit vehicle.
 * Maps directly to the 'buses' table in the MySQL database.
 * Identifies vehicles consistently as 'Bus 1', 'Bus 2', 'Bus 3', etc.
 * Capacity has been removed as per system requirements.
 */
public class Bus implements Serializable {

    private static final long serialVersionUID = 1L;

    private int busId;
    private String busNumber;    // e.g. "Bus 1", "Bus 2"
    private String driverName;
    private String driverPhone;
    private String status;       // AVAILABLE, ASSIGNED, CANCELLED

    public Bus() {
    }

    public Bus(String busNumber, String driverName, String driverPhone, String status) {
        this.busNumber = busNumber;
        this.driverName = driverName;
        this.driverPhone = driverPhone;
        this.status = status;
    }

    public Bus(int busId, String busNumber, String driverName, String driverPhone, String status) {
        this.busId = busId;
        this.busNumber = busNumber;
        this.driverName = driverName;
        this.driverPhone = driverPhone;
        this.status = status;
    }

    // Convenience constructor for backward compatibility
    public Bus(int busId, String busNumber, String driverName, String status) {
        this.busId = busId;
        this.busNumber = busNumber;
        this.driverName = driverName;
        this.status = status;
    }

    public int getBusId() {
        return busId;
    }

    public void setBusId(int busId) {
        this.busId = busId;
    }

    public String getBusNumber() {
        return busNumber;
    }

    public void setBusNumber(String busNumber) {
        this.busNumber = busNumber;
    }

    public String getDriverName() {
        return driverName;
    }

    public void setDriverName(String driverName) {
        this.driverName = driverName;
    }

    public String getDriverPhone() {
        return driverPhone;
    }

    public void setDriverPhone(String driverPhone) {
        this.driverPhone = driverPhone;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    // Legacy no-op getter/setter if any reference remains in other classes
    public int getCapacity() {
        return 0;
    }

    public void setCapacity(int capacity) {
        // no-op
    }

    @Override
    public String toString() {
        return "Bus{" +
                "busId=" + busId +
                ", busNumber='" + busNumber + '\'' +
                ", driverName='" + driverName + '\'' +
                ", driverPhone='" + driverPhone + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
