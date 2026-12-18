package com.smartcampus.dsa;

import com.smartcampus.dao.RouteDAO;
import com.smartcampus.model.Route;
import com.smartcampus.model.Stop;

import java.util.*;

/**
 * ENGINE: DSA (Data Structures and Algorithms)
 *
 * RouteGraph - Graph representation of bus stops for path-finding.
 *
 * This class implements an UNDIRECTED GRAPH using an ADJACENCY LIST.
 * Data Structure Used: HashMap where:
 *   - Key   = Stop ID (Integer)
 *   - Value = List of connected Stop IDs (neighbors)
 *
 * Example Graph (College -> CBT -> Port -> Lake):
 *   1 -> [2]
 *   2 -> [1, 3]
 *   3 -> [2, 4]
 *   4 -> [3]
 *
 * Algorithm Used: BFS (Breadth-First Search)
 * Time Complexity: O(V + E) where V=stops, E=connections
 * Space Complexity: O(V) for the visited array and queue
 */
public class RouteGraph {

    /**
     * Adjacency List: maps each stop ID to a list of its neighboring stop IDs.
     * Example: {1=[2,3], 2=[1,4], ...}
     */
    private Map<Integer, List<Integer>> adjacencyList;

    /** Constructor: initialize an empty graph */
    public RouteGraph() {
        this.adjacencyList = new HashMap<>();
    }

    /**
     * Add a bidirectional edge between two stops.
     * Since buses can travel in both directions, we add both directions.
     *
     * @param fromStopId  Starting stop
     * @param toStopId    Ending stop
     */
    public void addEdge(int fromStopId, int toStopId) {
        // Add fromStop -> toStop
        adjacencyList.computeIfAbsent(fromStopId, k -> new ArrayList<>()).add(toStopId);
        // Add toStop -> fromStop (undirected graph)
        adjacencyList.computeIfAbsent(toStopId, k -> new ArrayList<>()).add(fromStopId);
    }

    /**
     * BFS (Breadth-First Search) to find the shortest path between two stops.
     *
     * HOW BFS WORKS:
     * 1. Start at the source stop, add it to a Queue.
     * 2. Mark source as visited.
     * 3. While queue is not empty:
     *    a. Dequeue a stop
     *    b. If it's the target -> PATH FOUND! Reconstruct the path.
     *    c. Otherwise, enqueue all unvisited neighbors.
     * 4. If queue empties without finding target -> NO PATH EXISTS.
     *
     * BFS guarantees the SHORTEST PATH (fewest stops) because it explores
     * all stops at distance 1 before distance 2, etc.
     *
     * @param startStopId   Source stop ID
     * @param targetStopId  Destination stop ID
     * @return  List of stop IDs from start to target (inclusive), or empty if no path
     */
    public List<Integer> bfsPath(int startStopId, int targetStopId) {
        // Edge case: already at destination
        if (startStopId == targetStopId) {
            return Collections.singletonList(startStopId);
        }

        // Set to track visited stop IDs (prevents revisiting)
        Set<Integer> visited = new HashSet<>();

        // Queue for BFS traversal (FIFO)
        Queue<Integer> queue = new LinkedList<>();

        // Map to reconstruct path: parent[stopId] = which stop we came from
        Map<Integer, Integer> parent = new HashMap<>();

        // Step 1: Initialize BFS from start
        queue.add(startStopId);
        visited.add(startStopId);
        parent.put(startStopId, -1);  // Start has no parent

        // Step 2: BFS loop
        while (!queue.isEmpty()) {
            // Dequeue the front stop
            int current = queue.poll();

            // Step 3b: Check if we reached the target
            if (current == targetStopId) {
                // Reconstruct path by tracing back through parent map
                return reconstructPath(parent, startStopId, targetStopId);
            }

            // Step 3c: Enqueue all unvisited neighbors
            List<Integer> neighbors = adjacencyList.getOrDefault(current, Collections.emptyList());
            for (int neighbor : neighbors) {
                if (!visited.contains(neighbor)) {
                    visited.add(neighbor);         // Mark as visited
                    parent.put(neighbor, current); // Remember how we got here
                    queue.add(neighbor);           // Add to queue for exploration
                }
            }
        }

        // No path found
        return Collections.emptyList();
    }

    /**
     * Reconstruct the path from start to target using the parent map.
     * Traces backwards from target to start, then reverses.
     */
    private List<Integer> reconstructPath(Map<Integer, Integer> parent, int start, int target) {
        List<Integer> path = new ArrayList<>();
        int current = target;
        // Walk back from target to start using parent pointers
        while (current != -1) {
            path.add(current);
            current = parent.get(current);
        }
        // Reverse to get start -> target order
        Collections.reverse(path);
        return path;
    }

    /**
     * Find all stops reachable within N hops from a given stop.
     * Uses BFS but limits depth to 'hops'.
     * Used by AlternativeRouteServlet to find nearby stops.
     *
     * @param stopId  Starting stop
     * @param hops    Maximum number of connections to traverse
     * @return        Set of reachable stop IDs (excluding the start stop)
     */
    public List<Integer> findNearbyStops(int stopId, int hops) {
        List<Integer> nearby = new ArrayList<>();
        Set<Integer> visited = new HashSet<>();

        // Queue stores [stopId, currentDepth]
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{stopId, 0});
        visited.add(stopId);

        while (!queue.isEmpty()) {
            int[] current = queue.poll();
            int currentStop  = current[0];
            int currentDepth = current[1];

            // Add to result (except the starting stop itself)
            if (currentDepth > 0) {
                nearby.add(currentStop);
            }

            // Only go deeper if within hop limit
            if (currentDepth < hops) {
                List<Integer> neighbors = adjacencyList.getOrDefault(currentStop, Collections.emptyList());
                for (int neighbor : neighbors) {
                    if (!visited.contains(neighbor)) {
                        visited.add(neighbor);
                        queue.add(new int[]{neighbor, currentDepth + 1});
                    }
                }
            }
        }
        return nearby;
    }

    /**
     * Build the route graph from database data.
     * For each route, loads its stops in order and creates edges between
     * consecutive stops (stop1-stop2, stop2-stop3, etc.).
     *
     * @param routes  List of all routes from RouteDAO
     * @param dao     RouteDAO instance to fetch stops for each route
     */
    public void buildFromRoutes(List<Route> routes, RouteDAO dao) {
        for (Route route : routes) {
            // Get ordered list of stops for this route
            List<Stop> stops = dao.getStopsForRoute(route.getRouteId());

            // Connect consecutive stops with edges
            // Route: A -> B -> C -> D
            // Edges: A-B, B-C, C-D
            for (int i = 0; i < stops.size() - 1; i++) {
                int fromId = stops.get(i).getStopId();
                int toId   = stops.get(i + 1).getStopId();
                addEdge(fromId, toId);
            }
        }
    }

    /** Check if graph contains a specific stop */
    public boolean containsStop(int stopId) {
        return adjacencyList.containsKey(stopId);
    }

    /** Get number of stops (vertices) in graph */
    public int getStopCount() {
        return adjacencyList.size();
    }
}
