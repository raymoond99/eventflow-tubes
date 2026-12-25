// Toast notification
function showToast(message, type = 'success') {
    let container = document.getElementById('toast-container');
    if (!container) {
        container = document.createElement('div');
        container.id = 'toast-container';
        document.body.appendChild(container);
    }
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.textContent = message;
    container.appendChild(toast);
    setTimeout(() => {
        toast.style.opacity = '0';
        toast.style.transform = 'translateX(30px)';
        toast.style.transition = 'all 0.25s ease';
        setTimeout(() => toast.remove(), 260);
    }, 3200);
}

// Modal konfirmasi custom (pengganti confirm())
let pendingConfirmUrl = null;
function openConfirmModal(url, title, message) {
    let overlay = document.getElementById('customConfirmModal');
    if (!overlay) {
        overlay = document.createElement('div');
        overlay.id = 'customConfirmModal';
        overlay.className = 'modal-overlay';
        overlay.innerHTML = `
            <div class="modal-box">
                <h3 id="modalTitle">Konfirmasi</h3>
                <p id="modalMessage"></p>
                <div class="modal-actions">
                    <button type="button" class="btn btn-secondary btn-sm" id="modalCancelBtn">Batal</button>
                    <button type="button" class="btn btn-danger btn-sm" id="modalOkBtn">Ya, Lanjutkan</button>
                </div>
            </div>
        `;
        document.body.appendChild(overlay);
        overlay.querySelector('#modalCancelBtn').addEventListener('click', () => overlay.classList.remove('show'));
        overlay.querySelector('#modalOkBtn').addEventListener('click', () => {
            if (pendingConfirmUrl) window.location.href = pendingConfirmUrl;
        });
        overlay.addEventListener('click', (e) => {
            if (e.target === overlay) overlay.classList.remove('show');
        });
    }
    pendingConfirmUrl = url;
    overlay.querySelector('#modalTitle').textContent = title;
    overlay.querySelector('#modalMessage').textContent = message;
    overlay.classList.add('show');
}

function confirmDelete(url, namaEvent) {
    openConfirmModal(url, 'Hapus Event', `Yakin ingin menghapus event "${namaEvent}"? Tindakan ini tidak bisa dibatalkan.`);
}

function confirmCancelTicket(url, namaEvent) {
    openConfirmModal(url, 'Batalkan Tiket', `Yakin ingin membatalkan tiket "${namaEvent}"? Kuota event akan dikembalikan.`);
}

// Toggle show/hide password
function togglePassword(inputId, btn) {
    const input = document.getElementById(inputId);
    if (!input) return;
    const isPass = input.type === 'password';
    input.type = isPass ? 'text' : 'password';
    btn.textContent = isPass ? 'Tutup' : 'Lihat';
}

// Reset filter event
function resetFilter() {
    const s = document.getElementById('searchEvent');
    const c = document.getElementById('filterKategori');
    if (s) s.value = '';
    if (c) c.value = '';
    if (s) s.dispatchEvent(new Event('input'));
}

document.addEventListener('DOMContentLoaded', () => {
    const searchInput = document.getElementById('searchEvent');
    const categorySelect = document.getElementById('filterKategori');
    const cards = document.querySelectorAll('.event-card');
    const countEl = document.getElementById('eventCount');
    const emptyEl = document.getElementById('emptyState');

    function filterEvents() {
        const keyword = searchInput ? searchInput.value.toLowerCase().trim() : '';
        const category = categorySelect ? categorySelect.value.toLowerCase() : '';
        let visible = 0;

        cards.forEach(card => {
            const title = (card.dataset.title || '').toLowerCase();
            const cat = (card.dataset.category || '').toLowerCase();
            const show = title.includes(keyword) && (category === '' || cat === category);
            card.style.display = show ? 'flex' : 'none';
            if (show) visible++;
        });

        if (countEl) countEl.textContent = `Menampilkan ${visible} event`;
        if (emptyEl) emptyEl.style.display = visible === 0 && cards.length > 0 ? 'block' : 'none';
    }

    if (searchInput) searchInput.addEventListener('input', filterEvents);
    if (categorySelect) categorySelect.addEventListener('change', filterEvents);
    if (cards.length > 0) filterEvents();

    // Auto-show toast dari query string ?msg= / ?err=
    const params = new URLSearchParams(window.location.search);
    const toastMap = {
        added: ['Event baru berhasil ditambahkan!', 'success'],
        updated: ['Data event berhasil diperbarui!', 'success'],
        deleted: ['Event berhasil dihapus.', 'success'],
        booked: ['Tiket berhasil dipesan! Cek di E-Ticket.', 'success'],
        cancelled: ['Tiket dibatalkan & kuota dikembalikan.', 'success'],
        registered: ['Akun berhasil dibuat! Silakan login.', 'success'],
        logout: ['Kamu berhasil logout.', 'success']
    };
    const msg = params.get('msg');
    if (msg && toastMap[msg]) showToast(toastMap[msg][0], toastMap[msg][1]);

    // Live preview banner di form_event.jsp
    const bannerInput = document.getElementById('banner_url');
    const bannerPreview = document.getElementById('bannerPreview');
    if (bannerInput && bannerPreview) {
        const updatePreview = () => {
            const url = bannerInput.value.trim();
            if (url) {
                bannerPreview.src = url;
                bannerPreview.style.display = 'block';
            } else {
                bannerPreview.style.display = 'none';
            }
        };
        bannerInput.addEventListener('input', updatePreview);
        updatePreview();
    }
});