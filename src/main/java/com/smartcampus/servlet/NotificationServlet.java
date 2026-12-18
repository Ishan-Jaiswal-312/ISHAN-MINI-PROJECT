package com.smartcampus.servlet;

import com.smartcampus.dao.NotificationDAO;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * NotificationServlet: Manages viewing and dispatching campus transportation alerts.
 * URL: /notifications
 */
@WebServlet("/notifications")
public class NotificationServlet extends HttpServlet {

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
            req.setAttribute("notifications", notificationDAO.getStudentNotifications());
            req.setAttribute("unreadCount",   notificationDAO.getUnreadCount());
            req.getRequestDispatcher("/student/notifications.jsp").forward(req, resp);
        } else {
            req.setAttribute("notifications", notificationDAO.getAllNotifications());
            req.setAttribute("unreadCount",   notificationDAO.getUnreadCount());
            req.getRequestDispatcher("/admin/notifications.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");

        if ("broadcast".equals(action)) {
            // Admin or Coordinator broadcasting a custom announcement
            String role = SessionUtil.getRole(req);
            if (!"ADMIN".equals(role) && !"COORDINATOR".equals(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied.");
                return;
            }
            String title = req.getParameter("title");
            String message = req.getParameter("message");
            String type = req.getParameter("type");
            String target = req.getParameter("targetRole");

            notificationDAO.emit(title, message, type != null ? type : "GENERAL", null, null, target != null ? target : "ALL");

        } else if ("markread".equals(action)) {
            int notifId = Integer.parseInt(req.getParameter("notificationId"));
            notificationDAO.markAsRead(notifId);

        } else if ("markallread".equals(action)) {
            notificationDAO.getAllNotifications().forEach(n -> notificationDAO.markAsRead(n.getNotificationId()));
        }

        resp.sendRedirect(req.getContextPath() + "/notifications");
    }
}
