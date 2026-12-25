<%@page import="classes.JDBC, java.sql.ResultSet, java.text.NumberFormat, java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Integer userId = (Integer) session.getAttribute("user_id");
    if (userId == null) {
        response.sendRedirect("login.jsp?err=login_required");
        return;
    }
    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
    rupiah.setMaximumFractionDigits(0);
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tiket Saya — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container" style="padding-bottom: 48px;">
        <div class="page-header">
            <div>
                <h1 style="font-size: 1.6rem; font-weight: 800;">Tiket Saya</h1>
                <p style="color: var(--text-muted); font-size: 0.92rem;">Daftar semua event yang pernah kamu pesan.</p>
            </div>
            <a href="index.jsp" class="btn btn-primary btn-sm">+ Pesan Event Lain</a>
        </div>

        <%
            String msg = request.getParameter("msg");
            String err = request.getParameter("err");
            if ("booked".equals(msg)) {
        %>
            <div class="alert alert-success">Tiket berhasil dipesan!</div>
        <% } else if ("cancelled".equals(msg)) { %>
            <div class="alert alert-success">Pesanan berhasil dibatalkan dan kuota event telah dikembalikan.</div>
        <% } else if ("cancel_failed".equals(err)) { %>
            <div class="alert alert-danger">Gagal membatalkan pesanan.</div>
        <% } %>

        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Event</th>
                        <th>Jadwal & Lokasi</th>
                        <th>Jumlah</th>
                        <th>Total Harga</th>
                        <th>Status</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        JDBC db = new JDBC();
                        if (db.isConnected) {
                            try {
                                String q = "SELECT r.id, r.jumlah_tiket, r.total_harga, r.status, "
                                         + "e.judul, e.tanggal, e.lokasi "
                                         + "FROM registrations r JOIN events e ON r.event_id = e.id "
                                         + "WHERE r.user_id = " + userId + " ORDER BY r.created_at DESC";
                                ResultSet rs = db.getData(q);
                                boolean hasData = false;
                                while (rs != null && rs.next()) {
                                    hasData = true;
                                    int regId = rs.getInt("id");
                                    String judul = rs.getString("judul");
                                    String status = rs.getString("status");
                                    int total = rs.getInt("total_harga");
                                    String badgeClass = "confirmed".equals(status) ? "badge-success"
                                                      : ("cancelled".equals(status) ? "badge-danger" : "badge-warning");
                    %>
                    <tr>
                        <td><strong><%= judul %></strong></td>
                        <td>
                            <%= rs.getString("tanggal") %><br>
                            <span style="font-size: 0.82rem; color: var(--text-muted);"><%= rs.getString("lokasi") %></span>
                        </td>
                        <td><%= rs.getInt("jumlah_tiket") %> tiket</td>
                        <td><%= (total == 0) ? "Gratis" : rupiah.format(total) %></td>
                        <td><span class="badge <%= badgeClass %>"><%= status.toUpperCase() %></span></td>
                        <td style="display: flex; gap: 6px; flex-wrap: wrap;">
                            <a href="e_ticket.jsp?id=<%= regId %>" class="btn btn-secondary btn-sm">E-Ticket</a>
                            <% if ("confirmed".equals(status)) { %>
                                <button type="button" class="btn btn-danger-soft btn-sm"
                                        onclick="confirmCancelTicket('RegistrationServlet?action=cancel&id=<%= regId %>', '<%= judul.replace("'", "\\'") %>')">
                                    Batalkan
                                </button>
                            <% } %>
                        </td>
                    </tr>
                    <%
                                }
                                if (!hasData) {
                    %>
                    <tr>
                        <td colspan="6" style="text-align: center; color: var(--text-muted); padding: 28px;">
                            Kamu belum memesan tiket event apa pun.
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