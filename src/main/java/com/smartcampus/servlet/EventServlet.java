package com.smartcampus.servlet;

import com.smartcampus.dao.EventDAO;
import com.smartcampus.dao.NotificationDAO;
import com.smartcampus.model.Event;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Date;

/**
 * EventServlet: Handles event logistics for Admin and Coordinator.
 * Emits automatic notifications whenever an event is scheduled, updated, or cancelled.
 * URL: /events
 */
@WebServlet("/events")
public class EventServlet extends HttpServlet {

    private final EventDAO eventDAO = new EventDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String role = SessionUtil.getRole(req);
        if ("STUDENT".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: Students have read-only access.");
            return;
        }

        req.setAttribute("events", eventDAO.getAllEvents());
        req.getRequestDispatcher("/admin/events.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // STRICT ROLE ENFORCEMENT
        String role = SessionUtil.getRole(req);
        if (!"ADMIN".equals(role) && !"COORDINATOR".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You do not have permission to manage events.");
            return;
        }

        String action = req.getParameter("action");

        if ("create".equals(action)) {
            Event event = new Event();
            event.setEventName(req.getParameter("eventName"));
            event.setDescription(req.getParameter("description"));
            event.setVenue(req.getParameter("venue"));
            event.setEventDate(Date.valueOf(req.getParameter("eventDate")));
            event.setEventTime(req.getParameter("eventTime"));
            eventDAO.createEvent(event);

            // Notify students
            notificationDAO.emit(
                "New Event Announced: " + event.getEventName(),
                "Event '" + event.getEventName() + "' has been scheduled at " + event.getVenue() + " on " + event.getEventDate() + " at " + event.getEventTime() + ". Check transportation details in your portal.",
                "GENERAL", event.getEventId(), null, "ALL"
            );

        } else if ("update".equals(action)) {
            int eventId = Integer.parseInt(req.getParameter("eventId"));
            Event event = new Event();
            event.setEventId(eventId);
            event.setEventName(req.getParameter("eventName"));
            event.setDescription(req.getParameter("description"));
            event.setVenue(req.getParameter("venue"));
            event.setEventDate(Date.valueOf(req.getParameter("eventDate")));
            event.setEventTime(req.getParameter("eventTime"));
            eventDAO.updateEvent(event);

            // Notify students of schedule/venue adjustment
            notificationDAO.emit(
                "Event Updated: " + event.getEventName(),
                "Schedule or venue updated for '" + event.getEventName() + "': Venue: " + event.getVenue() + ", Date: " + event.getEventDate() + ", Time: " + event.getEventTime() + ".",
                "UPDATE", eventId, null, "ALL"
            );

        } else if ("cancel".equals(action)) {
            int eventId = Integer.parseInt(req.getParameter("eventId"));
            Event ev = eventDAO.getEventById(eventId);
            eventDAO.cancelEvent(eventId);

            String evName = (ev != null) ? ev.getEventName() : "Campus Event";
            notificationDAO.emit(
                "Event Cancelled: " + evName,
                "'" + evName + "' has been CANCELLED. All associated bus transit dispatches have been stood down.",
                "CANCELLATION", eventId, null, "ALL"
            );

        } else if ("delete".equals(action)) {
            int eventId = Integer.parseInt(req.getParameter("eventId"));
            eventDAO.deleteEvent(eventId);
        }

        resp.sendRedirect(req.getContextPath() + "/events");
    }
}
