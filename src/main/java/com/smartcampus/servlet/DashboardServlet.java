package com.smartcampus.servlet;

import com.smartcampus.dao.*;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ENGINE: Web Technologies & Networks
 * DashboardServlet routes users to their role-specific dashboard.
 * URL: /dashboard
 */
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Check session - redirect to login if not authenticated
        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String role = SessionUtil.getRole(req);

        if ("STUDENT".equals(role)) {
            // Student dashboard: load active events and unread notification count
            EventDAO eventDAO = new EventDAO();
            NotificationDAO notifDAO = new NotificationDAO();
            req.setAttribute("events",      eventDAO.getAllActiveEvents());
            req.setAttribute("unreadCount", notifDAO.getUnreadCount());
            req.getRequestDispatcher("/student/dashboard.jsp").forward(req, resp);

        } else if ("ADMIN".equals(role) || "COORDINATOR".equals(role)) {
            // Admin dashboard: load summary counts
            EventDAO eventDAO   = new EventDAO();
            BusDAO   busDAO     = new BusDAO();
            ScheduleDAO schDAO  = new ScheduleDAO();
            NotificationDAO nDAO= new NotificationDAO();
            req.setAttribute("totalEvents",   eventDAO.getAllEvents().size());
            req.setAttribute("activeEvents",  eventDAO.getAllActiveEvents().size());
            req.setAttribute("totalBuses",    busDAO.getAllBuses().size());
            req.setAttribute("availBuses",    busDAO.getAvailableBuses().size());
            req.setAttribute("totalSchedules",schDAO.getAllSchedules().size());
            req.setAttribute("unreadNotifs",  nDAO.getUnreadCount());
            req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);

        } else if ("DRIVER".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/driver/gps-sender.jsp");
        } else {
            resp.sendRedirect(req.getContextPath() + "/login");
        }
    }
}
