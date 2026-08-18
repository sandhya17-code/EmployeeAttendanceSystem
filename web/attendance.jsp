<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="com.nimbus.admin.model.Employee" %>
<%@ page import="com.nimbus.admin.model.Attendance" %>

<%
    // Get logged-in employee
    Employee employee =
            (Employee) session.getAttribute("employee");

    if (employee == null) {
        response.sendRedirect("login.html");
        return;
    }

    // Get today's attendance if available
    Attendance todayAttendance =
            (Attendance) request.getAttribute("todayAttendance");

    String message = (String) request.getAttribute("message");
%>


<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Attendance</title>

    <style>

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, sans-serif;
            background-color: #FFFFFF;
            color: white;
            min-height: 100vh;
        }

        /* NAVBAR */

        .navbar {
            height: 80px;
            background-color: #222;
            display: flex;
            align-items: center;
            padding: 0 30px;
        }

        .navbar h2 {
            font-size: 22px;
        }

        .back-button {
            margin-left: auto;
            text-decoration: none;
            color: white;
            background-color: #444;
            padding: 10px 18px;
            border-radius: 6px;
        }

        .back-button:hover {
            background-color: #555;
        }

        /* MAIN */

        .container {
            padding: 35px;
            max-width: 1100px;
            margin: auto;
        }

        .heading {
            margin-bottom: 30px;
            
        }

        .heading h1 {
            font-size: 30px;
            margin-bottom: 8px;
            color: black;
        }

        .heading p {
            color: #aaa;
        }

        /* STATUS CARDS */

        .status-grid {
            display: grid;
            grid-template-columns:
                repeat(2, 1fr);
            gap: 18px;
            margin-bottom: 30px;
        }

        .status-card {
            background-color: #111;
            padding: 22px;
            border-radius: 7px;
            border-left: 4px solid #555;
        }

        .status-card h3 {
            margin-bottom: 8px;
        }

        .status-card p {
            color: #aaa;
            font-size: 14px;
        }

        /* ATTENDANCE PANEL */

        .attendance-panel {
            background-color: #111;
            padding: 30px;
            border-radius: 12px;
            margin-bottom: 25px;
        }

        .attendance-panel h2 {
            margin-bottom: 10px;
        }

        .attendance-panel .date {
            color: #aaa;
            margin-bottom: 25px;
        }

        /* BUTTONS */

        .action-buttons {
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
        }

        .action-button {
            border: none;
            padding: 13px 25px;
            border-radius: 7px;
            color: white;
            font-size: 15px;
            cursor: pointer;
        }

        .present {
            background-color: #28a745;
        }

        .absent {
            background-color: #dc3545;
        }

        .late {
            background-color: #f0ad4e;
        }

        .half-day {
            background-color: #8e44ad;
        }

        .action-button:hover {
            transform: translateY(-2px);
            opacity: 0.9;
        }

        /* TIME INFORMATION */

        .time-grid {
            display: grid;
            grid-template-columns:
                repeat(3, 1fr);
            gap: 20px;
            margin-top: 30px;
        }

        .time-box {
            background-color: #202223;
            padding: 20px;
            border-radius: 8px;
        }

        .time-box h4 {
            color: #aaa;
            margin-bottom: 8px;
        }

        .time-box p {
            font-size: 22px;
            font-weight: bold;
        }

        /* MESSAGE */

        .message {
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
            background-color: #263b2c;
            color: #7ee89a;
        }

        /* HISTORY */

        .history-button {
            display: inline-block;
            margin-top: 20px;
            padding: 12px 20px;
            background-color: #444;
            color: white;
            text-decoration: none;
            border-radius: 7px;
        }

        .history-button:hover {
            background-color: #555;
        }
        
        .checked-in {
            background-color: rgba(40, 167, 69, 0.35);
            color: rgba(255, 255, 255, 0.65);
            cursor: not-allowed;
            opacity: 0.7;
        }

        .checked-in:hover {
            transform: none;
            opacity: 0.7;
        }
        
        .attendance-info {
            margin: 15px 0 20px 0;
}

        .attendance-message {
            background-color: #202223;
            padding: 12px 16px;
            border-radius: 7px;
            margin-bottom: 10px;
            color: #aaa;
            font-size: 15px;
        }

        .attendance-message strong {
            color: white;
        }

        .checkout-message {
            margin-top: 8px;
        }
        
        .action-button:disabled {
            background-color: #555 !important;
            color: #aaa;
            cursor: not-allowed;
            opacity: 0.55;
            transform: none;
        }

        .action-button:disabled:hover {
            opacity: 0.55;
            transform: none;
        }
        
        .upload-section {
            background-color: #202223;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 15px;
        }

        .upload-section label {
            display: block;
            color: #aaa;
            margin-bottom: 10px;
            font-size: 14px;
        }

        .upload-section input[type="file"] {
            color: white;
        }

        @media (max-width: 800px) {

            .status-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .time-grid {
                grid-template-columns: 1fr;
            }
        }

    </style>

</head>

<body>

    <!-- NAVBAR -->

    <div class="navbar">

        <h2>Employee Attendance System</h2>

        <a href="employeeDashboard.jsp"
           class="back-button">
            Dashboard
        </a>

    </div>


    <!-- MAIN CONTENT -->

    <div class="container">

        <div class="heading">

            <h1>Attendance</h1>

            <p>
                Welcome, <%= employee.getFullName() %>
            </p>

        </div>


        <!-- MESSAGE -->

<% if ("checkinSuccess".equals(message)) { %>

    <div class="message">
        You have been successfully checked in at
        <%= todayAttendance.getCheckInTime() %>.
    </div>

<% } else if ("alreadyCheckedIn".equals(message)) { %>

    <div class="message">
        You have already checked in today.
    </div>

<% } else if ("checkinFailed".equals(message)) { %>

    <div class="message">
        Check-in could not be completed. Please try again.
    </div>

<% } else if ("checkoutSuccess".equals(message)) { %>

    <div class="message">
        You have been successfully checked out at
        <%= todayAttendance.getCheckOutTime() %>.
    </div>

<% } else if ("checkoutFailed".equals(message)) { %>

    <div class="message">
        Check-out could not be completed. Please try again.
    </div>

<% } else if ("alreadyCheckedOut".equals(message)) { %>

    <div class="message">
        You have already checked out for today.
    </div>

<% } else if ("notCheckedIn".equals(message)) { %>

    <div class="message">
        You must check in before checking out.
    </div>
<% } else if ("documentRequired".equals(message)) { %>

    <div class="message"
         style="background-color:#4a2727; color:#ff8f8f;">

        Please upload your work document before checking out.
        You cannot check out without uploading the document.

    </div>

<% } else if ("absentSuccess".equals(message)) { %>

    <div class="message">

        You have been marked absent for today.

    </div>

<% }else if ("absentFailed".equals(message)) { %>

    <div class="message"
         style="background-color:#4a2727; color:#ff8f8f;">

        Unable to mark attendance as absent. Please try again.

    </div>
<% } %>
        <!-- ATTENDANCE STATUS -->

<div class="status-grid">

    <!-- PRESENT -->

    <div class="status-card">

        <h3>🟢 Present</h3>

        <button type="button"
                id="presentButton"
                class="action-button present"
                onclick="showWorkMode()">

            Present

        </button>

    </div>


    <!-- ABSENT -->

    <div class="status-card">

        <h3>🔴 Absent</h3>

        <form action="AttendanceServlet" method="post" id="absentForm">

    <input type="hidden"
           name="action"
           value="absent">

    <button type="button"
            id="absentButton"
            class="action-button absent"
            onclick="submitAbsent(this)">

        Absent

    </button>

</form>

    </div>

</div>


<!-- OFFICE / WFH OPTIONS -->

<div id="workMode"
     class="attendance-panel"
     style="display:none;">

    <h2>How are you working today?</h2>

    <p class="date">
        Please select your work mode.
    </p>

    <div class="action-buttons">

        <button type="button"
                id="officeButton"
                class="action-button present"
                onclick="selectOffice()">

            🏢 Office

        </button>


        <button type="button"
                id="wfhButton"
                class="action-button"
                style="background-color:#8e44ad;"
                onclick="selectWFH()">

            🏠 Work From Home

        </button>

    </div>

</div>


<!-- OFFICE CHECK-IN -->

<div id="officeSection"
     class="attendance-panel"
     style="display:none;">

<h2>Office Attendance</h2>

<!-- ATTENDANCE INFORMATION -->

<div class="attendance-info">

    <% if (todayAttendance != null
            && todayAttendance.getCheckInTime() != null) { %>

        <div class="attendance-message">
            ✓ You checked in at
            <strong><%= todayAttendance.getCheckInTime() %></strong>
        </div>

    <% } else { %>

        <div class="attendance-message">
            Click <strong>Check In</strong> to record your arrival time.
        </div>

    <% } %>


    <% if (todayAttendance != null
            && todayAttendance.getCheckOutTime() != null) { %>

        <div class="attendance-message checkout-message">
            ✓ You checked out at
            <strong><%= todayAttendance.getCheckOutTime() %></strong>
        </div>

    <% } %>

</div>


<!-- ACTION BUTTONS -->

<div class="action-buttons">

    <% if (todayAttendance != null
            && todayAttendance.getCheckInTime() != null) { %>

        <!-- CHECK-IN COMPLETED -->

        <button type="button"
                class="action-button checked-in"
                disabled>

            ✓ Checked In

        </button>


        <!-- CHECK-OUT -->

        <% if (todayAttendance.getCheckOutTime() == null) { %>

            <form action="AttendanceServlet"
                  method="post">

                <input type="hidden"
                       name="action"
                       value="checkout">

                <button type="submit"
                        class="action-button present">

                    Check Out

                </button>

            </form>

        <% } else { %>

            <!-- CHECK-OUT COMPLETED -->

            <button type="button"
                    class="action-button checked-in"
                    disabled>

                ✓ Checked Out

            </button>

        <% } %>


    <% } else { %>

        <!-- CHECK-IN -->

        <form action="AttendanceServlet"
              method="post">

            <input type="hidden"
                   name="action"
                   value="checkin">

            <input type="hidden"
                   name="workMode"
                   value="OFFICE">

            <button type="submit"
                    class="action-button present">

                Check In

            </button>

        </form>

    <% } %>

</div>

</div>


<!-- WFH -->

<div id="wfhSection"
     class="attendance-panel"
     style="<%= (todayAttendance != null
             && todayAttendance.getCheckInTime() != null
             && todayAttendance.isRemote())
             ? "display:block;"
             : "display:none;" %>">


    <h2>Work From Home</h2>
    
    <!-- WFH ATTENDANCE INFORMATION -->

    <div class="attendance-info">

        <% if (todayAttendance != null
                && todayAttendance.getCheckInTime() != null
                && todayAttendance.isRemote()) { %>

            <div class="attendance-message">

                ✓ You have been successfully checked in at
                <strong>
                    <%= todayAttendance.getCheckInTime() %>
                </strong>.

            </div>

        <% } else { %>

            <div class="attendance-message">

                Click <strong>Check In</strong> to start your work session.

            </div>

         <% } %>


        <% if (todayAttendance != null
                && todayAttendance.getCheckOutTime() != null
                && todayAttendance.isRemote()) { %>

            <div class="attendance-message checkout-message">

                ✓ You have been successfully checked out at
                <strong>
                    <%= todayAttendance.getCheckOutTime() %>
                </strong>.

            </div>

        <% } %>

    </div>


    <!-- WFH ACTIONS -->

    <div class="action-buttons">

        <% if (todayAttendance != null
                && todayAttendance.getCheckInTime() != null
                && todayAttendance.isRemote()) { %>


            <!-- CHECK-IN COMPLETED -->

            <button type="button"
                    class="action-button checked-in"
                    disabled>

                ✓ Checked In

            </button>


            <!-- CHECK-OUT NOT YET DONE -->

            <% if (todayAttendance.getCheckOutTime() == null) { %>

                <form action="AttendanceServlet"
                      method="post"
                      enctype="multipart/form-data">

                    <input type="hidden"
                           name="action"
                           value="wfhCheckout">


                    <div class="upload-section">

                        <label>
                            Upload Work Document
                        </label>

                        <input type="file"
                               name="wfhDocument">

                    </div>


                    <button type="submit"
                            class="action-button present">

                        Check Out

                    </button>

                </form>


            <% } else { %>


                <!-- CHECK-OUT COMPLETED -->

                <button type="button"
                        class="action-button checked-in"
                        disabled>

                    ✓ Checked Out

                </button>


            <% } %>


        <% } else { %>


            <!-- WFH CHECK-IN -->

            <form action="AttendanceServlet"
                  method="post">

                <input type="hidden"
                       name="action"
                       value="checkin">

                <input type="hidden"
                       name="workMode"
                       value="WFH">

                <button type="submit"
                        class="action-button present">

                    Check In

                </button>

            </form>


        <% } %>

    </div>

</div>


<script>

function showWorkMode() {

    // Present selected
    document.getElementById("presentButton").disabled = true;

    // Absent cannot be selected now
    document.getElementById("absentButton").disabled = true;

    // Show work mode selection
    document.getElementById("workMode").style.display = "block";

    // Hide attendance sections
    document.getElementById("officeSection").style.display = "none";
    document.getElementById("wfhSection").style.display = "none";
}


function selectOffice() {

    // Office selected
    document.getElementById("officeButton").disabled = true;

    // WFH cannot be selected now
    document.getElementById("wfhButton").disabled = true;

    // Show Office section
    document.getElementById("officeSection").style.display = "block";

    // Hide WFH section
    document.getElementById("wfhSection").style.display = "none";
}


function selectWFH() {

    // WFH selected
    document.getElementById("wfhButton").disabled = true;

    // Office cannot be selected now
    document.getElementById("officeButton").disabled = true;

    // Show WFH section
    document.getElementById("wfhSection").style.display = "block";

    // Hide Office section
    document.getElementById("officeSection").style.display = "none";
}

function submitAbsent(button) {

    // Disable both buttons
    document.getElementById("presentButton").disabled = true;
    button.disabled = true;

    // Submit the form manually
    document.getElementById("absentForm").submit();
}
</script>
        
    </div> 

</body>
</html>