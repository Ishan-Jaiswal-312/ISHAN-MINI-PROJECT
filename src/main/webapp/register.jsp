<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Student Account | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        body {
            background-color: var(--bg-page);
            display: flex;
            flex-direction: column;
            min-height: 100vh;
        }
        .register-container {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2.5rem 1rem;
        }
        .register-card {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius-lg);
            padding: 2.5rem;
            max-width: 520px;
            width: 100%;
            box-shadow: var(--shadow-md);
        }
        .register-header {
            text-align: center;
            margin-bottom: 2rem;
        }
        .register-title {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-blue);
            margin-bottom: 0.5rem;
        }
        .register-subtitle {
            font-size: 0.9rem;
            color: var(--text-secondary);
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
            <a href="<%= request.getContextPath() %>/login" class="nav-link">Sign In</a>
        </div>
    </header>

    <div class="register-container">
        <div class="register-card">
            <div class="register-header">
                <h1 class="register-title">Create Student Account</h1>
                <p class="register-subtitle">Register with your university details to access event transit & bus search</p>
            </div>

            <% if (error != null && !error.isEmpty()) { %>
                <div class="alert alert-error">
                    <span>⚠️</span>
                    <div><%= error %></div>
                </div>
            <% } %>

            <% if (success != null && !success.isEmpty()) { %>
                <div class="alert alert-success">
                    <span>✅</span>
                    <div><%= success %> <a href="<%= request.getContextPath() %>/login" style="font-weight:700; color:var(--primary-blue); text-decoration:underline;">Click here to Sign In</a></div>
                </div>
            <% } %>

            <form action="<%= request.getContextPath() %>/register" method="post" id="registerForm">
                <input type="hidden" name="role" value="STUDENT">

                <div class="form-group">
                    <label class="form-label" for="fullName">Full Name</label>
                    <input type="text" id="fullName" name="fullName" class="form-control" placeholder="e.g. Rahul Sharma" required>
                </div>

                <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                    <div class="form-group">
                        <label class="form-label" for="srn">University SRN</label>
                        <input type="text" id="srn" name="srn" class="form-control" placeholder="e.g. 01FE22BCS001" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="username">Username</label>
                        <input type="text" id="username" name="username" class="form-control" placeholder="Choose a username" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label" for="email">College Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="name@kletech.ac.in" required>
                </div>

                <div class="grid grid-2" style="gap: 1rem; margin-bottom: 0;">
                    <div class="form-group">
                        <label class="form-label" for="password">Password</label>
                        <input type="password" id="password" name="password" class="form-control" placeholder="At least 6 characters" minlength="6" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="confirmPassword">Confirm Password</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" placeholder="Re-type password" required>
                    </div>
                </div>

                <div style="margin-top: 1.5rem;">
                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 0.75rem; font-size: 1rem;">
                        Register Account
                    </button>
                </div>

                <div style="text-align: center; margin-top: 1.5rem; font-size: 0.9rem; color: var(--text-secondary);">
                    Already have an account? <a href="<%= request.getContextPath() %>/login" style="color: var(--primary-blue); font-weight: 600; text-decoration: none;">Sign In here</a>
                </div>
            </form>
        </div>
    </div>

    <footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 1.25rem; text-align: center; color: var(--text-muted); font-size: 0.8rem;">
        KLE Technological University &bull; Smart Campus Event Transportation System
    </footer>

    <script>
        document.getElementById('registerForm').addEventListener('submit', function(e) {
            var p1 = document.getElementById('password').value;
            var p2 = document.getElementById('confirmPassword').value;
            if (p1 !== p2) {
                e.preventDefault();
                alert('Passwords do not match. Please verify your passwords.');
            }
        });
    </script>
</body>
</html>
