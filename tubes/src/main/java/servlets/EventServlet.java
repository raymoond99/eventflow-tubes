package servlets;

import classes.JDBC;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "EventServlet", urlPatterns = {"/EventServlet"})
public class EventServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String role = (String) session.getAttribute("user_role");
        Integer userId = (Integer) session.getAttribute("user_id");

        if (userId == null || (!"admin".equals(role) && !"organizer".equals(role))) {
            response.sendRedirect("login.jsp?err=unauthorized");
            return;
        }

        String menu = request.getParameter("m");
        JDBC db = new JDBC();

        if (!db.isConnected) {
            response.sendRedirect("admin_events.jsp?err=db");
            return;
        }

        // Organizer hanya boleh ubah/hapus event miliknya sendiri
        String ownerFilter = "admin".equals(role) ? "" : " AND organizer_id = " + userId;

        try {
            if ("del".equals(menu)) {
                String id = esc(request.getParameter("id"));
                db.runQuery("DELETE FROM events WHERE id = '" + id + "'" + ownerFilter);
                response.sendRedirect("admin_events.jsp?msg=deleted");

            } else if ("upd".equals(menu)) {
                String id = esc(request.getParameter("id"));
                String judul = esc(request.getParameter("judul"));
                String kategori = esc(request.getParameter("kategori"));
                String tanggal = esc(request.getParameter("tanggal"));
                String waktu = esc(request.getParameter("waktu"));
                String lokasi = esc(request.getParameter("lokasi"));
                String harga = esc(request.getParameter("harga"));
                String kuota = esc(request.getParameter("kuota"));
                String banner = esc(request.getParameter("banner_url"));
                String deskripsi = esc(request.getParameter("deskripsi"));

                db.runQuery(
                    "UPDATE events SET "
                    + "judul='" + judul + "', "
                    + "kategori='" + kategori + "', "
                    + "tanggal='" + tanggal + "', "
                    + "waktu='" + waktu + "', "
                    + "lokasi='" + lokasi + "', "
                    + "harga='" + harga + "', "
                    + "kuota='" + kuota + "', "
                    + "banner_url='" + banner + "', "
                    + "deskripsi='" + deskripsi + "' "
                    + "WHERE id='" + id + "'" + ownerFilter
                );
                response.sendRedirect("admin_events.jsp?msg=updated");

            } else {
                String judul = esc(request.getParameter("judul"));
                String kategori = esc(request.getParameter("kategori"));
                String tanggal = esc(request.getParameter("tanggal"));
                String waktu = esc(request.getParameter("waktu"));
                String lokasi = esc(request.getParameter("lokasi"));
                String harga = esc(request.getParameter("harga"));
                String kuota = esc(request.getParameter("kuota"));
                String banner = esc(request.getParameter("banner_url"));
                String deskripsi = esc(request.getParameter("deskripsi"));

                db.runQuery(
                    "INSERT INTO events (organizer_id, judul, kategori, tanggal, waktu, lokasi, harga, kuota, banner_url, deskripsi) "
                    + "VALUES (" + userId + ", '" + judul + "', '" + kategori + "', '" + tanggal + "', '" + waktu + "', '"
                    + lokasi + "', '" + harga + "', '" + kuota + "', '" + banner + "', '" + deskripsi + "')"
                );
                response.sendRedirect("admin_events.jsp?msg=added");
            }
        } catch (Exception e) {
            response.sendRedirect("admin_events.jsp?err=error");
        } finally {
            db.disconnect();
        }
    }

    private String esc(String val) {
        if (val == null) return "";
        return val.replace("'", "''").trim();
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