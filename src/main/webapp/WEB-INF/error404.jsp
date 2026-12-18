<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 Not Found | Smart Campus Transport</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body style="display:flex; align-items:center; justify-content:center; min-height:100vh;">
    <div style="text-align:center; padding:2rem;">
        <div style="font-size:5rem; margin-bottom:1rem;">🚌</div>
        <h1 style="font-size:4rem; font-weight:900; color:var(--accent-blue); margin:0;">404</h1>
        <h2 style="font-size:1.25rem; font-weight:700; margin:0.5rem 0;">Page Not Found</h2>
        <p style="color:var(--text-secondary); margin-bottom:2rem;">
            The bus route you're looking for doesn't exist.
        </p>
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary">
            🏠 Back to Dashboard
        </a>
    </div>
    <script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
