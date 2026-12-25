<%@page import="classes.JDBC, java.sql.ResultSet, java.text.NumberFormat, java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EventFlow — Temukan & Kelola Event</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <!-- HERO -->
    <section class="hero-dark">
        <div class="container">
            <div class="hero-content">
                <span class="hero-tag">Platform Event & Tiket Modern</span>
                <h1>We Make Every<br><span>Event</span> Happen</h1>
                <p>Temukan seminar teknologi, workshop kreatif, konser musik, hingga bootcamp gratis. Pesan tiket dalam hitungan detik tanpa antre.</p>
                <div class="hero-actions">
                    <a href="#katalog" class="btn btn-primary btn-lg">Jelajahi Event →</a>
                    <a href="register.jsp" class="btn btn-secondary btn-lg">Buat Akun Gratis</a>
                </div>
            </div>
        </div>
    </section>

    <div class="container">
        <!-- STATS BAR -->
        <div class="stats-bar">
            <div class="stat-item">
                <div class="stat-num">50+</div>
                <div class="stat-label">Event<br>Tersedia</div>
            </div>
            <div class="stat-item">
                <div class="stat-num">5</div>
                <div class="stat-label">Kategori<br>Pilihan</div>
            </div>
            <div class="stat-item">
                <div class="stat-num">1K+</div>
                <div class="stat-label">Tiket<br>Terjual</div>
            </div>
            <div class="stat-item">
                <div class="stat-num">98%</div>
                <div class="stat-label">Tingkat<br>Kepuasan</div>
            </div>
        </div>

        <!-- KATEGORI -->
        <section class="section-block">
            <h2 class="section-title">Kategori Event</h2>
            <div class="category-grid">
                <a href="#katalog" class="cat-card" onclick="pilihKategori('Teknologi')">
                    <img src="https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=600" alt="Teknologi">
                    <span>Teknologi</span>
                </a>
                <a href="#katalog" class="cat-card" onclick="pilihKategori('Workshop')">
                    <img src="https://images.unsplash.com/photo-1552664730-d307ca884978?w=600" alt="Workshop">
                    <span>Workshop</span>
                </a>
                <a href="#katalog" class="cat-card" onclick="pilihKategori('Hiburan')">
                    <img src="https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=600" alt="Hiburan">
                    <span>Hiburan & Konser</span>
                </a>
                <a href="#katalog" class="cat-card" onclick="pilihKategori('Edukasi')">
                    <img src="https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=600" alt="Edukasi">
                    <span>Edukasi</span>
                </a>
            </div>
        </section>

        <!-- KATALOG EVENT -->
        <section id="katalog" class="section-block">
            <h2 class="section-title">Event Mendatang</h2>

            <%
                String err = request.getParameter("err");
                if ("db".equals(err)) {
            %>
                <div class="alert alert-danger">Gagal terhubung ke database. Pastikan MySQL di XAMPP sudah menyala.</div>
            <% } else if ("not_found".equals(err)) { %>
                <div class="alert alert-danger">Event tidak ditemukan.</div>
            <% } else if ("error".equals(err)) { %>
                <div class="alert alert-danger">Terjadi kesalahan saat memproses permintaan.</div>
            <% } %>

            <div class="filter-bar">
                <input type="text" id="searchEvent" placeholder="Cari nama event...">
                <select id="filterKategori">
                    <option value="">Semua Kategori</option>
                    <option value="Teknologi">Teknologi</option>
                    <option value="Workshop">Workshop</option>
                    <option value="Hiburan">Hiburan</option>
                    <option value="Edukasi">Edukasi</option>
                    <option value="Lainnya">Lainnya</option>
                </select>
            </div>

            <div class="event-grid">
                <%
                    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
                    rupiah.setMaximumFractionDigits(0);

                    JDBC db = new JDBC();
                    if (db.isConnected) {
                        try {
                            ResultSet rs = db.getData("SELECT * FROM events ORDER BY tanggal ASC");
                            boolean hasData = false;
                            while (rs != null && rs.next()) {
                                hasData = true;
                                int id = rs.getInt("id");
                                String judul = rs.getString("judul");
                                String kategori = rs.getString("kategori");
                                String tanggal = rs.getString("tanggal");
                                String lokasi = rs.getString("lokasi");
                                int harga = rs.getInt("harga");
                                int kuota = rs.getInt("kuota");
                                String banner = rs.getString("banner_url");
                                if (banner == null || banner.trim().isEmpty()) {
                                    banner = "https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800";
                                }
                                String labelHarga = (harga == 0) ? "Gratis" : rupiah.format(harga);
                %>
                <div class="card event-card" data-title="<%= judul %>" data-category="<%= kategori %>">
                    <div class="card-img-wrap">
                        <img src="<%= banner %>" alt="<%= judul %>">
                        <span class="badge badge-floating"><%= kategori %></span>
                    </div>
                    <div class="card-body">
                        <h3 class="card-title"><%= judul %></h3>
                        <div class="card-meta">
                            <span>📅 <%= tanggal %></span>
                            <span>📍 <%= lokasi %></span>
                            <span>🎟️ Sisa kuota: <strong><%= kuota %></strong></span>
                        </div>
                        <div class="card-footer">
                            <span class="price"><%= labelHarga %></span>
                            <a href="detail_event.jsp?id=<%= id %>" class="btn btn-primary btn-sm">Detail →</a>
                        </div>
                    </div>
                </div>
                <%
                            }
                            if (!hasData) {
                %>
                    <p style="color: var(--text-muted);">Belum ada event yang tersedia saat ini.</p>
                <%
                            }
                        } finally {
                            db.disconnect();
                        }
                    } else {
                %>
                    <div class="alert alert-danger" style="grid-column: 1 / -1;">
                        Error DB: <%= db.message %>
                    </div>
                <% } %>
            </div>
        </section>

        <!-- CTA BANNER -->
        <section class="cta-banner">
            <div>
                <span class="hero-tag">Siap Berkolaborasi?</span>
                <h2>Punya Event Seru untuk<br>Dipublikasikan?</h2>
                <p style="color: var(--text-muted); max-width: 480px; margin-bottom: 20px;">
                    Kelola pendaftaran peserta, kuota tiket, dan jadwal acara secara terpusat lewat dashboard EventFlow.
                </p>
                <a href="login.jsp" class="btn btn-primary btn-lg">Mulai Kelola Event →</a>
            </div>
            <div class="pill-list">
                <span class="pill">Seminar</span>
                <span class="pill">Workshop</span>
                <span class="pill">Konser</span>
                <span class="pill">Bootcamp</span>
                <span class="pill">Webinar</span>
                <span class="pill">Komunitas</span>
                <span class="pill">Exhibition</span>
            </div>
        </section>
    </div>

    <footer class="footer">
        <div class="container">
            <strong>Event<span style="color: var(--primary);">Flow</span></strong> &copy; 2026 — Platform Manajemen Event & Tiket.
        </div>
    </footer>

    <script src="assets/script.js"></script>
    <script>
        function pilihKategori(kat) {
            const select = document.getElementById('filterKategori');
            if (select) {
                select.value = kat;
                select.dispatchEvent(new Event('change'));
            }
        }
    </script>
</body>
</html>