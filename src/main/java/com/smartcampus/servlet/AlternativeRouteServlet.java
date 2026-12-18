package com.smartcampus.servlet;

import com.smartcampus.dao.RouteDAO;
import com.smartcampus.dsa.RouteGraph;
import com.smartcampus.model.Route;
import com.smartcampus.model.Stop;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

/**
 * ENGINE: DSA + Web Technologies
 *
 * AlternativeRouteServlet - Suggests alternative routes using RouteGraph BFS.
 *
 * When a student's primary bus route is cancelled, this endpoint can suggest
 * nearby alternative routes. The DSA RouteGraph's findNearbyStops() method
 * is used to find stops within 2 hops of the destination stop.
 *
 * URL: GET /alternative-route?destinationStopId=X
 * Response: JSON array of alternative routes
 */
@WebServlet("/alternative-route")
public class AlternativeRouteServlet extends HttpServlet {

    /**
     * GET: Find alternative routes near a given destination stop.
     *
     * @param req   HTTP Request with 'destinationStopId' parameter
     * @param resp  HTTP Response returns JSON
     */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        String stopIdParam = req.getParameter("destinationStopId");
        if (stopIdParam == null || stopIdParam.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"error\":\"destinationStopId parameter is required\"}");
            return;
        }

        int destinationStopId;
        try {
            destinationStopId = Integer.parseInt(stopIdParam);
        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"error\":\"Invalid destinationStopId\"}");
            return;
        }

        RouteDAO routeDAO = new RouteDAO();

        // Step 1: Build the RouteGraph from all routes in the database
        // DSA Engine: constructs adjacency list from route-stop relationships
        RouteGraph graph = new RouteGraph();
        List<Route> allRoutes = routeDAO.getAllRoutes();
        graph.buildFromRoutes(allRoutes, routeDAO);  // Creates edges between consecutive stops

        // Step 2: Find stops within 2 hops of the destination using BFS
        List<Integer> nearbyStopIds = graph.findNearbyStops(destinationStopId, 2);

        // Step 3: Find routes that pass through any nearby stop
        StringBuilder jsonArray = new StringBuilder("[");
        boolean first = true;

        for (Route route : allRoutes) {
            List<Stop> stops = routeDAO.getStopsForRoute(route.getRouteId());
            boolean routeIsAlternative = false;

            // Check if this route passes through any nearby stop
            for (Stop stop : stops) {
                if (nearbyStopIds.contains(stop.getStopId())
                    || stop.getStopId() == destinationStopId) {
                    routeIsAlternative = true;
                    break;
                }
            }

            if (routeIsAlternative) {
                if (!first) jsonArray.append(",");
                first = false;

                // Build JSON for this route with its stops
                jsonArray.append("{")
                    .append("\"routeId\":").append(route.getRouteId()).append(",")
                    .append("\"routeName\":\"").append(escapeJson(route.getRouteName())).append("\",")
                    .append("\"origin\":\"").append(escapeJson(route.getOrigin())).append("\",")
                    .append("\"destination\":\"").append(escapeJson(route.getDestination())).append("\",")
                    .append("\"stops\":[");

                for (int i = 0; i < stops.size(); i++) {
                    Stop s = stops.get(i);
                    if (i > 0) jsonArray.append(",");
                    jsonArray.append("{")
                        .append("\"stopId\":").append(s.getStopId()).append(",")
                        .append("\"stopName\":\"").append(escapeJson(s.getStopName())).append("\",")
                        .append("\"latitude\":").append(s.getLatitude()).append(",")
                        .append("\"longitude\":").append(s.getLongitude())
                        .append("}");
                }
                jsonArray.append("]}");
            }
        }

        jsonArray.append("]");
        out.print(jsonArray.toString());
    }

    /** Escape special characters for JSON string safety */
    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}
