package com.smartcampus.servlet;

import com.smartcampus.util.SessionUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ENGINE: Web Technologies
 * DSAOverviewServlet: Displays DSA & Algorithm reference page for academic review.
 * URL: /dsa-overview
 */
@WebServlet("/dsa-overview")
public class DSAOverviewServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!SessionUtil.isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        req.getRequestDispatcher("/admin/dsa-overview.jsp").forward(req, resp);
    }
}
