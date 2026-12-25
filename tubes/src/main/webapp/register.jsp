<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Daftar Akun — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container auth-wrapper">
        <div class="form-card">
            <h2 style="font-size: 1.5rem; font-weight: 800; margin-bottom: 6px;">Buat Akun Baru</h2>
            <p style="color: var(--text-muted); font-size: 0.92rem; margin-bottom: 22px;">
                Daftar gratis sebagai peserta atau penyelenggara event.
            </p>

            <%
                String err = request.getParameter("err");
                if ("exists".equals(err)) {
            %>
                <div class="alert alert-danger">Email sudah terdaftar. Gunakan email lain atau langsung login.</div>
            <% } %>

            <form method="post" action="AuthServlet?action=register">
                <div class="form-group">
                    <label for="nama">Nama Lengkap / Organisasi</label>
                    <input type="text" id="nama" name="nama" class="form-control" placeholder="Nama lengkap kamu" required>
                </div>
                <div class="form-group">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="contoh@email.com" required>
                </div>
                <div class="form-group">
                    <label for="role">Daftar Sebagai</label>
                    <select id="role" name="role" class="form-control">
                        <option value="user">Peserta (Beli & Pesan Tiket)</option>
                        <option value="organizer">Penyelenggara (Buat & Kelola Event)</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="password-wrap">
                        <input type="password" id="password" name="password" class="form-control" placeholder="Minimal 6 karakter" minlength="6" style="padding-right: 64px;" required>
                        <button type="button" class="password-toggle" onclick="togglePassword('password', this)">Lihat</button>
                    </div>
                </div>
                <button type="submit" class="btn btn-primary btn-block btn-lg" style="margin-top: 8px;">Daftar Sekarang</button>
            </form>

            <p style="text-align: center; font-size: 0.88rem; color: var(--text-muted); margin-top: 18px;">
                Sudah punya akun? <a href="login.jsp" style="color: var(--primary); font-weight: 600; text-decoration: none;">Masuk di sini</a>
            </p>
        </div>
    </div>

    <script src="assets/script.js"></script>
</body>
</html>