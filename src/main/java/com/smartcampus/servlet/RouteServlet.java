package com.smartcampus.servlet;

import com.smartcampus.dao.NotificationDAO;
import com.smartcampus.dao.RouteDAO;
import com.smartcampus.model.Route;
import com.smartcampus.model.Stop;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.*;

/**
 * RouteServlet: Manages routes, stops, and individual stop-wise arrival timings.
 * Fully accessible to Admin and Coordinator.
 * Students are strictly forbidden from modifying route configurations.
 * URL: /routes
 */
@WebServlet("/routes")
public class RouteServlet extends HttpServlet {

    private final RouteDAO routeDAO = new RouteDAO();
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

        List<Route> routes = routeDAO.getAllRoutes();
        Map<Integer, List<Stop>> routeStopsMap = new LinkedHashMap<>();
        for (Route route : routes) {
            routeStopsMap.put(route.getRouteId(), routeDAO.getStopsForRoute(route.getRouteId()));
        }

        req.setAttribute("routes",        routes);
        req.setAttribute("routeStopsMap", routeStopsMap);
        req.setAttribute("allStops",      routeDAO.getAllStops());
        req.getRequestDispatcher("/admin/routes.jsp").forward(req, resp);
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
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You do not have permission to modify routes.");
            return;
        }

        String action = req.getParameter("action");

        if ("create".equals(action)) {
            Route route = new Route();
            route.setRouteName(req.getParameter("routeName"));
            route.setOrigin(req.getParameter("origin"));
            route.setDestination(req.getParameter("destination"));
            route.setDescription(req.getParameter("description"));
            routeDAO.createRoute(route);

            notificationDAO.emit(
                "New Transit Route Created",
                "Route '" + route.getRouteName() + "' from " + route.getOrigin() + " to " + route.getDestination() + " is now active.",
                "UPDATE", null, null, "ALL"
            );

        } else if ("update".equals(action)) {
            int routeId = Integer.parseInt(req.getParameter("routeId"));
            Route route = new Route();
            route.setRouteId(routeId);
            route.setRouteName(req.getParameter("routeName"));
            route.setOrigin(req.getParameter("origin"));
            route.setDestination(req.getParameter("destination"));
            route.setDescription(req.getParameter("description"));
            routeDAO.updateRoute(route);

            notificationDAO.emit(
                "Route Details Updated",
                "Route '" + route.getRouteName() + "' details have been updated. Please verify updated waypoints.",
                "UPDATE", null, null, "ALL"
            );

        } else if ("delete".equals(action)) {
            int routeId = Integer.parseInt(req.getParameter("routeId"));
            routeDAO.deleteRoute(routeId);

        } else if ("addstop".equals(action)) {
            int routeId        = Integer.parseInt(req.getParameter("routeId"));
            int stopId         = Integer.parseInt(req.getParameter("stopId"));
            int stopOrder      = Integer.parseInt(req.getParameter("stopOrder"));
            String arrivalTime = req.getParameter("arrivalTime");

            routeDAO.addStopToRoute(routeId, stopId, stopOrder, arrivalTime);

            Stop s = routeDAO.getStopById(stopId);
            Route r = routeDAO.getRouteById(routeId);
            if (s != null && r != null) {
                notificationDAO.emit(
                    "Stop Added to Route",
                    "Stop '" + s.getStopName() + "' added to " + r.getRouteName() + " with arrival time " + arrivalTime + ".",
                    "UPDATE", null, null, "ALL"
                );
            }

        } else if ("createstop".equals(action)) {
            // Admin/Coordinator creating a brand new stop in the campus network
            String stopName = req.getParameter("stopName");
            String location = req.getParameter("location");
            double lat = 15.3647;
            double lon = 75.1240;
            try {
                if (req.getParameter("latitude") != null && !req.getParameter("latitude").isEmpty())
                    lat = Double.parseDouble(req.getParameter("latitude"));
                if (req.getParameter("longitude") != null && !req.getParameter("longitude").isEmpty())
                    lon = Double.parseDouble(req.getParameter("longitude"));
            } catch (NumberFormatException ignored) {}

            Stop newStop = new Stop(stopName, location, lat, lon);
            int newStopId = routeDAO.createStop(newStop);

            // If an optional route was specified, link it immediately
            String routeIdParam = req.getParameter("routeId");
            if (routeIdParam != null && !routeIdParam.isEmpty() && newStopId > 0) {
                int rId = Integer.parseInt(routeIdParam);
                int order = 1;
                try { order = Integer.parseInt(req.getParameter("stopOrder")); } catch (Exception ignored) {}
                String arrTime = req.getParameter("arrivalTime");
                routeDAO.addStopToRoute(rId, newStopId, order, arrTime);
            }

        } else if ("updatestoptiming".equals(action)) {
            int routeId        = Integer.parseInt(req.getParameter("routeId"));
            int stopId         = Integer.parseInt(req.getParameter("stopId"));
            int stopOrder      = Integer.parseInt(req.getParameter("stopOrder"));
            String arrivalTime = req.getParameter("arrivalTime");

            routeDAO.updateStopTiming(routeId, stopId, arrivalTime, stopOrder);

            Stop s = routeDAO.getStopById(stopId);
            Route r = routeDAO.getRouteById(routeId);
            if (s != null && r != null) {
                notificationDAO.emit(
                    "Bus Stop Timing Updated",
                    "Arrival time at '" + s.getStopName() + "' on " + r.getRouteName() + " has been updated to " + arrivalTime + ".",
                    "UPDATE", null, null, "ALL"
                );
            }

        } else if ("removestop".equals(action)) {
            int routeId = Integer.parseInt(req.getParameter("routeId"));
            int stopId  = Integer.parseInt(req.getParameter("stopId"));
            routeDAO.removeStopFromRoute(routeId, stopId);
        }

        resp.sendRedirect(req.getContextPath() + "/routes");
    }
}
