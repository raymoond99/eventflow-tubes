<%@page import="classes.JDBC, java.sql.ResultSet, java.text.NumberFormat, java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String id = request.getParameter("id");
    if (id == null || id.trim().isEmpty()) {
        response.sendRedirect("index.jsp");
        return;
    }

    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
    rupiah.setMaximumFractionDigits(0);

    String judul = "", kategori = "", tanggal = "", waktu = "", lokasi = "", banner = "", deskripsi = "";
    int harga = 0, kuota = 0;
    boolean found = false;

    JDBC db = new JDBC();
    if (db.isConnected) {
        try {
            ResultSet rs = db.getData("SELECT * FROM events WHERE id = '" + id.replace("'", "") + "'");
            if (rs != null && rs.next()) {
                found = true;
                judul = rs.getString("judul");
                kategori = rs.getString("kategori");
                tanggal = rs.getString("tanggal");
                waktu = rs.getString("waktu");
                lokasi = rs.getString("lokasi");
                harga = rs.getInt("harga");
                kuota = rs.getInt("kuota");
                banner = rs.getString("banner_url");
                deskripsi = rs.getString("deskripsi");
                if (banner == null || banner.trim().isEmpty()) {
                    banner = "https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800";
                }
            }
        } finally {
            db.disconnect();
        }
    }

    if (!found) {
        response.sendRedirect("index.jsp?err=not_found");
        return;
    }
%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title><%= judul%> — EventFlow</title>
        <link rel="stylesheet" href="assets/style.css?v=3">
    </head>
    <body>
        <jsp:include page="navbar.jsp" />

        <div class="container" style="padding: 32px 0 56px;">
            <a href="index.jsp" class="btn btn-secondary btn-sm" style="margin-bottom: 20px;">&larr; Kembali ke Katalog</a>

            <%
                String err = request.getParameter("err");
                if ("kuota".equals(err)) {
            %>
            <div class="alert alert-danger">Jumlah tiket melebihi sisa kuota yang tersedia.</div>
            <% } else if ("invalid_qty".equals(err)) { %>
            <div class="alert alert-danger">Jumlah tiket minimal 1.</div>
            <% }%>

            <div class="card" style="overflow: hidden;">
                <div style="height: 300px; overflow: hidden; position: relative;">
                    <img src="<%= banner%>" alt="<%= judul%>" style="width: 100%; height: 100%; object-fit: cover;">
                    <span class="badge badge-floating"><%= kategori%></span>
                </div>

                <div class="card-body" style="padding: 28px;">
                    <h1 style="font-size: 1.9rem; font-weight: 800; margin-bottom: 12px;"><%= judul%></h1>

                    <div style="display: flex; flex-wrap: wrap; gap: 16px; color: var(--text-muted); font-size: 0.94rem; margin-bottom: 20px;">
                        <span>📅 <strong><%= tanggal%></strong></span>
                        <span>⏰ <strong><%= waktu%></strong></span>
                        <span>📍 <strong><%= lokasi%></strong></span>
                        <span>🎟️ Sisa kuota: <strong><%= kuota%></strong></span>
                    </div>

                    <p style="font-size: 1rem; color: var(--text); margin-bottom: 28px; white-space: pre-line;"><%= deskripsi%></p>

                    <div style="border-top: 1px solid var(--border); padding-top: 22px; display: flex; align-items: flex-end; justify-content: space-between; flex-wrap: wrap; gap: 20px;">
                        <div>
                            <span style="font-size: 0.85rem; color: var(--text-muted); display: block;">Harga per tiket</span>
                            <span class="price" style="font-size: 1.6rem;"><%= (harga == 0) ? "Gratis" : rupiah.format(harga)%></span>
                        </div>

                        <% if (kuota > 0) {%>
                        <form method="post" action="RegistrationServlet?action=book" style="display: flex; align-items: flex-end; gap: 16px; flex-wrap: wrap;">
                            <input type="hidden" name="event_id" value="<%= id%>">
                            <div>
                                <label style="font-size: 0.82rem; font-weight: 600; display: block; margin-bottom: 6px;">Jumlah Tiket</label>
                                <div class="qty-stepper">
                                    <button type="button" onclick="ubahQty(-1)">−</button>
                                    <input type="number" id="jumlah_tiket" name="jumlah_tiket" value="1" min="1" max="<%= kuota%>" readonly>
                                    <button type="button" onclick="ubahQty(1)">+</button>
                                </div>
                            </div>
                            <div>
                                <span style="font-size: 0.82rem; color: var(--text-muted); display: block;">Total Bayar</span>
                                <strong id="totalBayar" style="font-size: 1.35rem; color: var(--primary);"><%= (harga == 0) ? "Gratis" : rupiah.format(harga)%></strong>
                            </div>
                            <button type="submit" class="btn btn-primary btn-lg">Pesan Tiket Sekarang</button>
                        </form>

                        <script>
    const hargaSatuan = <%= harga%>;
    const maxKuota = <%= kuota%>;
    function formatRupiah(num) {
        return num === 0 ? 'Gratis' : 'Rp' + num.toLocaleString('id-ID');
    }
    function ubahQty(delta) {
        const input = document.getElementById('jumlah_tiket');
        let val = parseInt(input.value, 10) + delta;
        if (val < 1)
            val = 1;
        if (val > maxKuota)
            val = maxKuota;
        input.value = val;
        document.getElementById('totalBayar').textContent = formatRupiah(val * hargaSatuan);
    }
                        </script>
                        <% } else { %>
                        <button class="btn btn-secondary btn-lg" disabled>Tiket Habis</button>
                        <% }%>
                    </div> 
                </div>
            </div>
        </div>
    </body>
</html>