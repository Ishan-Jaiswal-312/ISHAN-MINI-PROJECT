<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>500 Server Error | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body style="display:flex; align-items:center; justify-content:center; min-height:100vh;">
    <div style="text-align:center; padding:2rem;">
        <div style="font-size:5rem; margin-bottom:1rem;">⚠️</div>
        <h1 style="font-size:4rem; font-weight:900; color:#ef4444; margin:0;">500</h1>
        <h2 style="font-size:1.25rem; font-weight:700; margin:0.5rem 0;">Internal Server Error</h2>
        <p style="color:var(--text-secondary); margin-bottom:1rem;">
            Something went wrong on the server. Please check the MySQL connection and try again.
        </p>
        <% if (exception != null) { %>
        <div style="background:rgba(239,68,68,0.1); border:1px solid rgba(239,68,68,0.3);
                    padding:1rem; border-radius:8px; font-size:0.8rem; color:#fca5a5;
                    margin-bottom:1.5rem; font-family:monospace; text-align:left; max-width:500px; margin-inline:auto;">
            <%= exception.getMessage() %>
        </div>
        <% } %>
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary">
            🏠 Back to Dashboard
        </a>
    </div>
    <script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
