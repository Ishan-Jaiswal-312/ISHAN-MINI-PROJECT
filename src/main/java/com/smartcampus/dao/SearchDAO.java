package com.smartcampus.dao;

import com.smartcampus.dsa.RouteGraph;
import com.smartcampus.model.*;
import com.smartcampus.util.DBConnection;

import java.sql.*;
import java.util.*;

/**
 * Intelligent Multi-Criteria Search Engine for the Student Portal.
 * Searches across Buses, Routes, Stops (with timings), Events, and Venues.
 */
public class SearchDAO {

    private final BusDAO busDAO = new BusDAO();
    private final RouteDAO routeDAO = new RouteDAO();
    private final EventDAO eventDAO = new EventDAO();
    private final ScheduleDAO scheduleDAO = new ScheduleDAO();

    public SearchResult executeSearch(String rawQuery) {
        if (rawQuery == null || rawQuery.trim().isEmpty()) {
            return new SearchResult("");
        }

        String query = rawQuery.trim();
        SearchResult result = new SearchResult(query);

        // 1. Search Buses
        List<Bus> matchedBuses = busDAO.searchBuses(query);
        // Also check if user typed a number like "1", match "Bus 1"
        if (query.matches("\\d+")) {
            Bus b = busDAO.getBusByNumber("Bus " + query);
            if (b != null && !containsBus(matchedBuses, b.getBusId())) {
                matchedBuses.add(b);
            }
        }

        for (Bus bus : matchedBuses) {
            SearchResult.BusCardResult busCard = new SearchResult.BusCardResult();
            busCard.setBus(bus);
            busCard.setCancelled("CANCELLED".equalsIgnoreCase(bus.getStatus()));

            // Find schedule for this bus
            List<Schedule> busSchedules = scheduleDAO.getAllSchedulesForBus(bus.getBusId());
            if (!busSchedules.isEmpty()) {
                Schedule s = busSchedules.get(0);
                busCard.setSchedule(s);
                Event e = eventDAO.getEventById(s.getEventId());
                busCard.setEvent(e);

                Route r = routeDAO.getRouteById(s.getRouteId());
                busCard.setRoute(r);
                if (r != null) {
                    List<Stop> stops = routeDAO.getStopsForRoute(r.getRouteId());
                    busCard.setStops(stops);
                }
            } else {
                // If no direct schedule, try to see if route matches bus_id
                Route defaultRoute = routeDAO.getRouteById(bus.getBusId());
                if (defaultRoute != null) {
                    busCard.setRoute(defaultRoute);
                    busCard.setStops(routeDAO.getStopsForRoute(defaultRoute.getRouteId()));
                }
            }

            // If cancelled, check if any replacement bus is assigned
            if (busCard.isCancelled()) {
                if (busCard.getEvent() != null) {
                    Schedule activeSched = scheduleDAO.getScheduleForEvent(busCard.getEvent().getEventId());
                    if (activeSched != null && activeSched.getBusId() != bus.getBusId()) {
                        Bus repBus = busDAO.getBusById(activeSched.getBusId());
                        busCard.setReplacementBus(repBus);
                    }
                }
                if (busCard.getReplacementBus() == null && busCard.getRoute() != null) {
                    List<Schedule> allScheds = scheduleDAO.getAllSchedules();
                    for (Schedule rs : allScheds) {
                        if (rs.getRouteId() == busCard.getRoute().getRouteId() && rs.getBusId() != bus.getBusId() && !"CANCELLED".equalsIgnoreCase(rs.getStatus())) {
                            busCard.setReplacementBus(busDAO.getBusById(rs.getBusId()));
                            break;
                        }
                    }
                }
            }

            // Find Alternative Routes & Alternative Buses using Graph BFS and Campus Connectivity
            if (busCard.getRoute() != null) {
                RouteGraph graph = new RouteGraph();
                List<Route> allRoutes = routeDAO.getAllRoutes();
                List<Schedule> allScheds = scheduleDAO.getAllSchedules();
                graph.buildFromRoutes(allRoutes, routeDAO);

                List<Stop> stops = busCard.getStops();
                int destStopId = (!stops.isEmpty()) ? stops.get(stops.size() - 1).getStopId() : 0;
                List<Integer> nearbyStopIds = (destStopId > 0) ? graph.findNearbyStops(destStopId, 2) : new ArrayList<>();

                List<Route> alternatives = new ArrayList<>();
                for (Route r : allRoutes) {
                    if (r.getRouteId() != busCard.getRoute().getRouteId()) {
                        List<Stop> rStops = routeDAO.getStopsForRoute(r.getRouteId());
                        boolean connected = false;
                        for (Stop st : rStops) {
                            if (destStopId == 0 || nearbyStopIds.contains(st.getStopId()) || st.getStopId() == destStopId || st.getStopName().toLowerCase().contains("college")) {
                                connected = true;
                                break;
                            }
                        }
                        if (connected) {
                            alternatives.add(r);
                        }
                    }
                }
                busCard.setAlternativeRoutes(alternatives);

                // Populate alternative buses running on these routes
                List<SearchResult.BusPassingInfo> altBusInfos = new ArrayList<>();
                for (Route altRoute : alternatives) {
                    SearchResult.BusPassingInfo altInfo = new SearchResult.BusPassingInfo();
                    altInfo.setRoute(altRoute);

                    // Check which bus operates this alternative route
                    for (Schedule sc : allScheds) {
                        if (sc.getRouteId() == altRoute.getRouteId() && !"CANCELLED".equalsIgnoreCase(sc.getStatus())) {
                            Bus ab = busDAO.getBusById(sc.getBusId());
                            if (ab != null && !"CANCELLED".equalsIgnoreCase(ab.getStatus())) {
                                altInfo.setBus(ab);
                                altInfo.setArrivalTime(sc.getArrivalTime());
                                altInfo.setBusStatus(ab.getStatus());
                                break;
                            }
                        }
                    }
                    if (altInfo.getBus() == null) {
                        Bus ab = busDAO.getBusById(altRoute.getRouteId());
                        if (ab != null && !"CANCELLED".equalsIgnoreCase(ab.getStatus())) {
                            altInfo.setBus(ab);
                            altInfo.setArrivalTime("08:00 AM");
                            altInfo.setBusStatus("AVAILABLE");
                        }
                    }
                    if (altInfo.getBus() != null) {
                        altBusInfos.add(altInfo);
                    }
                }
                busCard.setAlternativeBuses(altBusInfos);
            }

            result.getMatchingBuses().add(busCard);
        }

        // 2. Search Stops (Any matching stop name or location)
        List<Stop> matchedStops = routeDAO.searchStops(query);
        for (Stop stop : matchedStops) {
            SearchResult.StopCardResult stopCard = new SearchResult.StopCardResult();
            stopCard.setStop(stop);

            // Find all routes that pass through this stop
            List<Route> passingRoutes = routeDAO.getRoutesPassingThroughStop(stop.getStopId());
            for (Route r : passingRoutes) {
                // Get arrival time at this stop
                List<Stop> routeStops = routeDAO.getStopsForRoute(r.getRouteId());
                String arrivalTimeAtStop = "08:00 AM";
                int stopOrder = 1;
                for (Stop st : routeStops) {
                    if (st.getStopId() == stop.getStopId()) {
                        arrivalTimeAtStop = st.getArrivalTime();
                        stopOrder = st.getStopOrder();
                        break;
                    }
                }

                // Check which bus is assigned to this route
                String sql = "SELECT s.*, b.*, e.* FROM schedules s " +
                             "JOIN buses b ON s.bus_id = b.bus_id " +
                             "LEFT JOIN events e ON s.event_id = e.event_id " +
                             "WHERE s.route_id = ? AND s.status != 'COMPLETED' " +
                             "ORDER BY s.schedule_id DESC LIMIT 1";
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, r.getRouteId());
                    try (ResultSet rs = ps.executeQuery()) {
                        SearchResult.BusPassingInfo passingInfo = new SearchResult.BusPassingInfo();
                        passingInfo.setRoute(r);
                        passingInfo.setArrivalTime(arrivalTimeAtStop);
                        passingInfo.setStopOrder(stopOrder);

                        if (rs.next()) {
                            Bus b = new Bus();
                            b.setBusId(rs.getInt("b.bus_id"));
                            b.setBusNumber(rs.getString("b.bus_number"));
                            b.setDriverName(rs.getString("b.driver_name"));
                            b.setStatus(rs.getString("b.status"));
                            passingInfo.setBus(b);
                            passingInfo.setBusStatus(b.getStatus());

                            Event ev = new Event();
                            ev.setEventId(rs.getInt("e.event_id"));
                            ev.setEventName(rs.getString("e.event_name"));
                            ev.setVenue(rs.getString("e.venue"));
                            passingInfo.setEvent(ev);
                        } else {
                            // Default mock fallback to route ID matching bus ID
                            Bus b = busDAO.getBusById(r.getRouteId());
                            if (b != null) {
                                passingInfo.setBus(b);
                                passingInfo.setBusStatus(b.getStatus());
                            }
                        }
                        stopCard.getBusesPassing().add(passingInfo);
                    }
                } catch (SQLException e) {
                    System.err.println("[SearchDAO] Stop route bus query error: " + e.getMessage());
                }
            }
            result.getMatchingStops().add(stopCard);
        }

        // 3. Search Events (Event Name or Venue)
        List<Event> matchedEvents = eventDAO.searchEvents(query);
        for (Event event : matchedEvents) {
            SearchResult.EventCardResult eventCard = new SearchResult.EventCardResult();
            eventCard.setEvent(event);

            Schedule s = scheduleDAO.getScheduleForEvent(event.getEventId());
            if (s == null) {
                s = scheduleDAO.getLatestScheduleForEvent(event.getEventId());
            }

            if (s != null) {
                eventCard.setSchedule(s);
                Bus b = busDAO.getBusById(s.getBusId());
                eventCard.setBus(b);

                Route r = routeDAO.getRouteById(s.getRouteId());
                eventCard.setRoute(r);
                if (r != null) {
                    eventCard.setStops(routeDAO.getStopsForRoute(r.getRouteId()));
                }

                if (b != null && "CANCELLED".equalsIgnoreCase(b.getStatus())) {
                    // Check replacement
                    Schedule repSched = scheduleDAO.getScheduleForEvent(event.getEventId());
                    if (repSched != null && repSched.getBusId() != b.getBusId()) {
                        eventCard.setReplacementBus(busDAO.getBusById(repSched.getBusId()));
                    }
                }
            }
            result.getMatchingEvents().add(eventCard);
        }

        // 4. Also check if query matches a Route name directly
        List<Route> matchedRoutes = routeDAO.searchRoutes(query);
        for (Route r : matchedRoutes) {
            boolean alreadyIncluded = false;
            for (SearchResult.BusCardResult bcr : result.getMatchingBuses()) {
                if (bcr.getRoute() != null && bcr.getRoute().getRouteId() == r.getRouteId()) {
                    alreadyIncluded = true;
                    break;
                }
            }
            if (!alreadyIncluded) {
                // Find schedule or bus for this route
                String sql = "SELECT bus_id, event_id FROM schedules WHERE route_id = ? ORDER BY schedule_id DESC LIMIT 1";
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, r.getRouteId());
                    try (ResultSet rs = ps.executeQuery()) {
                        SearchResult.BusCardResult bcr = new SearchResult.BusCardResult();
                        bcr.setRoute(r);
                        bcr.setStops(routeDAO.getStopsForRoute(r.getRouteId()));
                        if (rs.next()) {
                            Bus b = busDAO.getBusById(rs.getInt("bus_id"));
                            bcr.setBus(b);
                            Event ev = eventDAO.getEventById(rs.getInt("event_id"));
                            bcr.setEvent(ev);
                        } else {
                            Bus b = busDAO.getBusById(r.getRouteId());
                            bcr.setBus(b);
                        }
                        result.getMatchingBuses().add(bcr);
                    }
                } catch (SQLException ignored) {}
            }
        }

        return result;
    }

    private boolean containsBus(List<Bus> list, int busId) {
        for (Bus b : list) {
            if (b.getBusId() == busId) return true;
        }
        return false;
    }
}
