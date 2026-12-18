package com.smartcampus.servlet;

import com.smartcampus.dao.*;
import com.smartcampus.model.*;
import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * StudentSearchServlet: Handles smart search across buses, routes, stops, and events,
 * as well as targeted event bus tracking info.
 * URL: /student/search
 */
@WebServlet("/student/search")
public class StudentSearchServlet extends HttpServlet {

    private final SearchDAO searchDAO = new SearchDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        processRequest(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        processRequest(req, resp);
    }

    private void processRequest(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String query = req.getParameter("query");
        String eventIdParam = req.getParameter("eventId");

        // 1. SMART SEARCH REQUEST
        if (query != null && !query.trim().isEmpty()) {
            SearchResult searchResult = searchDAO.executeSearch(query.trim());
            req.setAttribute("searchResult", searchResult);
            req.setAttribute("searchQuery", query.trim());

            // Load student dashboard data as well so the user stays on their dashboard
            EventDAO eventDAO = new EventDAO();
            NotificationDAO notifDAO = new NotificationDAO();
            req.setAttribute("events", eventDAO.getAllActiveEvents());
            req.setAttribute("unreadCount", notifDAO.getUnreadCount());

            req.getRequestDispatcher("/student/dashboard.jsp").forward(req, resp);
            return;
        }

        // 2. SPECIFIC EVENT BUS INFO REQUEST
        if (eventIdParam != null && !eventIdParam.trim().isEmpty()) {
            try {
                int eventId = Integer.parseInt(eventIdParam.trim());
                ScheduleDAO scheduleDAO = new ScheduleDAO();
                BusDAO busDAO = new BusDAO();
                RouteDAO routeDAO = new RouteDAO();
                EventDAO eventDAO = new EventDAO();
                GPSLocationDAO gpsDAO = new GPSLocationDAO();

                Schedule schedule = scheduleDAO.getScheduleForEvent(eventId);
                if (schedule == null) {
                    schedule = scheduleDAO.getLatestScheduleForEvent(eventId);
                }
                Event event = eventDAO.getEventById(eventId);

                req.setAttribute("event", event);
                req.setAttribute("schedule", schedule);

                if (schedule != null) {
                    Bus bus = busDAO.getBusById(schedule.getBusId());
                    Route route = routeDAO.getRouteById(schedule.getRouteId());
                    List<Stop> stops = routeDAO.getStopsForRoute(schedule.getRouteId());
                    List<GPSLocation> gpsLocs = gpsDAO.getLocationsForEvent(eventId);

                    req.setAttribute("bus", bus);
                    req.setAttribute("route", route);
                    req.setAttribute("stops", stops);
                    req.setAttribute("gpsLocs", gpsLocs);
                    req.setAttribute("hasGPS", (gpsLocs != null && !gpsLocs.isEmpty()));

                    // If cancelled, check if replacement bus assigned and find alternative buses
                    if (bus != null && "CANCELLED".equalsIgnoreCase(bus.getStatus())) {
                        Schedule activeSched = scheduleDAO.getScheduleForEvent(eventId);
                        if (activeSched != null && activeSched.getBusId() != bus.getBusId()) {
                            req.setAttribute("replacementBus", busDAO.getBusById(activeSched.getBusId()));
                        }

                        // Also find alternative buses running to the campus
                        List<Route> allRoutes = routeDAO.getAllRoutes();
                        List<Schedule> allScheds = scheduleDAO.getAllSchedules();
                        List<SearchResult.BusPassingInfo> altBuses = new java.util.ArrayList<>();
                        for (Route r : allRoutes) {
                            if (route == null || r.getRouteId() != route.getRouteId()) {
                                for (Schedule sc : allScheds) {
                                    if (sc.getRouteId() == r.getRouteId() && !"CANCELLED".equalsIgnoreCase(sc.getStatus())) {
                                        Bus ab = busDAO.getBusById(sc.getBusId());
                                        if (ab != null && !"CANCELLED".equalsIgnoreCase(ab.getStatus())) {
                                            SearchResult.BusPassingInfo info = new SearchResult.BusPassingInfo();
                                            info.setRoute(r);
                                            info.setBus(ab);
                                            info.setArrivalTime(sc.getArrivalTime());
                                            info.setBusStatus(ab.getStatus());
                                            altBuses.add(info);
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                        req.setAttribute("alternativeBuses", altBuses);
                    }
                }

                req.getRequestDispatcher("/student/bus-info.jsp").forward(req, resp);
                return;
            } catch (NumberFormatException ignored) {}
        }

        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }
}
