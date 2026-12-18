package com.smartcampus.servlet;

import com.smartcampus.dao.*;
import com.smartcampus.dsa.ScheduleConflictDetector;
import com.smartcampus.model.*;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Date;

/**
 * ScheduleServlet: Manages bus-event-route dispatches.
 * Uses ScheduleConflictDetector to prevent bus scheduling overlaps.
 * Dispatches automatic notifications upon new schedule creation.
 * URL: /schedules
 */
@WebServlet("/schedules")
public class ScheduleServlet extends HttpServlet {

    private final ScheduleConflictDetector conflictDetector = new ScheduleConflictDetector();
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
        EventDAO    eventDAO    = new EventDAO();
        BusDAO      busDAO      = new BusDAO();
        RouteDAO    routeDAO    = new RouteDAO();

        req.setAttribute("schedules", scheduleDAO.getAllSchedules());
        req.setAttribute("events",    eventDAO.getAllActiveEvents());
        req.setAttribute("buses",     busDAO.getAllBuses());
        req.setAttribute("routes",    routeDAO.getAllRoutes());

        req.getRequestDispatcher("/admin/schedules.jsp").forward(req, resp);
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
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You do not have permission to manage schedules.");
            return;
        }

        String action = req.getParameter("action");
        ScheduleDAO scheduleDAO = new ScheduleDAO();
        BusDAO busDAO = new BusDAO();
        EventDAO eventDAO = new EventDAO();
        RouteDAO routeDAO = new RouteDAO();

        if ("create".equals(action)) {
            int    busId         = Integer.parseInt(req.getParameter("busId"));
            int    eventId       = Integer.parseInt(req.getParameter("eventId"));
            int    routeId       = Integer.parseInt(req.getParameter("routeId"));
            String scheduleDate  = req.getParameter("scheduleDate");
            String departTime    = req.getParameter("departureTime");
            String arrivalTime   = req.getParameter("arrivalTime");

            // Check for scheduling conflict before creating
            boolean hasConflict = conflictDetector.busHasConflict(
                busId, scheduleDate, departTime, arrivalTime, scheduleDAO
            );

            if (hasConflict) {
                Bus conflictBus = busDAO.getBusById(busId);
                String cBusNum = (conflictBus != null) ? conflictBus.getBusNumber() : "Bus " + busId;
                req.setAttribute("conflictError",
                    cBusNum + " is already assigned to another event on " + scheduleDate
                    + " around " + departTime + ". Overlapping assignment prevented.");
                req.setAttribute("schedules", scheduleDAO.getAllSchedules());
                req.setAttribute("events",    eventDAO.getAllActiveEvents());
                req.setAttribute("buses",     busDAO.getAllBuses());
                req.setAttribute("routes",    routeDAO.getAllRoutes());
                req.getRequestDispatcher("/admin/schedules.jsp").forward(req, resp);
                return;
            }

            // Create schedule
            Schedule schedule = new Schedule();
            schedule.setEventId(eventId);
            schedule.setBusId(busId);
            schedule.setRouteId(routeId);
            schedule.setScheduleDate(Date.valueOf(scheduleDate));
            schedule.setDepartureTime(departTime);
            schedule.setArrivalTime(arrivalTime);
            scheduleDAO.createSchedule(schedule);

            // Update bus status to ASSIGNED
            busDAO.updateBusStatus(busId, "ASSIGNED");

            // Dispatch notification
            Bus b = busDAO.getBusById(busId);
            Event ev = eventDAO.getEventById(eventId);
            Route r = routeDAO.getRouteById(routeId);

            String busName = (b != null) ? b.getBusNumber() : "Bus " + busId;
            String evName = (ev != null) ? ev.getEventName() : "Event";
            String rName = (r != null) ? r.getRouteName() : "Assigned Route";

            notificationDAO.emit(
                "Bus Assigned: " + busName + " for " + evName,
                busName + " has been assigned to " + rName + " for " + evName + " on " + scheduleDate + ". Departure: " + departTime + ", Arrival: " + arrivalTime + ".",
                "ASSIGNMENT", eventId, busId, "ALL"
            );

        } else if ("cancel".equals(action)) {
            int scheduleId = Integer.parseInt(req.getParameter("scheduleId"));
            Schedule s = scheduleDAO.getScheduleById(scheduleId);
            scheduleDAO.cancelSchedule(scheduleId);
            if (s != null) {
                busDAO.updateBusStatus(s.getBusId(), "AVAILABLE");
            }

        } else if ("delete".equals(action)) {
            int scheduleId = Integer.parseInt(req.getParameter("scheduleId"));
            scheduleDAO.deleteSchedule(scheduleId);
        }

        resp.sendRedirect(req.getContextPath() + "/schedules");
    }
}
