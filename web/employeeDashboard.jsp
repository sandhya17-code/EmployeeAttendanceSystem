<%--
    Document   : empDashboard
    Created on : Aug 7, 2026, 8:45:39 PM
    Author     : Kanaka Jadhav
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.nimbus.admin.model.Employee" %>

<%
    // Get the logged-in employee from the session
    Employee employee =
        (Employee) session.getAttribute("employee");

    // If there is no employee in the session,
    // send the user back to the login page
    if (employee == null) {
        response.sendRedirect("login.html");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Employee Dashboard</title>

    <style>

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, sans-serif;
            background-color: #f2f4f7;
        }

        /* Top navigation */

        .navbar {
            background-color: #222;
            color: white;

            padding: 18px 30px;

            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .navbar h2 {
            font-size: 22px;
        }

        .logout-button {
            background-color: #e74c3c;
            color: white;

            padding: 9px 16px;

            border: none;
            border-radius: 5px;

            text-decoration: none;
        }

        .logout-button:hover {
            background-color: #c0392b;
        }

        /* Main dashboard */

        .dashboard {
            padding: 30px;
        }

        .welcome {
            margin-bottom: 25px;
        }

        .welcome h1 {
            color: #222;
            margin-bottom: 8px;
        }

        .welcome p {
            color: #666;
        }

        /* Employee information */

        .employee-info {
            background-color: white;

            padding: 25px;

            border-radius: 10px;

            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.1);

            margin-bottom: 25px;
        }

        .employee-info h2 {
            margin-bottom: 20px;
        }

        .info-grid {
            display: grid;

            grid-template-columns: repeat(2, 1fr);

            gap: 15px;
        }

        .info-box {
            padding: 15px;

            background-color: #f7f7f7;

            border-radius: 5px;
        }

        .info-box strong {
            display: block;
            margin-bottom: 5px;
        }

        /* Dashboard cards */

        .cards {
            display: grid;

            grid-template-columns:
                repeat(auto-fit, minmax(200px, 1fr));

            gap: 20px;
        }

        .card {
            background-color: white;

            padding: 25px;

            border-radius: 10px;

            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.1);

            text-decoration: none;

            color: #222;
        }

        .card:hover {
            transform: translateY(-3px);
        }

        .card h3 {
            margin-bottom: 10px;
        }

        .card p {
            color: #666;
            font-size: 14px;
        }

    </style>

</head>


<body>

    <!-- Navigation Bar -->

    <div class="navbar">

        <h2>Employee Attendance System</h2>

        <a href="LogoutServlet" class="logout-button">
            Logout
        </a>

    </div>


    <!-- Dashboard -->

    <div class="dashboard">

        <!-- Welcome message -->

        <div class="welcome">

            <h1>
                Welcome, <%= employee.getFullName() %>!
            </h1>

            <p>
                Employee Dashboard
            </p>

        </div>


        <!-- Employee Information -->

        <div class="employee-info">

            <h2>My Profile</h2>

            <div class="info-grid">

                <div class="info-box">

                    <strong>Employee Code</strong>

                    <%= employee.getEmpCode() %>

                </div>


                <div class="info-box">

                    <strong>Full Name</strong>

                    <%= employee.getFullName() %>

                </div>


                <div class="info-box">

                    <strong>Email</strong>

                    <%= employee.getEmail() %>

                </div>


                <div class="info-box">

                    <strong>Designation</strong>

                    <%= employee.getDesignation() %>

                </div>


                <div class="info-box">

                    <strong>Role</strong>

                    <%= employee.getRole() %>

                </div>


                <div class="info-box">

                    <strong>Employment Status</strong>

                    <%= employee.getEmploymentStatus() %>

                </div>

            </div>

        </div>


        <!-- Dashboard Features -->

        <div class="cards">

            <a href="#" class="card">

                <h3>📅 Attendance</h3>

                <p>
                    Check today's attendance and
                    view your attendance history.
                </p>

            </a>


            <a href="#" class="card">

                <h3>🏖 Leave</h3>

                <p>
                    Apply for leave and view
                    your leave history.
                </p>

            </a>


            <a href="#" class="card">

                <h3>📝 Permission</h3>

                <p>
                    Apply for permission and
                    check permission status.
                </p>

            </a>


            <a href="#" class="card">

                <h3>👤 My Profile</h3>

                <p>
                    View and update your
                    employee profile.
                </p>

            </a>


            <a href="#" class="card">

                <h3>🔑 Change Password</h3>

                <p>
                    Change your account password.
                </p>

            </a>

        </div>

    </div>

</body>

</html>