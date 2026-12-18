package com.smartcampus.servlet;

import com.smartcampus.dao.GPSLocationDAO;
import com.smartcampus.model.GPSLocation;
import com.smartcampus.os.GPSUpdateThread;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

/**
 * ENGINE: GPS Tracking + OS + Web Technologies
 * GPSServlet handles:
 * - POST: Driver sends their location -> queued to OS GPSUpdateThread
 * - GET:  Student polls for bus location -> returns JSON
 * URL: /gps
 */
@WebServlet("/gps")
public class GPSServlet extends HttpServlet {

    @Override
    public void init() {
        // OS ENGINE: Start background GPS processing thread when app starts
        GPSUpdateThread.getInstance();
    }

    /**
     * Driver sends GPS coordinates to server.
     * Non-blocking: submitted to GPSUpdateThread queue immediately.
     */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            int    busId     = Integer.parseInt(req.getParameter("busId"));
            double latitude  = Double.parseDouble(req.getParameter("latitude"));
            double longitude = Double.parseDouble(req.getParameter("longitude"));

            // Create location object
            GPSLocation loc = new GPSLocation(busId, latitude, longitude);

            // OS ENGINE: Submit to background thread queue (non-blocking!)
            GPSUpdateThread.submitUpdate(loc);

            out.print("{\"status\":\"ok\",\"message\":\"Location queued for update\"}");
        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"status\":\"error\",\"message\":\"Invalid parameters\"}");
        }
    }

    /**
     * Student polls for latest bus location.
     * Supports ?busId=X or ?eventId=X query params.
     */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        GPSLocationDAO gpsDAO = new GPSLocationDAO();
        String busIdParam   = req.getParameter("busId");
        String eventIdParam = req.getParameter("eventId");

        try {
            if (busIdParam != null) {
                // Get location for specific bus
                int busId = Integer.parseInt(busIdParam);
                GPSLocation loc = gpsDAO.getLatestLocationForBus(busId);
                if (loc != null) {
                    out.print(locationToJson(loc));
                } else {
                    out.print("{\"status\":\"no_data\",\"message\":\"No GPS data yet for this bus\"}");
                }
            } else if (eventIdParam != null) {
                // Get locations for all buses assigned to this event
                int eventId = Integer.parseInt(eventIdParam);
                List<GPSLocation> locs = gpsDAO.getLocationsForEvent(eventId);
                if (!locs.isEmpty()) {
                    out.print(locationToJson(locs.get(0)));  // Return first/primary bus
                } else {
                    out.print("{\"status\":\"no_data\",\"message\":\"No GPS data for this event\"}");
                }
            } else {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"status\":\"error\",\"message\":\"Provide busId or eventId parameter\"}");
            }
        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"status\":\"error\",\"message\":\"Invalid ID parameter\"}");
        }
    }

    /** Convert GPSLocation to JSON string */
    private String locationToJson(GPSLocation loc) {
        return String.format(
            "{\"busId\":%d,\"latitude\":%.8f,\"longitude\":%.8f,\"busNumber\":\"%s\",\"updatedAt\":\"%s\"}",
            loc.getBusId(), loc.getLatitude(), loc.getLongitude(),
            loc.getBusNumber() != null ? loc.getBusNumber() : "",
            loc.getUpdatedAt() != null ? loc.getUpdatedAt().toString() : ""
        );
    }
}
