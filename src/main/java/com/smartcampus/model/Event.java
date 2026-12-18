package com.smartcampus.model;

import java.io.Serializable;
import java.sql.Date;

/**
 * ============================================================================
 * ENGINE: DBMS Engine / Model Layer
 * ============================================================================
 * Class: Event
 * Description: Entity model representing a campus event requiring transit services.
 *              Maps directly to the 'events' table in the MySQL database.
 *              Events can be technical symposiums, cultural fests, sports meets,
 *              or guest lectures held at KLE Technological University.
 *
 * Status Options:
 * - ACTIVE: Event is scheduled and transportation services are being planned.
 * - CANCELLED: Event has been called off, requiring schedule updates.
 *
 * Project: Smart Campus Event Transportation and Dynamic Route Recommendation System
 * Institution: KLE Technological University
 * ============================================================================
 */
public class Event implements Serializable {

    private static final long serialVersionUID = 1L;

    // Attributes mapped to 'events' table
    private int eventId;
    private String eventName;
    private String description;
    private String venue;
    private Date eventDate;
    private String eventTime;
    private String status; // ACTIVE, CANCELLED

    /**
     * Default constructor for JavaBean compliance.
     */
    public Event() {
    }

    /**
     * Parameterized constructor without eventId (for inserting new events).
     *
     * @param eventName   title of the event
     * @param description brief details about the event
     * @param venue       location on or off campus
     * @param eventDate   scheduled calendar date
     * @param eventTime   scheduled start time (e.g. "09:30 AM" or "09:30:00")
     * @param status      ACTIVE or CANCELLED
     */
    public Event(String eventName, String description, String venue, Date eventDate, String eventTime, String status) {
        this.eventName = eventName;
        this.description = description;
        this.venue = venue;
        this.eventDate = eventDate;
        this.eventTime = eventTime;
        this.status = status;
    }

    /**
     * Full parameterized constructor (for records retrieved from MySQL).
     *
     * @param eventId     primary key identifier
     * @param eventName   title of the event
     * @param description brief details about the event
     * @param venue       location on or off campus
     * @param eventDate   scheduled calendar date
     * @param eventTime   scheduled start time
     * @param status      ACTIVE or CANCELLED
     */
    public Event(int eventId, String eventName, String description, String venue, Date eventDate, String eventTime, String status) {
        this.eventId = eventId;
        this.eventName = eventName;
        this.description = description;
        this.venue = venue;
        this.eventDate = eventDate;
        this.eventTime = eventTime;
        this.status = status;
    }

    // ==========================================
    // Getters and Setters
    // ==========================================

    public int getEventId() {
        return eventId;
    }

    public void setEventId(int eventId) {
        this.eventId = eventId;
    }

    public String getEventName() {
        return eventName;
    }

    public void setEventName(String eventName) {
        this.eventName = eventName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getVenue() {
        return venue;
    }

    public void setVenue(String venue) {
        this.venue = venue;
    }

    public Date getEventDate() {
        return eventDate;
    }

    public void setEventDate(Date eventDate) {
        this.eventDate = eventDate;
    }

    public String getEventTime() {
        return eventTime;
    }

    public void setEventTime(String eventTime) {
        this.eventTime = eventTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    @Override
    public String toString() {
        return "Event{" +
                "eventId=" + eventId +
                ", eventName='" + eventName + '\'' +
                ", venue='" + venue + '\'' +
                ", eventDate=" + eventDate +
                ", eventTime='" + eventTime + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
