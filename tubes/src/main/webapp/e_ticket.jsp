<%@page import="classes.JDBC, java.sql.ResultSet, java.text.NumberFormat, java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Integer userId = (Integer) session.getAttribute("user_id");
    String role = (String) session.getAttribute("user_role");
    if (userId == null) {
        response.sendRedirect("login.jsp?err=login_required");
        return;
    }

    String id = request.getParameter("id");
    if (id == null || id.trim().isEmpty()) {
        response.sendRedirect("tiket_saya.jsp");
        return;
    }

    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
    rupiah.setMaximumFractionDigits(0);

    boolean found = false;
    String judul = "", kategori = "", tanggal = "", waktu = "", lokasi = "", namaUser = "", status = "";
    int qty = 0, total = 0, regId = 0;

    JDBC db = new JDBC();
    if (db.isConnected) {
        try {
            String filterOwner = "admin".equals(role) ? "" : " AND r.user_id = " + userId;
            String q = "SELECT r.id, r.jumlah_tiket, r.total_harga, r.status, u.nama, "
                     + "e.judul, e.kategori, e.tanggal, e.waktu, e.lokasi "
                     + "FROM registrations r "
                     + "JOIN users u ON r.user_id = u.id "
                     + "JOIN events e ON r.event_id = e.id "
                     + "WHERE r.id = '" + id.replace("'", "") + "'" + filterOwner;
            ResultSet rs = db.getData(q);
            if (rs != null && rs.next()) {
                found = true;
                regId = rs.getInt("id");
                qty = rs.getInt("jumlah_tiket");
                total = rs.getInt("total_harga");
                status = rs.getString("status");
                namaUser = rs.getString("nama");
                judul = rs.getString("judul");
                kategori = rs.getString("kategori");
                tanggal = rs.getString("tanggal");
                waktu = rs.getString("waktu");
                lokasi = rs.getString("lokasi");
            }
        } finally {
            db.disconnect();
        }
    }

    if (!found) {
        response.sendRedirect("tiket_saya.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>E-Ticket #EF-<%= regId %> — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container" style="padding: 28px 0 56px;">
        <div class="no-print" style="max-width: 680px; margin: 0 auto 14px; display: flex; justify-content: space-between; gap: 10px;">
            <a href="<%= "admin".equals(role) ? "admin_registrations.jsp" : "tiket_saya.jsp" %>" class="btn btn-secondary btn-sm">&larr; Kembali</a>
            <button onclick="window.print()" class="btn btn-primary btn-sm">Cetak / Simpan PDF</button>
        </div>

        <div class="ticket-card">
            <div class="ticket-head">
                <div>
                    <div style="font-size: 0.78rem; color: var(--primary); font-weight: 700; letter-spacing: 1.2px;">E-TICKET RESMI</div>
                    <h2 style="font-size: 1.5rem; font-weight: 800; margin-top: 4px;"><%= judul %></h2>
                </div>
                <div style="text-align: right;">
                    <div class="ticket-label">Kode Booking</div>
                    <div style="font-size: 1.25rem; font-weight: 800; color: var(--primary);">#EF-<%= String.format("%04d", regId) %></div>
                </div>
            </div>

            <div class="ticket-body">
                <div class="ticket-grid">
                    <div>
                        <div class="ticket-label">Nama Pemesan</div>
                        <div class="ticket-val"><%= namaUser %></div>
                    </div>
                    <div>
                        <div class="ticket-label">Status</div>
                        <div class="ticket-val"><%= status.toUpperCase() %></div>
                    </div>
                    <div>
                        <div class="ticket-label">Tanggal & Waktu</div>
                        <div class="ticket-val"><%= tanggal %> • <%= waktu %></div>
                    </div>
                    <div>
                        <div class="ticket-label">Lokasi</div>
                        <div class="ticket-val"><%= lokasi %></div>
                    </div>
                    <div>
                        <div class="ticket-label">Kategori</div>
                        <div class="ticket-val"><%= kategori %></div>
                    </div>
                    <div>
                        <div class="ticket-label">Jumlah / Total</div>
                        <div class="ticket-val"><%= qty %> Tiket — <%= (total == 0) ? "Gratis" : rupiah.format(total) %></div>
                    </div>
                </div>
                <div style="margin-top: 18px; padding-top: 16px; border-top: 1px dashed var(--border); font-size: 0.82rem; color: var(--text-muted); text-align: center;">
                    Tunjukkan e-ticket ini kepada panitia saat registrasi ulang di lokasi acara.
                </div>
            </div>
        </div>
    </div>
</body>
</html>