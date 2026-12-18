package com.smartcampus.model;

import java.io.Serializable;
import java.sql.Date;

/**
 * ============================================================================
 * ENGINE: DBMS Engine / Model Layer
 * ============================================================================
 * Class: Schedule
 * Description: Entity model representing a scheduled bus trip for an event.
 *              Maps directly to the 'schedules' table in MySQL.
 *              Contains foreign keys linking Events, Buses, and Routes, as well
 *              as timing boundaries evaluated by the DSA Schedule Conflict
 *              Detector.
 *
 * Status Options:
 * - SCHEDULED: Trip is planned and upcoming.
 * - CANCELLED: Trip was cancelled (e.g., bus breakdown), triggering replacement logic.
 * - COMPLETED: Trip has finished successfully.
 *
 * Project: Smart Campus Event Transportation and Dynamic Route Recommendation System
 * Institution: KLE Technological University
 * ============================================================================
 */
public class Schedule implements Serializable {

    private static final long serialVersionUID = 1L;

    // Attributes mapped to 'schedules' table
    private int scheduleId;
    private int eventId;
    private int busId;
    private int routeId;
    private Date scheduleDate;
    private String departureTime; // Format: "HH:mm" or "HH:mm:ss"
    private String arrivalTime;   // Format: "HH:mm" or "HH:mm:ss"
    private String status;        // SCHEDULED, CANCELLED, COMPLETED

    // Joined view attributes for convenience in UI display
    private String eventName;
    private String busNumber;
    private String routeName;
    private String driverName;

    /**
     * Default constructor for JavaBean serialization.
     */
    public Schedule() {
    }

    /**
     * Parameterized constructor without scheduleId (for creating new schedules).
     *
     * @param eventId       linked event foreign key
     * @param busId         linked bus vehicle foreign key
     * @param routeId       linked route transit corridor foreign key
     * @param scheduleDate  calendar date of the trip
     * @param departureTime trip start time (e.g. "08:30")
     * @param arrivalTime   trip end/arrival time (e.g. "09:15")
     * @param status        SCHEDULED, CANCELLED, COMPLETED
     */
    public Schedule(int eventId, int busId, int routeId, Date scheduleDate,
                    String departureTime, String arrivalTime, String status) {
        this.eventId = eventId;
        this.busId = busId;
        this.routeId = routeId;
        this.scheduleDate = scheduleDate;
        this.departureTime = departureTime;
        this.arrivalTime = arrivalTime;
        this.status = status;
    }

    /**
     * Full parameterized constructor (for records retrieved from MySQL).
     *
     * @param scheduleId    primary key identifier
     * @param eventId       linked event foreign key
     * @param busId         linked bus vehicle foreign key
     * @param routeId       linked route transit corridor foreign key
     * @param scheduleDate  calendar date of the trip
     * @param departureTime trip start time
     * @param arrivalTime   trip end time
     * @param status        operational status
     */
    public Schedule(int scheduleId, int eventId, int busId, int routeId, Date scheduleDate,
                    String departureTime, String arrivalTime, String status) {
        this.scheduleId = scheduleId;
        this.eventId = eventId;
        this.busId = busId;
        this.routeId = routeId;
        this.scheduleDate = scheduleDate;
        this.departureTime = departureTime;
        this.arrivalTime = arrivalTime;
        this.status = status;
    }

    // ==========================================
    // Getters and Setters
    // ==========================================

    public int getScheduleId() {
        return scheduleId;
    }

    public void setScheduleId(int scheduleId) {
        this.scheduleId = scheduleId;
    }

    public int getEventId() {
        return eventId;
    }

    public void setEventId(int eventId) {
        this.eventId = eventId;
    }

    public int getBusId() {
        return busId;
    }

    public void setBusId(int busId) {
        this.busId = busId;
    }

    public int getRouteId() {
        return routeId;
    }

    public void setRouteId(int routeId) {
        this.routeId = routeId;
    }

    public Date getScheduleDate() {
        return scheduleDate;
    }

    public void setScheduleDate(Date scheduleDate) {
        this.scheduleDate = scheduleDate;
    }

    public String getDepartureTime() {
        return departureTime;
    }

    public void setDepartureTime(String departureTime) {
        this.departureTime = departureTime;
    }

    public String getArrivalTime() {
        return arrivalTime;
    }

    public void setArrivalTime(String arrivalTime) {
        this.arrivalTime = arrivalTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getEventName() {
        return eventName;
    }

    public void setEventName(String eventName) {
        this.eventName = eventName;
    }

    public String getBusNumber() {
        return busNumber;
    }

    public void setBusNumber(String busNumber) {
        this.busNumber = busNumber;
    }

    public String getRouteName() {
        return routeName;
    }

    public void setRouteName(String routeName) {
        this.routeName = routeName;
    }

    public String getDriverName() {
        return driverName;
    }

    public void setDriverName(String driverName) {
        this.driverName = driverName;
    }

    @Override
    public String toString() {
        return "Schedule{" +
                "scheduleId=" + scheduleId +
                ", eventId=" + eventId +
                ", busId=" + busId +
                ", routeId=" + routeId +
                ", scheduleDate=" + scheduleDate +
                ", departureTime='" + departureTime + '\'' +
                ", arrivalTime='" + arrivalTime + '\'' +
                ", status='" + status + '\'' +
                ", eventName='" + eventName + '\'' +
                ", busNumber='" + busNumber + '\'' +
                ", routeName='" + routeName + '\'' +
                '}';
    }
}
