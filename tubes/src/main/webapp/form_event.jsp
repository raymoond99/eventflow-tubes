<%@page import="classes.JDBC, java.sql.ResultSet"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String role = (String) session.getAttribute("user_role");
    Integer userId = (Integer) session.getAttribute("user_id");
    if (userId == null || (!"admin".equals(role) && !"organizer".equals(role))) {
        response.sendRedirect("login.jsp?err=unauthorized");
        return;
    }

    String id = request.getParameter("id");
    boolean isEdit = (id != null && !id.trim().isEmpty());

    String judul = "", kategori = "Teknologi", tanggal = "", waktu = "09:00", lokasi = "", banner = "", deskripsi = "";
    int harga = 0, kuota = 50;

    if (isEdit) {
        JDBC db = new JDBC();
        if (db.isConnected) {
            try {
                String ownerFilter = "admin".equals(role) ? "" : " AND organizer_id = " + userId;
                ResultSet rs = db.getData("SELECT * FROM events WHERE id = '" + id.replace("'", "") + "'" + ownerFilter);
                if (rs != null && rs.next()) {
                    judul = rs.getString("judul");
                    kategori = rs.getString("kategori");
                    tanggal = rs.getString("tanggal");
                    waktu = rs.getString("waktu");
                    lokasi = rs.getString("lokasi");
                    harga = rs.getInt("harga");
                    kuota = rs.getInt("kuota");
                    banner = rs.getString("banner_url");
                    deskripsi = rs.getString("deskripsi");
                } else {
                    response.sendRedirect("admin_events.jsp?err=unauthorized");
                    return;
                }
            } finally {
                db.disconnect();
            }
        }
    }

    String formAction = isEdit ? "EventServlet?m=upd&id=" + id : "EventServlet";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEdit ? "Edit Event" : "Tambah Event" %> — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container">
        <div class="form-card wide">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 22px; flex-wrap: wrap; gap: 10px;">
                <h2 style="font-size: 1.45rem; font-weight: 800;"><%= isEdit ? "Edit Data Event" : "Tambah Event Baru" %></h2>
                <a href="admin_events.jsp" class="btn btn-secondary btn-sm">&larr; Kembali</a>
            </div>

            <form method="post" action="<%= formAction %>">
                <div class="form-group">
                    <label for="judul">Judul Event</label>
                    <input type="text" id="judul" name="judul" class="form-control" value="<%= judul %>" required>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                    <div class="form-group">
                        <label for="kategori">Kategori</label>
                        <select id="kategori" name="kategori" class="form-control">
                            <option value="Teknologi" <%= "Teknologi".equals(kategori) ? "selected" : "" %>>Teknologi</option>
                            <option value="Workshop" <%= "Workshop".equals(kategori) ? "selected" : "" %>>Workshop</option>
                            <option value="Hiburan" <%= "Hiburan".equals(kategori) ? "selected" : "" %>>Hiburan</option>
                            <option value="Edukasi" <%= "Edukasi".equals(kategori) ? "selected" : "" %>>Edukasi</option>
                            <option value="Lainnya" <%= "Lainnya".equals(kategori) ? "selected" : "" %>>Lainnya</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="lokasi">Lokasi</label>
                        <input type="text" id="lokasi" name="lokasi" class="form-control" value="<%= lokasi %>" required>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                    <div class="form-group">
                        <label for="tanggal">Tanggal</label>
                        <input type="date" id="tanggal" name="tanggal" class="form-control" value="<%= tanggal %>" required>
                    </div>
                    <div class="form-group">
                        <label for="waktu">Waktu</label>
                        <input type="time" id="waktu" name="waktu" class="form-control" value="<%= waktu %>" required>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                    <div class="form-group">
                        <label for="harga">Harga Tiket (Rp, isi 0 jika gratis)</label>
                        <input type="number" id="harga" name="harga" class="form-control" value="<%= harga %>" min="0" required>
                    </div>
                    <div class="form-group">
                        <label for="kuota">Kuota Tiket</label>
                        <input type="number" id="kuota" name="kuota" class="form-control" value="<%= kuota %>" min="0" required>
                    </div>
                </div>

                <div class="form-group">
                    <label for="banner_url">URL Gambar Banner (opsional)</label>
                    <input type="url" id="banner_url" name="banner_url" class="form-control" value="<%= banner %>" placeholder="https://...">
                    <img id="bannerPreview" alt="Preview Banner" style="display:none; width:100%; max-height:200px; object-fit:cover; border-radius:10px; margin-top:10px; border:1px solid var(--border);">
                </div>

                <div class="form-group">
                    <label for="deskripsi">Deskripsi Event</label>
                    <textarea id="deskripsi" name="deskripsi" rows="4" class="form-control" required><%= deskripsi %></textarea>
                </div>

                <div style="display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px;">
                    <a href="admin_events.jsp" class="btn btn-secondary">Batal</a>
                    <button type="submit" class="btn btn-primary btn-lg"><%= isEdit ? "Simpan Perubahan" : "Publikasikan Event" %></button>
                </div>
            </form>
        </div>
    </div>

    <script src="assets/script.js"></script>
</body>
</html>