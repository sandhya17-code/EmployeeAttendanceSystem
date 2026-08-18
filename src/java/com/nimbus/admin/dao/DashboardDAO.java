package com.nimbus.admin.dao;

import com.nimbus.admin.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import java.time.LocalDate;
import java.time.DayOfWeek;
import java.time.temporal.TemporalAdjusters;

public class DashboardDAO {

    // ==============================
    // TOTAL ACTIVE EMPLOYEES
    // ==============================
    public int getTotalEmployees() {

        String sql =
                "SELECT COUNT(*) "
                + "FROM employees "
                + "WHERE employment_status = 'ACTIVE'";

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                int count = rs.getInt(1);

                rs.close();
                ps.close();
                con.close();

                return count;
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }


    // ==============================
    // PRESENT TODAY
    // ==============================
    public int getPresentToday() {

        String sql =
                "SELECT COUNT(*) "
                + "FROM attendance "
                + "WHERE attendance_date = CURDATE() "
                + "AND status = 'PRESENT'";

        return getCount(sql);
    }


    // ==============================
    // ABSENT TODAY
    // ==============================
    public int getAbsentToday() {

        String sql =
                "SELECT COUNT(*) "
                + "FROM attendance "
                + "WHERE attendance_date = CURDATE() "
                + "AND status = 'ABSENT'";

        return getCount(sql);
    }


    // ==============================
    // LATE TODAY
    // ==============================
    public int getLateToday() {

        String sql =
                "SELECT COUNT(*) "
                + "FROM attendance "
                + "WHERE attendance_date = CURDATE() "
                + "AND status = 'LATE'";

        return getCount(sql);
    }


    // ==============================
    // HALF DAY TODAY
    // ==============================
    public int getHalfDayToday() {

        String sql =
                "SELECT COUNT(*) "
                + "FROM attendance "
                + "WHERE attendance_date = CURDATE() "
                + "AND status = 'HALF_DAY'";

        return getCount(sql);
    }


    // ==============================
    // COMMON COUNT METHOD
    // ==============================
    private int getCount(String sql) {

        try {

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql);

            ResultSet rs =
                    ps.executeQuery();

            if (rs.next()) {

                int count = rs.getInt(1);

                rs.close();
                ps.close();
                con.close();

                return count;
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }
    public double getWeeklyAttendancePercentage(
        LocalDate weekStart,
        LocalDate weekEnd) {

        String sql =
                "SELECT "
            + "(COUNT(CASE "
            + "WHEN status IN ('PRESENT', 'LATE', 'HALF_DAY') "
            + "THEN 1 END) * 100.0) "
            + "/ NULLIF("
            + "(SELECT COUNT(*) FROM employees "
            + "WHERE employment_status = 'ACTIVE') "
            + "* 5, 0) "
            + "FROM attendance "
            + "WHERE attendance_date BETWEEN ? AND ?";

        try {

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(sql);

            ps.setDate(
                    1,
                    java.sql.Date.valueOf(weekStart)
            );

            ps.setDate(
                    2,
                    java.sql.Date.valueOf(weekEnd)
            );

            ResultSet rs =
                    ps.executeQuery();

            if (rs.next()) {

                double percentage =
                        rs.getDouble(1);

                rs.close();
                ps.close();
                con.close();

                return percentage;
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }
    public double[] getLastFourCompletedWeeks() {

        double[] weeklyPercentages = new double[4];

        LocalDate today = LocalDate.now();

    // Find the Monday of the current week
        LocalDate currentWeekStart =
                today.with(
                        TemporalAdjusters.previousOrSame(
                                DayOfWeek.MONDAY
                        )
                );

    // Start from the previous completed week
        LocalDate weekEnd =
                currentWeekStart.minusDays(1);

        for (int i = 3; i >= 0; i--) {

            LocalDate weekStart =
                    weekEnd.minusDays(6);

            weeklyPercentages[i] =
                    getWeeklyAttendancePercentage(
                            weekStart,
                            weekEnd
                    );

        // Move to previous week
            weekEnd =
                    weekStart.minusDays(1);
        }

        return weeklyPercentages;
    }
}