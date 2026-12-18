package com.smartcampus.dsa;

import com.smartcampus.dao.ScheduleDAO;
import com.smartcampus.model.Schedule;

import java.util.List;

/**
 * ENGINE: DSA (Data Structures and Algorithms)
 *
 * ScheduleConflictDetector - Detects time interval overlaps for bus scheduling.
 *
 * ALGORITHM: Interval Scheduling / Overlap Detection Algorithm
 *
 * Two time intervals [s1, e1] and [s2, e2] on the same date CONFLICT if:
 * 1. They have the exact same start time (s1 == s2)
 * 2. They overlap: max(s1, s2) < min(e1, e2)
 */
public class ScheduleConflictDetector {

    /**
     * Robust time parser that handles:
     * - "18:00" (24-hour)
     * - "18:00:00" (with seconds)
     * - "07:10 AM", "7:10 AM" (12-hour AM)
     * - "08:00 PM", "8:00 PM" (12-hour PM)
     * Returns total minutes from midnight (0 to 1439), or -1 if invalid.
     */
    public int parseToMinutes(String timeStr) {
        if (timeStr == null || timeStr.trim().isEmpty()) {
            return -1;
        }
        try {
            String clean = timeStr.trim().toUpperCase();
            boolean isPM = clean.contains("PM");
            boolean isAM = clean.contains("AM");
            clean = clean.replace("AM", "").replace("PM", "").trim();

            String[] parts = clean.split(":");
            int hours = Integer.parseInt(parts[0].trim());
            int minutes = parts.length > 1 ? Integer.parseInt(parts[1].trim()) : 0;

            if (isPM && hours < 12) {
                hours += 12;
            } else if (isAM && hours == 12) {
                hours = 0;
            }
            return (hours * 60) + minutes;
        } catch (Exception e) {
            System.err.println("[ConflictDetector] Unable to parse time string '" + timeStr + "': " + e.getMessage());
            return -1;
        }
    }

    /**
     * Check if two time intervals overlap.
     *
     * Algorithm:
     * Two intervals [s1, e1] and [s2, e2] conflict if:
     * - Start times are identical (s1 == s2)
     * - Or max(s1, s2) < min(e1, e2)
     *
     * @param startTime1  Start of interval 1
     * @param endTime1    End of interval 1
     * @param startTime2  Start of interval 2
     * @param endTime2    End of interval 2
     * @return            true if the intervals overlap, false otherwise
     */
    public boolean hasConflict(String startTime1, String endTime1,
                               String startTime2, String endTime2) {
        int s1 = parseToMinutes(startTime1);
        int e1 = parseToMinutes(endTime1);
        int s2 = parseToMinutes(startTime2);
        int e2 = parseToMinutes(endTime2);

        // If times cannot be parsed, check simple string equality
        if (s1 < 0 || s2 < 0) {
            return startTime1 != null && startTime1.equalsIgnoreCase(startTime2);
        }

        // If start time is identical on the same date, that's an automatic conflict
        if (s1 == s2) {
            return true;
        }

        // If end time is missing or <= start time (e.g. inverted/overnight), normalize
        if (e1 <= s1) e1 = (e1 < 0) ? s1 + 60 : e1 + 1440;
        if (e2 <= s2) e2 = (e2 < 0) ? s2 + 60 : e2 + 1440;

        // Interval overlap condition: max(start1, start2) < min(end1, end2)
        return Math.max(s1, s2) < Math.min(e1, e2);
    }

    /**
     * Check if a bus has a scheduling conflict with a proposed time slot.
     *
     * Steps:
     * 1. Fetch all active schedules for this bus from DB
     * 2. For each existing schedule on the same date, check time overlap
     * 3. If any overlap found -> return true (conflict exists)
     *
     * @param busId            The bus to check
     * @param proposedDate     Date of the proposed schedule (yyyy-MM-dd)
     * @param proposedStart    Start time of proposed slot
     * @param proposedEnd      End time of proposed slot
     * @param scheduleDAO      DAO to fetch existing schedules
     * @return                 true if a conflict exists, false if bus is free
     */
    public boolean busHasConflict(int busId, String proposedDate,
                                  String proposedStart, String proposedEnd,
                                  ScheduleDAO scheduleDAO) {

        // Get all non-cancelled schedules for this bus
        List<Schedule> existingSchedules = scheduleDAO.getSchedulesForBus(busId);

        for (Schedule existing : existingSchedules) {
            // Ignore cancelled schedules
            if ("CANCELLED".equalsIgnoreCase(existing.getStatus())) {
                continue;
            }

            // Only check schedules on the same date
            String existingDate = existing.getScheduleDate() != null
                                ? existing.getScheduleDate().toString()
                                : "";

            if (existingDate.equals(proposedDate)) {
                // Check time overlap with this existing schedule
                boolean conflict = hasConflict(
                    proposedStart, proposedEnd,
                    existing.getDepartureTime(), existing.getArrivalTime()
                );
                if (conflict) {
                    System.out.println("[ConflictDetector] CONFLICT FOUND: Bus " + busId
                        + " is already scheduled " + existing.getDepartureTime()
                        + " - " + existing.getArrivalTime() + " on " + existingDate);
                    return true;  // Conflict found - stop checking
                }
            }
        }

        return false;  // No conflicts found - bus is available
    }
}
