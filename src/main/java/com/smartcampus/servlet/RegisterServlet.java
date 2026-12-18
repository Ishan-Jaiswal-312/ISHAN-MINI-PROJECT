package com.smartcampus.servlet;

import com.smartcampus.dao.UserDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * RegisterServlet: Handles registration for students and coordinator requests.
 * Validates inputs, prevents duplicate SRN/Email/Username, and enforces secure password hashing.
 * URL: /register
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String accountType = req.getParameter("accountType"); // STUDENT or COORDINATOR
        String fullName    = req.getParameter("fullName");
        String username    = req.getParameter("username");
        String email       = req.getParameter("email");
        String srn         = req.getParameter("srn");
        String password    = req.getParameter("password");
        String confirmPwd  = req.getParameter("confirmPassword");

        // Basic validations
        if (fullName == null || fullName.trim().isEmpty() ||
            username == null || username.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            req.setAttribute("error", "All required fields must be filled.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (!password.equals(confirmPwd)) {
            req.setAttribute("error", "Passwords do not match.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 6) {
            req.setAttribute("error", "Password must be at least 6 characters.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        // Duplicate checks
        if (userDAO.isUsernameTaken(username.trim())) {
            req.setAttribute("error", "Username '" + username.trim() + "' is already taken. Please choose another.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (userDAO.isEmailTaken(email.trim())) {
            req.setAttribute("error", "An account with email '" + email.trim() + "' already exists.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        boolean success = false;
        if ("COORDINATOR".equalsIgnoreCase(accountType)) {
            // Coordinator registration (Admin approved)
            success = userDAO.registerCoordinator(username.trim(), password, fullName.trim(), email.trim());
            if (success) {
                req.setAttribute("success", "Coordinator account registered successfully! You can now log in.");
            }
        } else {
            // Student registration with SRN check
            if (srn == null || srn.trim().isEmpty()) {
                req.setAttribute("error", "University SRN / Roll Number is required for students.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            if (userDAO.isSrnTaken(srn.trim())) {
                req.setAttribute("error", "An account with SRN '" + srn.trim() + "' already exists.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            success = userDAO.registerStudent(username.trim(), password, fullName.trim(), email.trim(), srn.trim());
            if (success) {
                req.setAttribute("success", "Student account registered successfully! Please log in.");
            }
        }

        if (success) {
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } else {
            req.setAttribute("error", "Registration failed due to a database error. Please try again.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }
}
