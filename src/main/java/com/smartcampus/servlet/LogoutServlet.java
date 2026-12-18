package com.smartcampus.servlet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ENGINE: Web Technologies & Networks
 * LogoutServlet invalidates the session and redirects to login page.
 * URL: /logout
 */
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Invalidate the current session (clears all session attributes)
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        // Redirect to login page with logout message
        resp.sendRedirect(req.getContextPath() + "/login?msg=loggedout");
    }
}
