package com.smartcampus.servlet;

import com.smartcampus.dao.*;
import com.smartcampus.dsa.ReplacementBusFinder;
import com.smartcampus.model.*;
import com.smartcampus.os.NotificationThread;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * CancellationServlet: Handles bus cancellations and replacement bus dispatch.
 * Direct persistence ensures notifications immediately reach students upon cancellation.
 * URL: /cancellation
 */
@WebServlet("/cancellation")
public class CancellationServlet extends HttpServlet {

    private final ReplacementBusFinder replacementFinder = new ReplacementBusFinder();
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

        ScheduleDAO scheduleDAO = new ScheduleDAO();
        EventDAO eventDAO = new EventDAO();
        BusDAO busDAO = new BusDAO();

        req.setAttribute("schedules", scheduleDAO.getAllSchedules());
        req.setAttribute("events",    eventDAO.getAllEvents());
        req.setAttribute("buses",     busDAO.getAllBuses());
        req.setAttribute("availableBuses", busDAO.getAvailableBuses());

        req.getRequestDispatcher("/admin/cancellation.jsp").forward(req, resp);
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
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You do not have permission to cancel or replace buses.");
            return;
        }

        String action = req.getParameter("action");
        ScheduleDAO scheduleDAO = new ScheduleDAO();
        BusDAO busDAO           = new BusDAO();
        EventDAO eventDAO       = new EventDAO();

        if ("cancel".equals(action)) {
            int scheduleId = 0;
            int busId      = 0;
            int eventId    = 0;

            try {
                if (req.getParameter("scheduleId") != null && !req.getParameter("scheduleId").trim().isEmpty()) {
                    scheduleId = Integer.parseInt(req.getParameter("scheduleId").trim());
                }
                if (req.getParameter("busId") != null && !req.getParameter("busId").trim().isEmpty()) {
                    busId = Integer.parseInt(req.getParameter("busId").trim());
                }
                if (req.getParameter("eventId") != null && !req.getParameter("eventId").trim().isEmpty()) {
                    eventId = Integer.parseInt(req.getParameter("eventId").trim());
                }
            } catch (Exception ignored) {}

            // Get original schedule details BEFORE cancelling
            Schedule oldSchedule = (scheduleId > 0) ? scheduleDAO.getScheduleById(scheduleId) : null;
            if (oldSchedule == null && eventId > 0) {
                oldSchedule = scheduleDAO.getScheduleForEvent(eventId);
            }
            if (oldSchedule != null) {
                if (scheduleId == 0) scheduleId = oldSchedule.getScheduleId();
                if (busId == 0) busId = oldSchedule.getBusId();
                if (eventId == 0) eventId = oldSchedule.getEventId();
            }

            // Step 1: Cancel the schedule in DB
            if (scheduleId > 0) {
                scheduleDAO.cancelSchedule(scheduleId);
            }

            // Step 2: Mark bus as CANCELLED
            if (busId > 0) {
                busDAO.cancelBus(busId);
            }

            Bus cancelledBus = (busId > 0) ? busDAO.getBusById(busId) : null;
            String cancelledBusName = (cancelledBus != null) ? cancelledBus.getBusNumber() : "Bus " + busId;
            Event event = (eventId > 0) ? eventDAO.getEventById(eventId) : null;
            String eventName = (event != null) ? event.getEventName() : "Campus Event";

            // Step 3: Check if Admin selected a specific replacement bus or auto
            String replacementBusIdParam = req.getParameter("replacementBusId");
            Bus replacement = null;
            if (replacementBusIdParam != null && !replacementBusIdParam.trim().isEmpty() && !"auto".equalsIgnoreCase(replacementBusIdParam)) {
                try {
                    int repId = Integer.parseInt(replacementBusIdParam.trim());
                    replacement = busDAO.getBusById(repId);
                } catch (Exception ignored) {}
            }

            // If not manually chosen or invalid, use DSA auto-finder
            if (replacement == null && oldSchedule != null) {
                replacement = replacementFinder.findReplacement(oldSchedule, busId, scheduleDAO, busDAO);
            }

            if (replacement != null) {
                // Replacement found! Create new schedule with replacement bus
                if (oldSchedule != null) {
                    Schedule newSchedule = new Schedule();
                    newSchedule.setEventId(eventId);
                    newSchedule.setBusId(replacement.getBusId());
                    newSchedule.setRouteId(oldSchedule.getRouteId());
                    newSchedule.setScheduleDate(oldSchedule.getScheduleDate());
                    newSchedule.setDepartureTime(oldSchedule.getDepartureTime());
                    newSchedule.setArrivalTime(oldSchedule.getArrivalTime());
                    scheduleDAO.createSchedule(newSchedule);
                    busDAO.updateBusStatus(replacement.getBusId(), "ASSIGNED");
                }

                // Immediately persist notification
                notificationDAO.emit(
                    "Bus Replacement Notice: " + cancelledBusName + " -> " + replacement.getBusNumber(),
                    cancelledBusName + " assigned for '" + eventName + "' was cancelled. Replacement " +
                    replacement.getBusNumber() + " (Driver: " + (replacement.getDriverName() != null ? replacement.getDriverName() : "Assigned Driver") +
                    ") has been assigned with the same route & timings.",
                    "REPLACEMENT", eventId, replacement.getBusId(), "ALL"
                );

            } else {
                // No replacement available
                notificationDAO.emit(
                    "Emergency: " + cancelledBusName + " Cancelled",
                    cancelledBusName + " for '" + eventName + "' has been cancelled due to technical maintenance. Please check recommended alternative routes.",
                    "CANCELLATION", eventId, busId, "ALL"
                );
            }

            resp.sendRedirect(req.getContextPath() + "/cancellation");
            return;

        } else if ("assign_replacement".equals(action)) {
            // Manual replacement assignment
            int scheduleId = Integer.parseInt(req.getParameter("scheduleId"));
            int newBusId   = Integer.parseInt(req.getParameter("newBusId"));
            int eventId    = Integer.parseInt(req.getParameter("eventId"));

            Schedule oldSched = scheduleDAO.getScheduleById(scheduleId);
            if (oldSched != null) {
                Schedule newSched = new Schedule();
                newSched.setEventId(eventId);
                newSched.setBusId(newBusId);
                newSched.setRouteId(oldSched.getRouteId());
                newSched.setScheduleDate(oldSched.getScheduleDate());
                newSched.setDepartureTime(oldSched.getDepartureTime());
                newSched.setArrivalTime(oldSched.getArrivalTime());
                scheduleDAO.createSchedule(newSched);
                busDAO.updateBusStatus(newBusId, "ASSIGNED");

                Bus rep = busDAO.getBusById(newBusId);
                String repName = (rep != null) ? rep.getBusNumber() : "Bus " + newBusId;
                Event ev = eventDAO.getEventById(eventId);
                String evName = (ev != null) ? ev.getEventName() : "Event";

                notificationDAO.emit(
                    "Replacement Bus Assigned: " + repName,
                    repName + " has been assigned as replacement transit for '" + evName + "'.",
                    "REPLACEMENT", eventId, newBusId, "ALL"
                );
            }
        }

        resp.sendRedirect(req.getContextPath() + "/cancellation");
    }
}
