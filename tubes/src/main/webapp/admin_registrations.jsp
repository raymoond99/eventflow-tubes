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
    String filterEv = isAdmin ? "" : " WHERE organizer_id = " + userId;
    String filterJoin = isAdmin ? "" : " AND e.organizer_id = " + userId;

    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
    rupiah.setMaximumFractionDigits(0);

    int totalEvent = 0, totalTiket = 0, totalPendapatan = 0;
    JDBC db = new JDBC();
    if (db.isConnected) {
        try {
            ResultSet s1 = db.getData("SELECT COUNT(*) AS c FROM events" + filterEv);
            if (s1 != null && s1.next()) totalEvent = s1.getInt("c");
            ResultSet s2 = db.getData(
                "SELECT COALESCE(SUM(r.jumlah_tiket),0) AS t, COALESCE(SUM(r.total_harga),0) AS p "
                + "FROM registrations r JOIN events e ON r.event_id = e.id "
                + "WHERE r.status='confirmed'" + filterJoin
            );
            if (s2 != null && s2.next()) {
                totalTiket = s2.getInt("t");
                totalPendapatan = s2.getInt("p");
            }
        } catch (Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>Daftar Peserta — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container" style="padding-bottom: 48px;">
        <div class="page-header">
            <div>
                <h1 style="font-size: 1.6rem; font-weight: 800;">Daftar Peserta & Transaksi</h1>
                <p style="color: var(--text-muted); font-size: 0.92rem;">Ringkasan penjualan tiket dan peserta terdaftar.</p>
            </div>
            <a href="admin_events.jsp" class="btn btn-secondary btn-sm">Kelola Event</a>
        </div>

        <div class="summary-grid">
            <div class="summary-card">
                <span>Total Event</span>
                <strong><%= totalEvent %></strong>
            </div>
            <div class="summary-card">
                <span>Tiket Terjual</span>
                <strong><%= totalTiket %></strong>
            </div>
            <div class="summary-card">
                <span>Total Pendapatan</span>
                <strong><%= rupiah.format(totalPendapatan) %></strong>
            </div>
        </div>

        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Kode</th>
                        <th>Peserta</th>
                        <th>Event</th>
                        <th>Jumlah</th>
                        <th>Total</th>
                        <th>Status</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        if (db.isConnected) {
                            try {
                                String q = "SELECT r.id, r.jumlah_tiket, r.total_harga, r.status, u.nama, u.email, e.judul "
                                         + "FROM registrations r "
                                         + "JOIN users u ON r.user_id = u.id "
                                         + "JOIN events e ON r.event_id = e.id "
                                         + (isAdmin ? "" : "WHERE e.organizer_id = " + userId + " ")
                                         + "ORDER BY r.created_at DESC";
                                ResultSet rs = db.getData(q);
                                boolean hasData = false;
                                while (rs != null && rs.next()) {
                                    hasData = true;
                                    int regId = rs.getInt("id");
                                    String status = rs.getString("status");
                                    int total = rs.getInt("total_harga");
                                    String badge = "confirmed".equals(status) ? "badge-success" : "badge-danger";
                    %>
                    <tr>
                        <td>#EF-<%= String.format("%04d", regId) %></td>
                        <td>
                            <strong><%= rs.getString("nama") %></strong><br>
                            <span style="font-size: 0.8rem; color: var(--text-muted);"><%= rs.getString("email") %></span>
                        </td>
                        <td><%= rs.getString("judul") %></td>
                        <td><%= rs.getInt("jumlah_tiket") %></td>
                        <td><%= (total == 0) ? "Gratis" : rupiah.format(total) %></td>
                        <td><span class="badge <%= badge %>"><%= status.toUpperCase() %></span></td>
                        <td><a href="e_ticket.jsp?id=<%= regId %>" class="btn btn-secondary btn-sm">E-Ticket</a></td>
                    </tr>
                    <%
                                }
                                if (!hasData) {
                    %>
                    <tr><td colspan="7" style="text-align: center; color: var(--text-muted); padding: 28px;">Belum ada transaksi pendaftaran.</td></tr>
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