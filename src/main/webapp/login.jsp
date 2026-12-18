<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String msg   = request.getParameter("msg");
    String selectedRole = request.getParameter("role");
    if (selectedRole == null || selectedRole.isEmpty()) {
        selectedRole = "student";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In | Smart Campus Event Transportation</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        body {
            background-color: var(--bg-page);
            display: flex;
            flex-direction: column;
            min-height: 100vh;
        }
        .login-container {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2.5rem 1rem;
        }
        .login-card {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius-lg);
            padding: 2.5rem;
            max-width: 450px;
            width: 100%;
            box-shadow: var(--shadow-md);
        }
        .login-header {
            text-align: center;
            margin-bottom: 1.75rem;
        }
        .login-title {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-blue);
            margin-bottom: 0.35rem;
        }
        .login-subtitle {
            font-size: 0.9rem;
            color: var(--text-secondary);
        }
        .role-tabs {
            display: flex;
            background: #f1f5f9;
            padding: 0.25rem;
            border-radius: var(--border-radius);
            margin-bottom: 1.5rem;
            border: 1px solid var(--border-color);
        }
        .role-tab {
            flex: 1;
            text-align: center;
            padding: 0.5rem 0.25rem;
            font-size: 0.85rem;
            font-weight: 600;
            color: var(--text-secondary);
            border-radius: var(--border-radius-sm);
            cursor: pointer;
            text-decoration: none;
            transition: all 0.2s ease;
        }
        .role-tab.active {
            background: #ffffff;
            color: var(--primary-blue);
            box-shadow: var(--shadow-sm);
        }
    </style>
</head>
<body>

    <!-- Header Navigation -->
    <header class="navbar">
        <a href="<%= request.getContextPath() %>/" class="nav-brand">
            <span class="logo-icon">🏛️</span>
            <div>
                <span>Smart Campus Event Transportation</span>
                <span class="college-sub">KLE Technological University</span>
            </div>
        </a>
        <div class="nav-links">
            <a href="<%= request.getContextPath() %>/" class="nav-link">Home</a>
            <a href="<%= request.getContextPath() %>/register" class="nav-link">Create Account</a>
        </div>
    </header>

    <div class="login-container">
        <div class="login-card">
            <div class="login-header">
                <h1 class="login-title">Sign In</h1>
                <p class="login-subtitle">Access your campus transit and event schedules</p>
            </div>

            <!-- Role Selector Tabs -->
            <div class="role-tabs">
                <a href="<%= request.getContextPath() %>/login?role=student" class="role-tab <%= "student".equalsIgnoreCase(selectedRole) ? "active" : "" %>">Student</a>
                <a href="<%= request.getContextPath() %>/login?role=admin" class="role-tab <%= "admin".equalsIgnoreCase(selectedRole) ? "active" : "" %>">Admin</a>
                <a href="<%= request.getContextPath() %>/login?role=driver" class="role-tab <%= "driver".equalsIgnoreCase(selectedRole) ? "active" : "" %>">Driver</a>
            </div>

            <% if (error != null && !error.isEmpty()) { %>
                <div class="alert alert-error">
                    <span>⚠️</span>
                    <div><%= error %></div>
                </div>
            <% } %>

            <% if ("loggedout".equals(msg)) { %>
                <div class="alert alert-success">
                    <span>✅</span>
                    <div>You have been safely signed out.</div>
                </div>
            <% } %>

            <form action="<%= request.getContextPath() %>/login" method="post" id="loginForm">
                <div class="form-group">
                    <label class="form-label" for="username">Username or SRN</label>
                    <input
                        type="text"
                        id="username"
                        name="username"
                        class="form-control"
                        placeholder="Enter your username or SRN"
                        required
                        autocomplete="username"
                    >
                </div>

                <div class="form-group">
                    <label class="form-label" for="password">Password</label>
                    <input
                        type="password"
                        id="password"
                        name="password"
                        class="form-control"
                        placeholder="Enter your password"
                        required
                        autocomplete="current-password"
                    >
                </div>

                <div style="margin-top: 1.5rem;">
                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 0.75rem; font-size: 1rem;">
                        Sign In
                    </button>
                </div>

                <div style="text-align: center; margin-top: 1.5rem; font-size: 0.9rem; color: var(--text-secondary);">
                    Don't have an account yet? 
                    <a href="<%= request.getContextPath() %>/register" style="color: var(--primary-blue); font-weight: 600; text-decoration: none;">Register as Student</a>
                </div>
            </form>
        </div>
    </div>

    <footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 1.25rem; text-align: center; color: var(--text-muted); font-size: 0.8rem;">
        KLE Technological University &bull; Smart Campus Event Transportation System
    </footer>

</body>
</html>
