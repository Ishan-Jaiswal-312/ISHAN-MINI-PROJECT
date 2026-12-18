package com.smartcampus.util;

import com.smartcampus.model.User;
import java.io.IOException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * ============================================================================
 * ENGINE: Web Tech Engine / Utility Layer
 * ============================================================================
 * Class: SessionUtil
 * Description: Utility class for HTTP Session management and role-based access
 *              control. Provides helper methods to verify authentication state,
 *              retrieve active user credentials/roles from the session, and
 *              enforce authorization checks across protected servlets.
 *
 * Project: Smart Campus Event Transportation and Dynamic Route Recommendation System
 * Institution: KLE Technological University
 * ============================================================================
 */
public class SessionUtil {

    // Private constructor to prevent instantiation
    private SessionUtil() {
    }

    /**
     * Checks if a user is currently authenticated in the current HTTP session.
     * Looks for either a 'user' object or a 'userId' attribute in the session.
     *
     * @param request the HttpServletRequest object
     * @return true if an active user session exists, false otherwise
     */
    public static boolean isLoggedIn(HttpServletRequest request) {
        if (request == null) {
            return false;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return false;
        }

        // Check if user object or userId exists in session
        Object userObj = session.getAttribute("user");
        Object userIdObj = session.getAttribute("userId");
        return userObj != null || userIdObj != null;
    }

    /**
     * Retrieves the role of the currently logged-in user from the session.
     * Roles can be STUDENT, ADMIN, COORDINATOR, or DRIVER.
     *
     * @param request the HttpServletRequest object
     * @return String representing the user's role, or null if not logged in
     */
    public static String getRole(HttpServletRequest request) {
        if (!isLoggedIn(request)) {
            return null;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }

        // First attempt to get the role string directly
        Object roleAttr = session.getAttribute("role");
        if (roleAttr instanceof String) {
            return (String) roleAttr;
        }

        // Fallback: extract role from the User model object stored in session
        Object userObj = session.getAttribute("user");
        if (userObj instanceof User) {
            return ((User) userObj).getRole();
        }

        return null;
    }

    /**
     * Retrieves the unique user ID of the currently logged-in user.
     *
     * @param request the HttpServletRequest object
     * @return int userId if found, or -1 if user is not logged in
     */
    public static int getUserId(HttpServletRequest request) {
        if (!isLoggedIn(request)) {
            return -1;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return -1;
        }

        // Check userId attribute
        Object userIdAttr = session.getAttribute("userId");
        if (userIdAttr instanceof Integer) {
            return (Integer) userIdAttr;
        }

        // Check User model in session
        Object userObj = session.getAttribute("user");
        if (userObj instanceof User) {
            return ((User) userObj).getUserId();
        }

        return -1;
    }

    /**
     * Enforces authentication and optional role-based authorization.
     * If the user is not logged in or lacks the specified role, this method
     * redirects them to the login page.
     *
     * @param request      the HttpServletRequest object
     * @param response     the HttpServletResponse object
     * @param requiredRole the required role name (e.g. "ADMIN", "STUDENT"),
     *                     or null/empty if any authenticated user is permitted
     * @return true if redirection was performed (unauthorized), false if authorized to proceed
     * @throws IOException if a redirection I/O error occurs
     */
    public static boolean redirectIfNotLoggedIn(HttpServletRequest request, HttpServletResponse response, String requiredRole)
            throws IOException {
        String contextPath = request.getContextPath();

        // 1. Check if user is logged in
        if (!isLoggedIn(request)) {
            response.sendRedirect(contextPath + "/login");
            return true;
        }

        // 2. Check role authorization if a specific role is required
        if (requiredRole != null && !requiredRole.trim().isEmpty()) {
            String currentRole = getRole(request);
            if (currentRole == null || !currentRole.equalsIgnoreCase(requiredRole.trim())) {
                // Not authorized for this role, redirect to login with error parameter
                response.sendRedirect(contextPath + "/login?error=unauthorized");
                return true;
            }
        }

        // User is authenticated and authorized
        return false;
    }
}
