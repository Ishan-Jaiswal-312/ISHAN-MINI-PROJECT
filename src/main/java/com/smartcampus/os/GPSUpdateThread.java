package com.smartcampus.os;

import com.smartcampus.dao.GPSLocationDAO;
import com.smartcampus.model.GPSLocation;

import java.util.concurrent.LinkedBlockingQueue;

/**
 * ENGINE: Operating Systems
 *
 * GPSUpdateThread - Background thread that processes GPS location updates.
 *
 * OS CONCEPTS DEMONSTRATED:
 * 1. THREADS: This class extends Thread - a separate thread of execution
 * 2. BLOCKING QUEUE: LinkedBlockingQueue acts like the OS's message queue
 *    - Producer: GPSServlet calls submitUpdate() to enqueue a location
 *    - Consumer: This thread dequeues and writes to database
 * 3. MUTEX/LOCK: The GPSLocationDAO uses synchronized methods, ensuring
 *    only one thread writes GPS data at a time (mutual exclusion)
 * 4. SINGLETON PATTERN: Only one background GPS thread runs in the JVM
 *    (similar to how an OS has one GPS driver process)
 *
 * FLOW:
 *   Driver Browser -> GPSServlet -> submitUpdate(loc) -> [QUEUE] -> Thread -> DB
 */
public class GPSUpdateThread extends Thread {

    // OS Engine: This is the inter-process communication channel (message queue)
    // LinkedBlockingQueue is thread-safe: put() and take() are atomic operations
    private static final LinkedBlockingQueue<GPSLocation> updateQueue =
            new LinkedBlockingQueue<>(100);  // Max 100 pending updates

    /** DAO for writing GPS data to the database */
    private final GPSLocationDAO gpsLocationDAO = new GPSLocationDAO();

    /** Singleton instance - only one GPS thread runs at a time */
    private static GPSUpdateThread instance = null;

    /** Flag to stop the thread gracefully */
    private volatile boolean running = true;

    /** Private constructor - use getInstance() */
    private GPSUpdateThread() {
        // OS Concept: Set as daemon thread so JVM can exit cleanly
        setDaemon(true);
        setName("GPS-Update-Thread");
    }

    /**
     * Get the singleton instance. Creates and starts the thread if not running.
     * OS Concept: Similar to getting a reference to an OS process.
     */
    public static synchronized GPSUpdateThread getInstance() {
        if (instance == null || !instance.isAlive()) {
            instance = new GPSUpdateThread();
            instance.start();
            System.out.println("[OS Engine] GPS-Update-Thread started.");
        }
        return instance;
    }

    /**
     * Submit a GPS location update to the queue (non-blocking).
     * The servlet calls this method; actual DB write happens in background.
     * OS Concept: This is like a system call - puts data into kernel buffer.
     *
     * @param loc  The GPS location to persist
     */
    public static void submitUpdate(GPSLocation loc) {
        // Ensure thread is running
        getInstance();
        // offer() is non-blocking: returns false if queue is full (instead of blocking)
        boolean added = updateQueue.offer(loc);
        if (!added) {
            System.err.println("[OS Engine] GPS update queue full! Location dropped for bus: " + loc.getBusId());
        }
    }

    /**
     * The thread's main execution loop.
     * OS Concept: This is the thread's 'process body' - runs until interrupted.
     *
     * Continuously:
     * 1. Takes a GPS location from the queue (blocks if empty - efficient!)
     * 2. Writes it to the database with synchronization
     * 3. Repeats
     */
    @Override
    public void run() {
        // OS Engine: This thread simulates the OS managing concurrent GPS processes
        System.out.println("[OS Engine] GPS-Update-Thread running. Waiting for location data...");

        while (running) {
            try {
                // BLOCKING WAIT: Thread sleeps here until a location arrives
                // OS Concept: Thread is in WAITING state, not consuming CPU
                GPSLocation loc = updateQueue.take();  // Blocks until item available

                // OS Concept: synchronized block = Mutex Lock
                // Only this thread writes GPS data at a time
                synchronized (GPSUpdateThread.class) {
                    gpsLocationDAO.upsertLocation(loc);
                    System.out.println("[OS Engine] GPS updated for Bus ID: " + loc.getBusId()
                        + " -> " + loc.getLatitude() + ", " + loc.getLongitude());
                }

            } catch (InterruptedException e) {
                // Thread interrupted - time to stop
                Thread.currentThread().interrupt();
                System.out.println("[OS Engine] GPS-Update-Thread interrupted. Stopping.");
                break;
            } catch (Exception e) {
                System.err.println("[OS Engine] GPS update failed: " + e.getMessage());
            }
        }
        System.out.println("[OS Engine] GPS-Update-Thread terminated.");
    }

    /** Gracefully stop the thread */
    public void stopThread() {
        running = false;
        this.interrupt();
    }
}
