package com.smartcampus.os;

import com.smartcampus.dao.NotificationDAO;
import com.smartcampus.model.Notification;

import java.util.concurrent.LinkedBlockingQueue;

/**
 * ENGINE: Operating Systems
 *
 * NotificationThread - Background thread that dispatches notifications.
 *
 * OS CONCEPTS DEMONSTRATED:
 * 1. THREAD: Runs as a separate background process
 * 2. PRODUCER-CONSUMER PATTERN:
 *    - Producer: CancellationServlet calls queueNotification() to add to queue
 *    - Consumer: This thread reads from queue and saves to DB
 * 3. BLOCKING QUEUE: Thread-safe communication between servlet and background thread
 * 4. DAEMON THREAD: Doesn't block JVM shutdown
 *
 * WHY A SEPARATE THREAD?
 * Saving notifications can be slow (DB write). By offloading to a background
 * thread, the servlet response returns immediately to the user, and the
 * notification is saved asynchronously. This is like an OS deferring
 * non-critical I/O to a background process.
 */
public class NotificationThread extends Thread {

    // OS Engine: Thread-safe notification queue (Producer-Consumer)
    private static final LinkedBlockingQueue<Notification> notificationQueue =
            new LinkedBlockingQueue<>(200);

    /** DAO for persisting notifications to MySQL */
    private final NotificationDAO notificationDAO = new NotificationDAO();

    /** Singleton instance */
    private static NotificationThread instance = null;

    /** Control flag for graceful shutdown */
    private volatile boolean running = true;

    private NotificationThread() {
        // OS Engine: This thread runs as a background process, simulating OS process management
        setDaemon(true);
        setName("Notification-Thread");
    }

    /**
     * Get or create the singleton NotificationThread.
     */
    public static synchronized NotificationThread getInstance() {
        if (instance == null || !instance.isAlive()) {
            instance = new NotificationThread();
            instance.start();
            System.out.println("[OS Engine] Notification-Thread started.");
        }
        return instance;
    }

    /**
     * Add a notification to the queue (called by servlets).
     * Non-blocking: if queue is full, notification is dropped with a warning.
     * OS Concept: Like calling write() to a pipe - fire and forget.
     *
     * @param notification  The notification to dispatch
     */
    public static void queueNotification(Notification notification) {
        getInstance();  // Ensure thread is running
        boolean added = notificationQueue.offer(notification);
        if (!added) {
            System.err.println("[OS Engine] Notification queue full! Dropped: " + notification.getTitle());
        }
    }

    /**
     * Thread execution: continuously drains the notification queue.
     * OS Concept: This is the thread function - the code that runs in the new thread.
     */
    @Override
    public void run() {
        System.out.println("[OS Engine] Notification-Thread running. Waiting for notifications...");

        while (running) {
            try {
                // BLOCKING WAIT: Thread is in WAITING state until notification arrives
                // This is efficient - no CPU spinning (busy-wait)
                Notification notification = notificationQueue.take();

                // Save the notification to database
                boolean saved = notificationDAO.createNotification(notification);
                if (saved) {
                    System.out.println("[OS Engine] Notification saved: " + notification.getTitle());
                } else {
                    System.err.println("[OS Engine] Failed to save notification: " + notification.getTitle());
                }

            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                System.out.println("[OS Engine] Notification-Thread interrupted. Stopping.");
                break;
            } catch (Exception e) {
                System.err.println("[OS Engine] Notification dispatch error: " + e.getMessage());
            }
        }
        System.out.println("[OS Engine] Notification-Thread terminated.");
    }

    /** Gracefully stop this thread */
    public void stopThread() {
        running = false;
        this.interrupt();
    }
}
