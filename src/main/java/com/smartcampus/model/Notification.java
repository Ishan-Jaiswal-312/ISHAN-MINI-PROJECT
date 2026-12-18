package com.smartcampus.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * Model class representing an alert Notification in the Smart Campus Transport System.
 * Notifications are emitted for bus assignments, cancellations, replacements, event changes,
 * and route/stop timing updates.
 */
public class Notification implements Serializable {

    private static final long serialVersionUID = 1L;

    private int notificationId;
    private String title;
    private String message;
    private String notificationType; // ASSIGNMENT, CANCELLATION, REPLACEMENT, UPDATE, GENERAL
    private Integer eventId;
    private Integer busId;
    private Integer userId;
    private String targetRole; // ALL, STUDENT, COORDINATOR, ADMIN
    private boolean isRead;
    private Timestamp createdAt;

    public Notification() {
        this.targetRole = "ALL";
        this.isRead = false;
    }

    public Notification(String title, String message, String notificationType, Integer eventId) {
        this.title = title;
        this.message = message;
        this.notificationType = notificationType;
        this.eventId = eventId;
        this.targetRole = "ALL";
        this.isRead = false;
    }

    public Notification(String title, String message, String notificationType, Integer eventId, Integer busId, String targetRole) {
        this.title = title;
        this.message = message;
        this.notificationType = notificationType;
        this.eventId = eventId;
        this.busId = busId;
        this.targetRole = (targetRole != null) ? targetRole : "ALL";
        this.isRead = false;
    }

    public int getNotificationId() { return notificationId; }
    public void setNotificationId(int notificationId) { this.notificationId = notificationId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public String getNotificationType() { return notificationType; }
    public void setNotificationType(String notificationType) { this.notificationType = notificationType; }

    public Integer getEventId() { return eventId; }
    public void setEventId(Integer eventId) { this.eventId = eventId; }

    public Integer getBusId() { return busId; }
    public void setBusId(Integer busId) { this.busId = busId; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public String getTargetRole() { return targetRole; }
    public void setTargetRole(String targetRole) { this.targetRole = targetRole; }

    public boolean isRead() { return isRead; }
    public void setRead(boolean read) { isRead = read; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    @Override
    public String toString() {
        return "Notification{" +
                "notificationId=" + notificationId +
                ", title='" + title + '\'' +
                ", notificationType='" + notificationType + '\'' +
                ", eventId=" + eventId +
                ", busId=" + busId +
                ", targetRole='" + targetRole + '\'' +
                '}';
    }
}
