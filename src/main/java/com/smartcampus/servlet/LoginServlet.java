package com.smartcampus.servlet;

import com.smartcampus.dao.UserDAO;
import com.smartcampus.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ENGINE: Web Technologies & Networks
 * LoginServlet handles user authentication.
 * URL: /login
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    /** Show the login page */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // If user is already logged in, redirect to dashboard
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("userId") != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    /** Process login form submission */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // Validate inputs are not empty
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            req.setAttribute("error", "Username and password are required.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        // Authenticate against database (password is hashed in SQL)
        UserDAO userDAO = new UserDAO();
        User user = userDAO.authenticate(username.trim(), password);

        if (user != null) {
            // Authentication successful - create session
            HttpSession session = req.getSession(true);
            session.setAttribute("userId",   user.getUserId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role",     user.getRole());
            session.setAttribute("fullName", user.getFullName());
            session.setMaxInactiveInterval(30 * 60);  // 30 minutes

            // Redirect based on role
            String role = user.getRole();
            switch (role) {
                case "STUDENT":
                    resp.sendRedirect(req.getContextPath() + "/dashboard");
                    break;
                case "ADMIN":
                case "COORDINATOR":
                    resp.sendRedirect(req.getContextPath() + "/dashboard");
                    break;
                case "DRIVER":
                    resp.sendRedirect(req.getContextPath() + "/driver/gps-sender.jsp");
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/dashboard");
            }
        } else {
            // Authentication failed - show error
            req.setAttribute("error", "Invalid username or password. Please try again.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }
}
