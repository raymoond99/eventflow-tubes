<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Masuk — EventFlow</title>
    <link rel="stylesheet" href="assets/style.css?v=3">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container auth-wrapper">
        <div class="form-card" id="loginCard">
            <h2 style="font-size: 1.5rem; font-weight: 800; margin-bottom: 6px;">Selamat Datang Kembali</h2>
            <p style="color: var(--text-muted); font-size: 0.92rem; margin-bottom: 22px;">
                Masuk untuk memesan tiket atau mengelola event kamu.
            </p>

            <%
                String err = request.getParameter("err");
                String msg = request.getParameter("msg");
                if ("invalid".equals(err)) {
            %>
                <div class="alert alert-danger">Email atau password salah.</div>
            <% } else if ("unauthorized".equals(err)) { %>
                <div class="alert alert-danger">Akses ditolak. Khusus halaman admin.</div>
            <% } else if ("login_required".equals(err)) { %>
                <div class="alert alert-danger">Silakan login terlebih dahulu untuk memesan tiket.</div>
            <% } else if ("db".equals(err)) { %>
                <div class="alert alert-danger">Koneksi database gagal. Cek MySQL di XAMPP.</div>
            <% } else if ("registered".equals(msg)) { %>
                <div class="alert alert-success">Akun berhasil dibuat! Silakan login.</div>
            <% } else if ("logout".equals(msg)) { %>
                <div class="alert alert-success">Kamu berhasil logout.</div>
            <% } %>

            <form id="loginForm" method="post" action="AuthServlet?action=login" novalidate>
                <div class="form-group">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="contoh@email.com">
                    <div id="emailError" class="field-error">Email tidak boleh kosong!</div>
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="password-wrap">
                        <input type="password" id="password" name="password" class="form-control" placeholder="Masukkan password" style="padding-right: 64px;">
                        <button type="button" class="password-toggle" onclick="togglePassword('password', this)">Lihat</button>
                    </div>
                    <div id="passwordError" class="field-error">Sandi tidak boleh kosong!</div>
                </div>
                <button type="submit" class="btn btn-primary btn-block btn-lg" style="margin-top: 8px;">Masuk</button>
            </form>

            <p style="text-align: center; font-size: 0.88rem; color: var(--text-muted); margin-top: 18px;">
                Belum punya akun? <a href="register.jsp" style="color: var(--primary); font-weight: 600; text-decoration: none;">Daftar sekarang</a>
            </p>
            <div style="margin-top: 18px; padding: 12px; background: var(--bg-deep); border: 1px solid var(--border); border-radius: 10px; font-size: 0.8rem; color: var(--text-muted);">
                <strong>Akun Demo:</strong><br>
                Admin: <code>admin@event.com</code> / <code>admin123</code><br>
                User: <code>budi@mail.com</code> / <code>user123</code>
            </div>
        </div>
    </div>

    <script src="assets/script.js"></script>
    <script>
        const loginForm = document.getElementById('loginForm');
        const emailInput = document.getElementById('email');
        const passwordInput = document.getElementById('password');
        const emailError = document.getElementById('emailError');
        const passwordError = document.getElementById('passwordError');

        function triggerShake(input, errorEl, message) {
            errorEl.textContent = message;
            errorEl.classList.add('show');
            input.classList.add('is-invalid');
            input.classList.remove('shake');
            void input.offsetWidth; // reset animasi biar bisa goyang lagi
            input.classList.add('shake');
        }

        function clearError(input, errorEl) {
            input.classList.remove('is-invalid', 'shake');
            errorEl.classList.remove('show');
        }

        emailInput.addEventListener('input', () => clearError(emailInput, emailError));
        passwordInput.addEventListener('input', () => clearError(passwordInput, passwordError));

        loginForm.addEventListener('submit', (e) => {
            let valid = true;

            if (emailInput.value.trim() === '') {
                triggerShake(emailInput, emailError, 'Email tidak boleh kosong!');
                valid = false;
            }

            if (passwordInput.value.trim() === '') {
                triggerShake(passwordInput, passwordError, 'Sandi tidak boleh kosong!');
                valid = false;
            }

            if (!valid) {
                e.preventDefault();
                if (passwordInput.value.trim() === '') {
                    passwordInput.focus();
                } else {
                    emailInput.focus();
                }
            }
        });
    </script>
</body>
</html>