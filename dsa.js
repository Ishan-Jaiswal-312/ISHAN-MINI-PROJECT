// dsa.js - Data Structures & Algorithms Engine for Smart Campus Transport

/**
 * ALGORITHM 1: Interval Scheduling Conflict Detection
 * Normalizes 12h/24h time strings to minutes from midnight and checks interval overlap.
 */
class ScheduleConflictDetector {
    static parseToMinutes(timeStr) {
        if (!timeStr) return 0;
        timeStr = timeStr.trim();
        const upper = timeStr.toUpperCase();
        const isPM = upper.includes('PM');
        const isAM = upper.includes('AM');
        const cleaned = timeStr.replace(/(AM|PM)/gi, '').trim();
        const parts = cleaned.split(':');
        let hours = parseInt(parts[0], 10) || 0;
        let mins = parts.length > 1 ? parseInt(parts[1], 10) || 0 : 0;

        if (isPM && hours < 12) hours += 12;
        if (isAM && hours === 12) hours = 0;
        return hours * 60 + mins;
    }

    static hasConflict(start1, end1, start2, end2) {
        const s1 = this.parseToMinutes(start1);
        let e1 = this.parseToMinutes(end1);
        const s2 = this.parseToMinutes(start2);
        let e2 = this.parseToMinutes(end2);

        if (s1 === s2) return true; // Exact departure collision
        if (e1 <= s1) e1 = s1 + 60;  // Default 1 hour duration if not provided
        if (e2 <= s2) e2 = s2 + 60;

        // Interval overlap condition: max(s1, s2) < min(e1, e2)
        return Math.max(s1, s2) < Math.min(e1, e2);
    }

    static isValidInterval(startStr, endStr) {
        const s = this.parseToMinutes(startStr);
        const e = this.parseToMinutes(endStr);
        return s < e;
    }

    static async busHasConflict(pool, busId, proposedDate, proposedStart, proposedEnd, excludeScheduleId = null) {
        let sql = `SELECT * FROM schedules WHERE bus_id = ? AND schedule_date = ? AND status != 'CANCELLED'`;
        const params = [busId, proposedDate];
        if (excludeScheduleId) {
            sql += ` AND schedule_id != ?`;
            params.push(excludeScheduleId);
        }
        const [existing] = await pool.query(sql, params);
        for (const sched of existing) {
            if (this.hasConflict(proposedStart, proposedEnd, sched.departure_time, sched.arrival_time)) {
                return true;
            }
        }
        return false;
    }
}

/**
 * ALGORITHM 2: Route Graph & Breadth-First Search (BFS)
 * Models stops as vertices and route segments as edges to recommend alternative nearby routes.
 */
class RouteGraph {
    constructor() {
        this.adjacencyList = new Map(); // Map<stopId, Set<stopId>>
    }

    addEdge(stopA, stopB) {
        if (!this.adjacencyList.has(stopA)) this.adjacencyList.set(stopA, new Set());
        if (!this.adjacencyList.has(stopB)) this.adjacencyList.set(stopB, new Set());
        this.adjacencyList.get(stopA).add(stopB);
        this.adjacencyList.get(stopB).add(stopA);
    }

    async buildFromDB(pool) {
        this.adjacencyList.clear();
        const [routes] = await pool.query('SELECT route_id FROM routes');
        for (const r of routes) {
            const [stops] = await pool.query(
                `SELECT stop_id FROM route_stops WHERE route_id = ? ORDER BY stop_order ASC`,
                [r.route_id]
            );
            for (let i = 0; i < stops.length - 1; i++) {
                this.addEdge(stops[i].stop_id, stops[i + 1].stop_id);
            }
        }
    }

    findNearbyStops(startStopId, maxHops = 2) {
        startStopId = parseInt(startStopId, 10);
        const result = [];
        const visited = new Set([startStopId]);
        const queue = [[startStopId, 0]]; // [stopId, hopCount]

        while (queue.length > 0) {
            const [currentStop, hop] = queue.shift();
            if (hop > 0) result.push(currentStop);
            if (hop >= maxHops) continue;

            const neighbors = this.adjacencyList.get(currentStop) || new Set();
            for (const neighbor of neighbors) {
                if (!visited.has(neighbor)) {
                    visited.add(neighbor);
                    queue.push([neighbor, hop + 1]);
                }
            }
        }
        return result;
    }

    /**
     * Shortest hop-by-hop stop path via BFS
     */
    findShortestPath(startStopId, targetStopId) {
        startStopId = parseInt(startStopId, 10);
        targetStopId = parseInt(targetStopId, 10);
        if (isNaN(startStopId) || isNaN(targetStopId)) return [];
        if (startStopId === targetStopId) return [startStopId];

        const visited = new Set([startStopId]);
        const parent = new Map();
        const queue = [startStopId];

        while (queue.length > 0) {
            const curr = queue.shift();
            const neighbors = this.adjacencyList.get(curr) || new Set();
            for (const neighbor of neighbors) {
                if (!visited.has(neighbor)) {
                    visited.add(neighbor);
                    parent.set(neighbor, curr);
                    if (neighbor === targetStopId) {
                        const path = [targetStopId];
                        let node = targetStopId;
                        while (parent.has(node)) {
                            node = parent.get(node);
                            path.unshift(node);
                        }
                        return path;
                    }
                    queue.push(neighbor);
                }
            }
        }
        return [];
    }

    /**
     * Great-circle Haversine distance in kilometers
     */
    static haversineKm(lat1, lon1, lat2, lon2) {
        const R = 6371;
        const toRad = (deg) => (deg * Math.PI) / 180;
        const dLat = toRad(lat2 - lat1);
        const dLon = toRad(lon2 - lon1);
        const a =
            Math.sin(dLat / 2) * Math.sin(dLat / 2) +
            Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }

    /**
     * Find nearby stops within maxKm using Haversine formula, sorted closest first
     */
    static findNearestStops(lat, lng, stops, maxKm = 2.0) {
        const pLat = parseFloat(lat);
        const pLng = parseFloat(lng);
        if (isNaN(pLat) || isNaN(pLng) || !Array.isArray(stops)) return [];

        return stops
            .map((s) => {
                const sLat = parseFloat(s.latitude);
                const sLng = parseFloat(s.longitude);
                if (isNaN(sLat) || isNaN(sLng)) return null;
                const distKm = this.haversineKm(pLat, pLng, sLat, sLng);
                return { ...s, distanceKm: Number(distKm.toFixed(3)) };
            })
            .filter((s) => s !== null && s.distanceKm <= maxKm)
            .sort((a, b) => a.distanceKm - b.distanceKm);
    }
}

/**
 * ALGORITHM 3: Greedy Linear Search with Conflict Filtering
 * Iterates through available fleet vehicles and assigns the first conflict-free candidate.
 */
class ReplacementBusFinder {
    static async findReplacement(pool, cancelledBusId, scheduleDate, departureTime, arrivalTime) {
        const [availableBuses] = await pool.query(
            `SELECT * FROM buses WHERE status = 'AVAILABLE' AND bus_id != ? ORDER BY bus_id ASC`,
            [cancelledBusId]
        );

        for (const candidate of availableBuses) {
            const busy = await ScheduleConflictDetector.busHasConflict(
                pool,
                candidate.bus_id,
                scheduleDate,
                departureTime,
                arrivalTime
            );
            if (!busy) {
                return candidate; // First conflict-free vehicle
            }
        }
        return null;
    }
}

module.exports = {
    ScheduleConflictDetector,
    RouteGraph,
    ReplacementBusFinder
};
