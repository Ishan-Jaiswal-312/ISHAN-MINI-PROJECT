package com.smartcampus.model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * Unified model encapsulating search results for Student Smart Search.
 */
public class SearchResult implements Serializable {

    private static final long serialVersionUID = 1L;

    private String query;
    private List<BusCardResult> matchingBuses = new ArrayList<>();
    private List<StopCardResult> matchingStops = new ArrayList<>();
    private List<EventCardResult> matchingEvents = new ArrayList<>();
    private boolean hasResults = false;

    public SearchResult() {}

    public SearchResult(String query) {
        this.query = query;
    }

    public String getQuery() { return query; }
    public void setQuery(String query) { this.query = query; }

    public List<BusCardResult> getMatchingBuses() { return matchingBuses; }
    public void setMatchingBuses(List<BusCardResult> matchingBuses) { this.matchingBuses = matchingBuses; }

    public List<StopCardResult> getMatchingStops() { return matchingStops; }
    public void setMatchingStops(List<StopCardResult> matchingStops) { this.matchingStops = matchingStops; }

    public List<EventCardResult> getMatchingEvents() { return matchingEvents; }
    public void setMatchingEvents(List<EventCardResult> matchingEvents) { this.matchingEvents = matchingEvents; }

    public boolean isHasResults() {
        return (!matchingBuses.isEmpty() || !matchingStops.isEmpty() || !matchingEvents.isEmpty());
    }

    // Sub-result for a Bus match
    public static class BusCardResult implements Serializable {
        private static final long serialVersionUID = 1L;
        private Bus bus;
        private Route route;
        private List<Stop> stops = new ArrayList<>();
        private Schedule schedule;
        private Event event;
        private Bus replacementBus;
        private boolean isCancelled;
        private List<Route> alternativeRoutes = new ArrayList<>();

        public Bus getBus() { return bus; }
        public void setBus(Bus bus) { this.bus = bus; }
        public Bus getAssignedBus() { return bus; }

        public Route getRoute() { return route; }
        public void setRoute(Route route) { this.route = route; }

        public List<Stop> getStops() { return stops; }
        public void setStops(List<Stop> stops) { this.stops = stops; }

        public Schedule getSchedule() { return schedule; }
        public void setSchedule(Schedule schedule) { this.schedule = schedule; }

        public Event getEvent() { return event; }
        public void setEvent(Event event) { this.event = event; }

        public Bus getReplacementBus() { return replacementBus; }
        public void setReplacementBus(Bus replacementBus) { this.replacementBus = replacementBus; }

        public boolean isCancelled() { return isCancelled; }
        public void setCancelled(boolean cancelled) { isCancelled = cancelled; }

        public List<Route> getAlternativeRoutes() { return alternativeRoutes; }
        public void setAlternativeRoutes(List<Route> alternativeRoutes) { this.alternativeRoutes = alternativeRoutes; }

        private List<BusPassingInfo> alternativeBuses = new ArrayList<>();
        public List<BusPassingInfo> getAlternativeBuses() { return alternativeBuses; }
        public void setAlternativeBuses(List<BusPassingInfo> alternativeBuses) { this.alternativeBuses = alternativeBuses; }
    }

    // Sub-result for a Stop match (shows all buses passing through and timings)
    public static class StopCardResult implements Serializable {
        private static final long serialVersionUID = 1L;
        private Stop stop;
        private List<BusPassingInfo> busesPassing = new ArrayList<>();

        public Stop getStop() { return stop; }
        public void setStop(Stop stop) { this.stop = stop; }

        public List<BusPassingInfo> getBusesPassing() { return busesPassing; }
        public void setBusesPassing(List<BusPassingInfo> busesPassing) { this.busesPassing = busesPassing; }
    }

    // Details of a bus passing a stop
    public static class BusPassingInfo implements Serializable {
        private static final long serialVersionUID = 1L;
        private Bus bus;
        private Route route;
        private String arrivalTime;
        private int stopOrder;
        private String busStatus;
        private Event event;

        public Bus getBus() { return bus; }
        public void setBus(Bus bus) { this.bus = bus; }
        public Bus getAssignedBus() { return bus; }

        public Route getRoute() { return route; }
        public void setRoute(Route route) { this.route = route; }

        public String getArrivalTime() { return arrivalTime; }
        public void setArrivalTime(String arrivalTime) { this.arrivalTime = arrivalTime; }

        public int getStopOrder() { return stopOrder; }
        public void setStopOrder(int stopOrder) { this.stopOrder = stopOrder; }

        public String getBusStatus() { return busStatus; }
        public void setBusStatus(String busStatus) { this.busStatus = busStatus; }

        public Event getEvent() { return event; }
        public void setEvent(Event event) { this.event = event; }
    }

    // Sub-result for an Event match
    public static class EventCardResult implements Serializable {
        private static final long serialVersionUID = 1L;
        private Event event;
        private Bus bus;
        private Route route;
        private Schedule schedule;
        private List<Stop> stops = new ArrayList<>();
        private Bus replacementBus;

        public Event getEvent() { return event; }
        public void setEvent(Event event) { this.event = event; }

        public Bus getBus() { return bus; }
        public void setBus(Bus bus) { this.bus = bus; }
        public Bus getAssignedBus() { return bus; }

        public Route getRoute() { return route; }
        public void setRoute(Route route) { this.route = route; }

        public Schedule getSchedule() { return schedule; }
        public void setSchedule(Schedule schedule) { this.schedule = schedule; }

        public List<Stop> getStops() { return stops; }
        public void setStops(List<Stop> stops) { this.stops = stops; }

        public Bus getReplacementBus() { return replacementBus; }
        public void setReplacementBus(Bus replacementBus) { this.replacementBus = replacementBus; }
    }
}
