package com.nimbus.admin.dao;

import com.nimbus.admin.model.Attendance;
import com.nimbus.admin.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Date;
import java.sql.Time;
import java.time.LocalTime;
import java.time.Duration;


public class AttendanceDAO {

    /* Check whether the employee already has an attendance record for today */
    public Attendance getTodayAttendance(int empId) {

        Attendance attendance = null;

        String sql = "SELECT attendance_id, emp_id, attendance_date, "
                + "check_in_time, check_out_time, check_in_lat, "
                + "check_in_long, is_remote, status, late_approval, "
                + "auto_checkout "
                + "FROM attendance "
                + "WHERE emp_id = ? AND attendance_date = ?";

        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, empId);
            ps.setDate(2, Date.valueOf(java.time.LocalDate.now()));

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                attendance = new Attendance();

                attendance.setAttendanceId(
                        rs.getInt("attendance_id"));

                attendance.setEmpId(
                        rs.getInt("emp_id"));

                attendance.setAttendanceDate(
                        rs.getDate("attendance_date").toLocalDate());

                Time checkIn = rs.getTime("check_in_time");

                if (checkIn != null) {
                    attendance.setCheckInTime(
                            checkIn.toLocalTime());
                }

                Time checkOut = rs.getTime("check_out_time");

                if (checkOut != null) {
                    attendance.setCheckOutTime(
                            checkOut.toLocalTime());
                }

                attendance.setCheckInLat(
                        rs.getDouble("check_in_lat"));

                attendance.setCheckInLong(
                        rs.getDouble("check_in_long"));

                attendance.setRemote(
                        rs.getBoolean("is_remote"));

                attendance.setStatus(
                        rs.getString("status"));

                attendance.setLateApproval(
                        rs.getString("late_approval"));

                attendance.setAutoCheckout(
                        rs.getBoolean("auto_checkout"));
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return attendance;
    }


    // Mark employee's check-in
    public boolean checkIn(int empId, boolean isRemote) {

        String sql = "INSERT INTO attendance "
                + "(emp_id, attendance_date, check_in_time, "
                + "is_remote, status) "
                + "VALUES (?, ?, ?, ?, ?)";

        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, empId);

            ps.setDate(2,
                    Date.valueOf(java.time.LocalDate.now()));

            ps.setTime(3,
                    Time.valueOf(java.time.LocalTime.now()));

            ps.setBoolean(4, isRemote);

            if(isRemote){
                ps.setString(5,"WORKING");
            }else{
                ps.setString(5,"PRESENT");
            }
            
            int result = ps.executeUpdate();

            ps.close();
            con.close();

            return result > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    // Mark employee's check-out
    public boolean checkOut(int empId) {

        Attendance attendance = getTodayAttendance(empId);

    // No attendance / no check-in / already checked out
        if (attendance == null
                || attendance.getCheckInTime() == null
                || attendance.getCheckOutTime() != null) {

            return false;
        }

        LocalTime checkIn = attendance.getCheckInTime();
        LocalTime checkOut = LocalTime.now();

        String finalStatus;

    // =====================================
    // WFH
    // =====================================
        if (attendance.isRemote()) {

        // WFH does not have Late or Half Day
            finalStatus = "PRESENT";

        }

    // =====================================
    // OFFICE
    // =====================================
        else {

            long minutesWorked =
                    Duration.between(checkIn, checkOut).toMinutes();

        // Less than 4 hours 30 minutes
            if (minutesWorked < 270) {

                finalStatus = "HALF_DAY";

            }
        // Check-in after 9:00 AM
            else if (checkIn.isAfter(LocalTime.of(9, 0))) {

                finalStatus = "LATE";

            }
            else {

                finalStatus = "PRESENT";
            }
        }

        String sql =
                "UPDATE attendance "
            + "SET check_out_time = ?, status = ? "
            + "WHERE emp_id = ? "
            + "AND attendance_date = ? "
            + "AND check_in_time IS NOT NULL "
            + "AND check_out_time IS NULL";

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setTime(1, Time.valueOf(checkOut));
            ps.setString(2, finalStatus);
            ps.setInt(3, empId);

            ps.setDate(
                    4,
                    Date.valueOf(java.time.LocalDate.now())
            );

            int result = ps.executeUpdate();

            ps.close();
            con.close();

            return result > 0;

        } catch (Exception e) {

            e.printStackTrace();
            return false;
        }
    }
    public boolean markAbsent(int empId) {

        String sql =
                "INSERT INTO attendance "
                + "(emp_id, attendance_date, status) "
                + "VALUES (?, ?, ?)";

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql);

            ps.setInt(1, empId);

            ps.setDate(
                    2,
                    Date.valueOf(
                            java.time.LocalDate.now()
                    )
            );

            ps.setString(3, "ABSENT");

            int result =
                    ps.executeUpdate();

            ps.close();
            con.close();

            return result > 0;

        } catch (Exception e) {

            e.printStackTrace();

            return false;
        }
    }
}