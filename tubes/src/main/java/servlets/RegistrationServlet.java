package servlets;

import classes.JDBC;
import java.io.IOException;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "RegistrationServlet", urlPatterns = {"/RegistrationServlet"})
public class RegistrationServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        // Proteksi: wajib login dulu untuk pesan/batalkan tiket
        Integer userId = (Integer) session.getAttribute("user_id");
        if (userId == null) {
            response.sendRedirect("login.jsp?err=login_required");
            return;
        }

        String action = request.getParameter("action");
        JDBC db = new JDBC();

        if (!db.isConnected) {
            response.sendRedirect("index.jsp?err=db");
            return;
        }

        try {
            if ("book".equals(action)) {
                int eventId = Integer.parseInt(request.getParameter("event_id"));
                int jumlah = Integer.parseInt(request.getParameter("jumlah_tiket"));

                if (jumlah <= 0) {
                    response.sendRedirect("detail_event.jsp?id=" + eventId + "&err=invalid_qty");
                    return;
                }

                ResultSet rs = db.getData("SELECT harga, kuota FROM events WHERE id=" + eventId);
                if (rs != null && rs.next()) {
                    int harga = rs.getInt("harga");
                    int kuota = rs.getInt("kuota");

                    if (jumlah > kuota) {
                        response.sendRedirect("detail_event.jsp?id=" + eventId + "&err=kuota");
                        return;
                    }

                    int totalHarga = harga * jumlah;

                    // Simpan transaksi pemesanan
                    db.runQuery(
                        "INSERT INTO registrations (user_id, event_id, jumlah_tiket, total_harga, status) "
                        + "VALUES (" + userId + ", " + eventId + ", " + jumlah + ", " + totalHarga + ", 'confirmed')"
                    );

                    // Kurangi kuota event
                    db.runQuery("UPDATE events SET kuota = kuota - " + jumlah + " WHERE id = " + eventId);

                    response.sendRedirect("tiket_saya.jsp?msg=booked");
                } else {
                    response.sendRedirect("index.jsp?err=not_found");
                }

            } else if ("cancel".equals(action)) {
                int regId = Integer.parseInt(request.getParameter("id"));

                ResultSet rs = db.getData(
                    "SELECT event_id, jumlah_tiket, status FROM registrations "
                    + "WHERE id=" + regId + " AND user_id=" + userId
                );

                if (rs != null && rs.next() && "confirmed".equals(rs.getString("status"))) {
                    int eventId = rs.getInt("event_id");
                    int jumlah = rs.getInt("jumlah_tiket");

                    db.runQuery("UPDATE registrations SET status='cancelled' WHERE id=" + regId);
                    db.runQuery("UPDATE events SET kuota = kuota + " + jumlah + " WHERE id=" + eventId);

                    response.sendRedirect("tiket_saya.jsp?msg=cancelled");
                } else {
                    response.sendRedirect("tiket_saya.jsp?err=cancel_failed");
                }
            }
        } catch (Exception e) {
            response.sendRedirect("index.jsp?err=error");
        } finally {
            db.disconnect();
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}