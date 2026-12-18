package com.smartcampus.servlet;

import com.smartcampus.dao.BusDAO;
import com.smartcampus.dao.NotificationDAO;
import com.smartcampus.model.Bus;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * BusServlet: Handles bus fleet management for Admin and Coordinator.
 * Students are strictly forbidden from modifying fleet data.
 * Capacity has been removed as per specification.
 * URL: /buses
 */
@WebServlet("/buses")
public class BusServlet extends HttpServlet {

    private final BusDAO busDAO = new BusDAO();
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

        req.setAttribute("buses", busDAO.getAllBuses());
        req.getRequestDispatcher("/admin/buses.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // STRICT ROLE ENFORCEMENT: Only ADMIN or COORDINATOR can modify fleet
        String role = SessionUtil.getRole(req);
        if (!"ADMIN".equals(role) && !"COORDINATOR".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You do not have permission to modify bus fleet.");
            return;
        }

        String action = req.getParameter("action");

        if ("create".equals(action)) {
            String busNumber   = req.getParameter("busNumber");
            String driverName  = req.getParameter("driverName");
            String driverPhone = req.getParameter("driverPhone");

            if (busNumber != null && !busNumber.trim().isEmpty()) {
                Bus bus = new Bus();
                bus.setBusNumber(busNumber.trim());
                bus.setDriverName(driverName != null ? driverName.trim() : "Assigned Driver");
                bus.setDriverPhone(driverPhone != null ? driverPhone.trim() : "");
                bus.setStatus("AVAILABLE");
                busDAO.createBus(bus);

                // Notify students of fleet addition
                notificationDAO.emit(
                    "New Bus Added to Fleet",
                    "A new vehicle (" + bus.getBusNumber() + ") has been added to the campus transport fleet.",
                    "GENERAL", null, null, "ALL"
                );
            }

        } else if ("update".equals(action)) {
            int busId          = Integer.parseInt(req.getParameter("busId"));
            String busNumber   = req.getParameter("busNumber");
            String driverName  = req.getParameter("driverName");
            String driverPhone = req.getParameter("driverPhone");
            String status      = req.getParameter("status");

            Bus bus = new Bus();
            bus.setBusId(busId);
            bus.setBusNumber(busNumber != null ? busNumber.trim() : "Bus " + busId);
            bus.setDriverName(driverName != null ? driverName.trim() : "");
            bus.setDriverPhone(driverPhone != null ? driverPhone.trim() : "");
            bus.setStatus(status != null ? status : "AVAILABLE");
            busDAO.updateBus(bus);

        } else if ("cancel".equals(action)) {
            int busId = Integer.parseInt(req.getParameter("busId"));
            Bus bus = busDAO.getBusById(busId);
            busDAO.cancelBus(busId);

            if (bus != null) {
                notificationDAO.emit(
                    "Bus Cancelled: " + bus.getBusNumber(),
                    bus.getBusNumber() + " has been marked CANCELLED for maintenance. Please check your dashboard for replacement bus assignments.",
                    "CANCELLATION", null, busId, "ALL"
                );
            }

        } else if ("delete".equals(action)) {
            int busId = Integer.parseInt(req.getParameter("busId"));
            busDAO.deleteBus(busId);
        }

        resp.sendRedirect(req.getContextPath() + "/buses");
    }
}
