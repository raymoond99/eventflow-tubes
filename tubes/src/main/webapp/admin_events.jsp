<%@page import="classes.JDBC, java.sql.ResultSet, java.text.NumberFormat, java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String role = (String) session.getAttribute("user_role");
    Integer userId = (Integer) session.getAttribute("user_id");
    if (userId == null || (!"admin".equals(role) && !"organizer".equals(role))) {
        response.sendRedirect("login.jsp?err=unauthorized");
        return;
    }
    boolean isAdmin = "admin".equals(role);
    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
    rupiah.setMaximumFractionDigits(0);
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kelola Event — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container" style="padding-bottom: 48px;">
        <div class="page-header">
            <div>
                <h1 style="font-size: 1.6rem; font-weight: 800;"><%= isAdmin ? "Kelola Semua Event (Admin)" : "Event Saya" %></h1>
                <p style="color: var(--text-muted); font-size: 0.92rem;">Tambah, ubah, atau hapus event yang tayang di EventFlow.</p>
            </div>
            <a href="form_event.jsp" class="btn btn-primary">+ Tambah Event Baru</a>
        </div>

        <%
            String msg = request.getParameter("msg");
            String err = request.getParameter("err");
            if ("added".equals(msg)) {
        %>
            <div class="alert alert-success">Event baru berhasil ditambahkan.</div>
        <% } else if ("updated".equals(msg)) { %>
            <div class="alert alert-success">Data event berhasil diperbarui.</div>
        <% } else if ("deleted".equals(msg)) { %>
            <div class="alert alert-success">Event berhasil dihapus.</div>
        <% } else if ("db".equals(err) || "error".equals(err)) { %>
            <div class="alert alert-danger">Terjadi kesalahan saat memproses data event.</div>
        <% } %>

        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Judul Event</th>
                        <th>Kategori</th>
                        <th>Tanggal & Lokasi</th>
                        <th>Harga</th>
                        <th>Kuota</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        JDBC db = new JDBC();
                        if (db.isConnected) {
                            try {
                                String query = isAdmin
                                    ? "SELECT * FROM events ORDER BY id DESC"
                                    : "SELECT * FROM events WHERE organizer_id = " + userId + " ORDER BY id DESC";
                                ResultSet rs = db.getData(query);
                                boolean hasData = false;
                                while (rs != null && rs.next()) {
                                    hasData = true;
                                    int id = rs.getInt("id");
                                    String judul = rs.getString("judul");
                                    int harga = rs.getInt("harga");
                    %>
                    <tr>
                        <td>#<%= id %></td>
                        <td><strong><%= judul %></strong></td>
                        <td><span class="badge badge-primary"><%= rs.getString("kategori") %></span></td>
                        <td>
                            <%= rs.getString("tanggal") %><br>
                            <span style="font-size: 0.82rem; color: var(--text-muted);"><%= rs.getString("lokasi") %></span>
                        </td>
                        <td><%= (harga == 0) ? "Gratis" : rupiah.format(harga) %></td>
                        <td><%= rs.getInt("kuota") %></td>
                        <td style="display: flex; gap: 6px; flex-wrap: wrap;">
                            <a href="form_event.jsp?id=<%= id %>" class="btn btn-secondary btn-sm">Edit</a>
                            <button type="button" class="btn btn-danger-soft btn-sm"
                                    onclick="confirmDelete('EventServlet?m=del&id=<%= id %>', '<%= judul.replace("'", "\\'") %>')">
                                Hapus
                            </button>
                        </td>
                    </tr>
                    <%
                                }
                                if (!hasData) {
                    %>
                    <tr>
                        <td colspan="7" style="text-align: center; color: var(--text-muted); padding: 28px;">
                            Belum ada event yang dibuat. Klik <strong>+ Tambah Event Baru</strong> untuk memulai.
                        </td>
                    </tr>
                    <%
                                }
                            } finally {
                                db.disconnect();
                            }
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

    <script src="assets/script.js"></script>
</body>
</html>