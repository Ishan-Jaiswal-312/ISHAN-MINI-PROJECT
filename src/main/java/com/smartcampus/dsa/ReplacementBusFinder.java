package com.smartcampus.dsa;

import com.smartcampus.dao.BusDAO;
import com.smartcampus.dao.RouteDAO;
import com.smartcampus.dao.ScheduleDAO;
import com.smartcampus.model.Bus;
import com.smartcampus.model.Route;
import com.smartcampus.model.Schedule;

import java.util.List;

/**
 * ENGINE: DSA (Data Structures and Algorithms)
 *
 * ReplacementBusFinder - Finds a replacement bus when a scheduled bus is cancelled.
 *
 * ALGORITHM: Linear Search with Conflict Filtering
 *
 * When a bus is cancelled:
 * 1. Get all AVAILABLE buses from DB
 * 2. For each available bus, use ScheduleConflictDetector to check
 *    if it has a time conflict with the cancelled bus's time slot
 * 3. Return the FIRST bus with no conflict (greedy selection)
 *
 * This is a classic resource allocation problem.
 * Real systems use optimization algorithms; here we use simple linear search
 * which is sufficient for small fleets (typical campus scenario).
 */
public class ReplacementBusFinder {

    /** DSA tool: used to detect scheduling conflicts */
    private final ScheduleConflictDetector conflictDetector = new ScheduleConflictDetector();

    /**
     * Find a replacement bus for a cancelled schedule.
     *
     * @param cancelledBusId  The bus ID that was cancelled
     * @param eventId         The event that needs a bus
     * @param scheduleDAO     DAO to get schedule details
     * @param busDAO          DAO to get available buses
     * @return                A suitable replacement Bus, or null if none available
     */
    public Bus findReplacement(int cancelledBusId, int eventId,
                               ScheduleDAO scheduleDAO, BusDAO busDAO) {
        // Step 1: Get the cancelled schedule to know the time slot needed
        Schedule cancelledSchedule = scheduleDAO.getScheduleForEvent(eventId);
        return findReplacement(cancelledSchedule, cancelledBusId, scheduleDAO, busDAO);
    }

    /**
     * Overloaded method: Find a replacement bus using an already-retrieved schedule object.
     * Useful when the schedule was already marked as CANCELLED before replacement search.
     *
     * @param cancelledSchedule The schedule requiring replacement
     * @param cancelledBusId    The cancelled bus ID
     * @param scheduleDAO       DAO for checking conflicts
     * @param busDAO            DAO for fetching available fleet
     * @return                  Replacement Bus or null
     */
    public Bus findReplacement(Schedule cancelledSchedule, int cancelledBusId,
                               ScheduleDAO scheduleDAO, BusDAO busDAO) {

        if (cancelledSchedule == null) {
            System.out.println("[ReplacementFinder] No schedule provided for replacement search.");
            return null;
        }

        String proposedDate  = cancelledSchedule.getScheduleDate() != null
                             ? cancelledSchedule.getScheduleDate().toString() : "";
        String proposedStart = cancelledSchedule.getDepartureTime();
        String proposedEnd   = cancelledSchedule.getArrivalTime();

        // Step 2: Get all available buses (not the cancelled one)
        List<Bus> availableBuses = busDAO.getAvailableBuses();

        System.out.println("[ReplacementFinder] Searching " + availableBuses.size()
            + " available buses for replacement...");

        // Step 3: Linear search - find first bus without a time conflict
        for (Bus candidate : availableBuses) {
            // Skip if this is the same bus that was cancelled
            if (candidate.getBusId() == cancelledBusId) continue;

            // Check if candidate bus has a time conflict
            boolean hasConflict = conflictDetector.busHasConflict(
                candidate.getBusId(),
                proposedDate,
                proposedStart,
                proposedEnd,
                scheduleDAO
            );

            if (!hasConflict) {
                // Found a replacement!
                System.out.println("[ReplacementFinder] Replacement found: Bus "
                    + candidate.getBusNumber() + " (ID: " + candidate.getBusId() + ")");
                return candidate;
            }
        }

        // No replacement available
        System.out.println("[ReplacementFinder] No replacement bus available for schedule "
            + cancelledSchedule.getScheduleId() + " (event " + cancelledSchedule.getEventId() + ")");
        return null;
    }

    /**
     * Find an alternative route to a destination using graph BFS.
     * When a route is cancelled, this method finds another route
     * that passes through stops near the original destination.
     *
     * @param destinationStopId  The stop the student needs to reach
     * @param graph              Pre-built RouteGraph from DSA engine
     * @param routeDAO           DAO to fetch route details
     * @return                   A Route that connects to the destination area, or null
     */
    public Route findAlternativeRoute(int destinationStopId, RouteGraph graph, RouteDAO routeDAO) {
        // Find stops within 2 hops of the destination
        List<Integer> nearbyStopIds = graph.findNearbyStops(destinationStopId, 2);

        System.out.println("[ReplacementFinder] Looking for alternative routes near stop "
            + destinationStopId + ". Nearby stops: " + nearbyStopIds);

        if (nearbyStopIds.isEmpty()) return null;

        // Check each route to see if it passes through any nearby stop
        List<Route> allRoutes = routeDAO.getAllRoutes();
        for (Route route : allRoutes) {
            // Get stops for this route
            var stops = routeDAO.getStopsForRoute(route.getRouteId());
            for (var stop : stops) {
                // If this route passes through a nearby stop, it's an alternative
                if (nearbyStopIds.contains(stop.getStopId())) {
                    System.out.println("[ReplacementFinder] Alternative route: " + route.getRouteName());
                    return route;
                }
            }
        }
        return null;
    }
}
