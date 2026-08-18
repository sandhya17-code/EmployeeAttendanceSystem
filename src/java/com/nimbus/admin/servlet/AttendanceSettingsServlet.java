package com.nimbus.admin.servlet;

import com.nimbus.admin.dao.AttendanceDAO;
import com.nimbus.admin.model.Attendance;
import com.nimbus.admin.model.Employee;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.Part;

import java.io.IOException;

@WebServlet(name = "AttendanceServlet", urlPatterns = {"/AttendanceServlet"})
@MultipartConfig
public class AttendanceSettingsServlet extends HttpServlet {

    
    //***GET****//
    @Override
    protected void doGet(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("GET MESSAGE = "
        + request.getParameter("message"));
        
        // Get logged-in employee from session
        HttpSession session = request.getSession();

        Employee employee =
                (Employee) session.getAttribute("employee");
        

        // If employee is not logged in
        if (employee == null) {
            response.sendRedirect("index.html");
            return;
        }

        // Get employee ID
        int empId = employee.getEmpId();

        // Create DAO
        AttendanceDAO dao = new AttendanceDAO();

        // Check today's attendance
        Attendance todayAttendance =
                dao.getTodayAttendance(empId);
        
        //send attendance object to jsp
        request.setAttribute(
                "todayAttendance",
                todayAttendance
        );
        
        
        String message = request.getParameter("message");

        request.setAttribute("message", message);


        //open attendance.jsp
        request.getRequestDispatcher("attendance.jsp")
                .forward(request, response);
        
    }
        
        //**** POST *****//
        
    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
                throws ServletException, IOException {

        // Get logged-in employee from session
        HttpSession session = request.getSession();

        Employee employee =
                (Employee) session.getAttribute("employee");

        // If employee is not logged in
        if (employee == null) {
            response.sendRedirect("index.html");
            return;
        }

        // Get employee ID
        int empId = employee.getEmpId();

        // Create DAO
        AttendanceDAO dao = new AttendanceDAO();

        // get action from jsp 
        String action = request.getParameter("action");
        
        System.out.println("ACTION = " + action);
        
        // =========================
        // CHECK-IN
        // =========================
        if ("checkin".equals(action)) {

            //check today's attendance 
            Attendance todayAttendance= dao.getTodayAttendance(empId);
            
            // Employee already checked in
            if (todayAttendance != null
                    && todayAttendance.getCheckInTime() != null) {

                response.sendRedirect(
                        "attendance.jsp?message=alreadyCheckedIn");

                return;
            }

            
            //get work mode 
            String workMode = request.getParameter("workMode");
            
            //wfh = true
            //office = false
           
            boolean isRemote = "WFH".equalsIgnoreCase(workMode);
            
            //save check-in

            boolean success =
                    dao.checkIn(empId, isRemote);

            if (success) {

                response.sendRedirect(
                        "AttendanceServlet?message=checkinSuccess");

            } else {

                response.sendRedirect(
                        "AttendanceServlet?message=checkinFailed");
            }
            
            return;
        }
        
        
            // OFFICE CHECK-OUT

        if ("checkout".equals(action)) {

            Attendance todayAttendance =
                    dao.getTodayAttendance(empId);

            if (todayAttendance == null
                    || todayAttendance.getCheckInTime() == null) {

                response.sendRedirect(
                        "AttendanceServlet?message=notCheckedIn");
                return;
            }

            if (todayAttendance.getCheckOutTime() != null) {

                response.sendRedirect(
                        "AttendanceServlet?message=alreadyCheckedOut");
                return;
            }

        // Make sure employee is actually in OFFICE mode
            if (todayAttendance.isRemote()) {

                response.sendRedirect(
                        "AttendanceServlet?message=checkoutFailed");
                return;
            }

            boolean success = dao.checkOut(empId);

            if (success) {

                response.sendRedirect(
                        "AttendanceServlet?message=checkoutSuccess");

            } else {

                response.sendRedirect(
                        "AttendanceServlet?message=checkoutFailed");
            }

            return;
        }
        
        //WFH checkout 
        if ("wfhCheckout".equals(action)) {

            Attendance todayAttendance =
                dao.getTodayAttendance(empId);

            if (todayAttendance == null
                || todayAttendance.getCheckInTime() == null) {

            response.sendRedirect(
                    "AttendanceServlet?message=notCheckedIn");
            return;
            }

            if (todayAttendance.getCheckOutTime() != null) {

                response.sendRedirect(
                        "AttendanceServlet?message=alreadyCheckedOut");
                return; 
            }
            // Make sure this is actually WFH
            if (!todayAttendance.isRemote()) {

                response.sendRedirect(
                        "AttendanceServlet?message=checkoutFailed");

                return;
            }
            // Get uploaded file
            Part document = request.getPart("wfhDocument");

                // No file selected
            if (document == null
                        || document.getSize() == 0) {

                response.sendRedirect(
                        "AttendanceServlet?message=documentRequired");

                return;
            }
    
            boolean success = dao.checkOut(empId);

            if (success) {

                response.sendRedirect(
                        "AttendanceServlet?message=checkoutSuccess");

            } else {

                response.sendRedirect(
                        "AttendanceServlet?message=checkoutFailed");
            }

            return;
        }
       
// MARK ABSENT

        if("absent".equals(action)) {

            Attendance todayAttendance =
                    dao.getTodayAttendance(empId);

    // Already has attendance
            if (todayAttendance != null) {

                response.sendRedirect(
                        "AttendanceServlet?message=alreadyMarked");

                return;
            }

            boolean success =
                    dao.markAbsent(empId);

            if (success) {

                response.sendRedirect(
                        "AttendanceServlet?message=absentSuccess");

            } else {

                response.sendRedirect(
                        "AttendanceServlet?message=absentFailed");
            }

            return;
        }
       
        response.sendRedirect("AttendanceServlet");
    }
}