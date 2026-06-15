// Main App - Router, NUI listener, utilities
let panelData = {};
let modalCallback = null;

// NUI Message Listener
window.addEventListener('message', (event) => {
    const msg = event.data;
    switch (msg.action) {
        case 'open':
            panelData = msg.data || {};
            document.getElementById('app').classList.remove('hidden');
            document.getElementById('admin-name').textContent = panelData.playerName || 'Admin';
            refreshDashboard();
            break;
        case 'close':
            document.getElementById('app').classList.add('hidden');
            break;
        case 'updateDashboard':
            renderDashboard(msg.data);
            break;
        case 'updatePlayers':
            renderPlayers(msg.data);
            break;
        case 'updatePenalties':
            renderPenalties(msg.data);
            break;
        case 'updateBans':
            renderBans(msg.data);
            break;
        case 'updateWhitelist':
            renderWhitelist(msg.data);
            break;
        case 'notification':
            showToast(msg.message, msg.type);
            break;
    }
});

// Navigation
document.querySelectorAll('.nav-item').forEach(item => {
    item.addEventListener('click', () => {
        const page = item.dataset.page;
        navigateTo(page);
    });
});

function navigateTo(page) {
    // Update nav
    document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
    document.querySelector(`.nav-item[data-page="${page}"]`).classList.add('active');

    // Update pages
    document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
    document.getElementById('page-' + page).classList.add('active');

    // Load data
    switch (page) {
        case 'dashboard': refreshDashboard(); break;
        case 'players': refreshPlayers(); break;
        case 'penalties': refreshPenalties(); break;
        case 'bans': refreshBans(); break;
        case 'whitelist': API.getWhitelist(); break;
    }
}

// Modal
function openModal(title, bodyHtml, onConfirm) {
    document.getElementById('modal-title').textContent = title;
    document.getElementById('modal-body').innerHTML = bodyHtml;
    document.getElementById('modal-overlay').classList.remove('hidden');
    modalCallback = onConfirm;
}

function closeModal() {
    document.getElementById('modal-overlay').classList.add('hidden');
    modalCallback = null;
}

function confirmModal() {
    if (modalCallback) modalCallback();
}

// Toast
let toastTimeout = null;
function showToast(message, type) {
    const toast = document.getElementById('toast');
    toast.textContent = message;
    toast.className = 'toast ' + (type || 'info');
    if (toastTimeout) clearTimeout(toastTimeout);
    toastTimeout = setTimeout(() => {
        toast.classList.add('hidden');
    }, 3000);
}

// Utilities
function escapeHtml(str) {
    if (!str) return '';
    const div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
}

// ESC key to close
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        if (!document.getElementById('modal-overlay').classList.contains('hidden')) {
            closeModal();
        } else {
            API.closePanel();
        }
    }
});

// Search filter for penalties
const penaltySearch = document.getElementById('penalty-search');
if (penaltySearch) {
    penaltySearch.addEventListener('input', (e) => {
        const query = e.target.value.toLowerCase();
        const rows = document.querySelectorAll('#penalties-tbody tr');
        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            row.style.display = text.includes(query) ? '' : 'none';
        });
    });
}
