<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // If user is already logged in, redirect directly to dashboard
    if (session.getAttribute("userId") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Smart Campus Event Transportation System | KLE Technological University</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .hero-section {
            background: linear-gradient(180deg, #ffffff 0%, #f1f5f9 100%);
            border-bottom: 1px solid var(--border-color);
            padding: 4rem 1.5rem 3.5rem;
            text-align: center;
        }
        .hero-title {
            font-size: 2.25rem;
            font-weight: 800;
            color: var(--primary-blue);
            margin-bottom: 0.75rem;
            letter-spacing: -0.02em;
        }
        .hero-subtitle {
            font-size: 1.15rem;
            color: var(--text-secondary);
            max-width: 760px;
            margin: 0 auto 2rem;
            line-height: 1.6;
        }
        .portal-card {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius-lg);
            padding: 2rem;
            text-align: center;
            box-shadow: var(--shadow-sm);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: transform 0.2s ease, box-shadow 0.2s ease, border-color 0.2s ease;
        }
        .portal-card:hover {
            transform: translateY(-4px);
            box-shadow: var(--shadow-lg);
            border-color: var(--primary-blue-light);
        }
        .portal-icon {
            font-size: 2.5rem;
            margin-bottom: 1rem;
            display: inline-block;
        }
        .portal-title {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-blue);
            margin-bottom: 0.5rem;
        }
        .portal-desc {
            font-size: 0.875rem;
            color: var(--text-secondary);
            margin-bottom: 1.5rem;
            line-height: 1.5;
            flex-grow: 1;
        }
        .feature-item {
            display: flex;
            align-items: flex-start;
            gap: 0.75rem;
            margin-bottom: 1rem;
            text-align: left;
        }
        .feature-icon {
            color: var(--primary-blue);
            font-size: 1.25rem;
            line-height: 1;
            flex-shrink: 0;
            margin-top: 0.15rem;
        }
    </style>
</head>
<body>

    <!-- University Header -->
    <header class="navbar">
        <div class="nav-brand">
            <span class="logo-icon">🏛️</span>
            <div>
                <span>Smart Campus Event Transportation</span>
                <span class="college-sub">KLE Technological University, Hubballi</span>
            </div>
        </div>
        <div class="nav-links">
            <a href="<%= request.getContextPath() %>/login?role=student" class="nav-link">Student Login</a>
            <a href="<%= request.getContextPath() %>/login?role=admin" class="nav-link">Admin Portal</a>
            <a href="<%= request.getContextPath() %>/login?role=driver" class="nav-link">Driver Portal</a>
            <a href="<%= request.getContextPath() %>/register" class="btn btn-primary btn-sm" style="color:#ffffff; margin-left:0.5rem;">Create Account</a>
        </div>
    </header>

    <!-- Hero Overview -->
    <section class="hero-section">
        <div style="display:inline-block; background-color: var(--accent-blue-subtle); color: var(--primary-blue); border: 1px solid var(--info-border); padding: 0.35rem 1rem; border-radius: 9999px; font-size: 0.85rem; font-weight: 600; margin-bottom: 1rem;">
            Official Campus Transportation Portal
        </div>
        <h1 class="hero-title">Smart Campus Event Transportation & Route Recommendation</h1>
        <p class="hero-subtitle">
            Reliable event transit schedules, stop-wise arrival timings, live bus location updates, and unified smart route tracking for students and faculty.
        </p>
        <div style="display: flex; gap: 1rem; justify-content: center; flex-wrap: wrap;">
            <a href="<%= request.getContextPath() %>/login?role=student" class="btn btn-primary btn-lg">
                🔍 Student Smart Search & Login
            </a>
            <a href="<%= request.getContextPath() %>/register" class="btn btn-secondary btn-lg">
                📝 Register Student Account
            </a>
        </div>
    </section>

    <!-- Main Portals Grid -->
    <main class="container" style="padding-top: 3rem; padding-bottom: 3rem;">
        <div style="text-align: center; margin-bottom: 2.5rem;">
            <h2 style="font-size: 1.5rem; font-weight: 700; color: var(--text-primary); margin-bottom: 0.5rem;">Select Your Portal to Sign In</h2>
            <p style="color: var(--text-secondary); font-size: 0.95rem;">Secure role-based access for students, administrators, and transit drivers.</p>
        </div>

        <div class="grid grid-3">
            <!-- Student Portal -->
            <div class="portal-card">
                <div>
                    <div class="portal-icon">🎓</div>
                    <h3 class="portal-title">Student Portal</h3>
                    <p class="portal-desc">
                        Search buses (Bus 1, Bus 2, etc.), view arrival timings at every stop (Mahantesh Nagar, Kanabargi, CBT, College), check event schedules, and view live GPS tracking.
                    </p>
                </div>
                <div style="display: flex; flex-direction: column; gap: 0.5rem;">
                    <a href="<%= request.getContextPath() %>/login?role=student" class="btn btn-primary" style="width: 100%;">
                        Student Login
                    </a>
                    <a href="<%= request.getContextPath() %>/register" class="btn btn-outline" style="width: 100%;">
                        Create Student Account
                    </a>
                </div>
            </div>

            <!-- Admin Portal -->
            <div class="portal-card">
                <div>
                    <div class="portal-icon">🛡️</div>
                    <h3 class="portal-title">Admin Portal</h3>
                    <p class="portal-desc">
                        Full administrative governance over fleet buses, campus events, schedules, route stops, replacement bus dispatching, and system monitoring.
                    </p>
                </div>
                <div>
                    <a href="<%= request.getContextPath() %>/login?role=admin" class="btn btn-primary" style="width: 100%;">
                        Administrator Login
                    </a>
                </div>
            </div>

            <!-- Driver Portal -->
            <div class="portal-card">
                <div>
                    <div class="portal-icon">🚌</div>
                    <h3 class="portal-title">Driver Portal</h3>
                    <p class="portal-desc">
                        Driver console for active bus fleet. Broadcast real-time GPS coordinates directly via device geolocation to student transit tracking maps.
                    </p>
                </div>
                <div>
                    <a href="<%= request.getContextPath() %>/login?role=driver" class="btn btn-primary" style="width: 100%;">
                        Driver Login
                    </a>
                </div>
            </div>
        </div>

        <!-- System Capabilities Info Card -->
        <div class="card" style="margin-top: 3rem; padding: 2rem;">
            <div class="card-header" style="border-bottom: none; padding-bottom: 0;">
                <h3 class="card-title" style="font-size: 1.25rem;">Key System Features</h3>
            </div>
            <div class="grid grid-3" style="margin-top: 1.5rem;">
                <div class="feature-item">
                    <span class="feature-icon">🔍</span>
                    <div>
                        <strong style="color: var(--primary-blue);">Smart Search</strong>
                        <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.25rem;">
                            Directly find transit details by bus number (Bus 1, Bus 2), route name, stop name, or event venue.
                        </p>
                    </div>
                </div>
                <div class="feature-item">
                    <span class="feature-icon">⏱️</span>
                    <div>
                        <strong style="color: var(--primary-blue);">Stop-Wise Arrival Times</strong>
                        <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.25rem;">
                            Every bus route displays specific arrival timings at each intermediate stop along the journey.
                        </p>
                    </div>
                </div>
                <div class="feature-item">
                    <span class="feature-icon">🗺️</span>
                    <div>
                        <strong style="color: var(--primary-blue);">Interactive Map Tracking</strong>
                        <p style="font-size: 0.85rem; color: var(--text-secondary); margin-top: 0.25rem;">
                            Interactive map view with live driver GPS location sharing without third-party API key restrictions.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- Footer -->
    <footer style="background-color: #ffffff; border-top: 1px solid var(--border-color); padding: 2rem 1rem; text-align: center; color: var(--text-secondary); font-size: 0.875rem;">
        <p style="font-weight: 600; color: var(--primary-blue);">KLE Technological University, Hubballi</p>
        <p style="margin-top: 0.25rem;">Department of Computer Science and Engineering &bull; Campus Event Transportation System</p>
    </footer>

</body>
</html>
