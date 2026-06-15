// Penalties logic
let currentPage = 1;

function refreshPenalties() {
    API.getPenalties(currentPage);
}

function changePage(delta) {
    currentPage = Math.max(1, currentPage + delta);
    document.getElementById('page-info').textContent = 'Página ' + currentPage;
    refreshPenalties();
}

function renderPenalties(data) {
    const tbody = document.getElementById('penalties-tbody');
    const rows = data.rows || [];

    if (!rows.length) {
        tbody.innerHTML = '<tr><td colspan="6" class="empty-state"><p>Nenhuma penalidade encontrada.</p></td></tr>';
        return;
    }

    let html = '';
    for (const p of rows) {
        const date = p.timestamp ? new Date(p.timestamp).toLocaleString('pt-BR') : '-';
        const severityClass = 'badge-' + (p.severity || 'medium');
        const actionClass = p.action_taken === 'kick' ? 'badge-kick' : p.action_taken === 'warn' ? 'badge-warn' : 'badge-ban';

        html += `
            <tr class="animate-fade">
                <td style="font-size:11px;color:var(--text-muted)">${date}</td>
                <td>${escapeHtml(p.player_name || '?')}</td>
                <td style="font-size:12px">${p.violation_type || '-'}</td>
                <td>${escapeHtml(p.reason || '-')}</td>
                <td><span class="badge ${severityClass}">${(p.severity || 'medium').toUpperCase()}</span></td>
                <td><span class="badge ${actionClass}">${(p.action_taken || 'kick').toUpperCase()}</span></td>
            </tr>`;
    }
    tbody.innerHTML = html;
}

// Bans logic
function refreshBans() {
    API.getBans();
}

function renderBans(bans) {
    const tbody = document.getElementById('bans-tbody');
    if (!bans || !bans.length) {
        tbody.innerHTML = '<tr><td colspan="7" class="empty-state"><p>Nenhum ban registrado.</p></td></tr>';
        return;
    }

    let html = '';
    for (const b of bans) {
        const date = b.banned_at ? new Date(b.banned_at).toLocaleString('pt-BR') : '-';
        const expires = b.expires_at ? new Date(b.expires_at).toLocaleString('pt-BR') : 'Permanente';
        const isActive = b.is_active === 1;
        const statusClass = isActive ? 'badge-active' : (b.unbanned_by ? 'badge-revoked' : 'badge-expired');
        const statusText = isActive ? 'ATIVO' : (b.unbanned_by ? 'REVOGADO' : 'EXPIRADO');

        html += `
            <tr class="animate-fade">
                <td>${escapeHtml(b.player_name || '?')}</td>
                <td>${escapeHtml(b.reason || '-')}</td>
                <td>${escapeHtml(b.banned_by || 'SYSTEM')}</td>
                <td style="font-size:11px">${date}</td>
                <td style="font-size:11px">${expires}</td>
                <td><span class="badge ${statusClass}">${statusText}</span></td>
                <td>
                    ${isActive ? `<button class="btn btn-sm" data-action="unban" data-id="${b.id}">Revogar</button>` : '-'}
                </td>
            </tr>`;
    }
    tbody.innerHTML = html;
}

function promptUnban(banId) {
    openModal('Revogar Ban', '<p>Tem certeza que deseja revogar este ban?</p>', () => {
        API.unbanPlayer(banId);
        closeModal();
        showToast('Ban revogado.', 'success');
        setTimeout(refreshBans, 1000);
    });
}

// Whitelist
function showAddWhitelist() {
    document.getElementById('add-whitelist-form').classList.remove('hidden');
}

function hideAddWhitelist() {
    document.getElementById('add-whitelist-form').classList.add('hidden');
}

function addWhitelist() {
    const identifier = document.getElementById('wl-identifier').value;
    const module = document.getElementById('wl-module').value;
    if (!identifier) { showToast('Informe o identificador.', 'error'); return; }
    API.addWhitelist(identifier, module);
    hideAddWhitelist();
    document.getElementById('wl-identifier').value = '';
    showToast('Whitelist adicionada.', 'success');
    setTimeout(() => API.getWhitelist(), 500);
}

function renderWhitelist(rows) {
    const tbody = document.getElementById('whitelist-tbody');
    if (!rows || !rows.length) {
        tbody.innerHTML = '<tr><td colspan="6" class="empty-state"><p>Nenhuma whitelist registrada.</p></td></tr>';
        return;
    }

    let html = '';
    for (const w of rows) {
        const date = w.added_at ? new Date(w.added_at).toLocaleString('pt-BR') : '-';
        const expires = w.expires_at ? new Date(w.expires_at).toLocaleString('pt-BR') : 'Sem expiração';

        html += `
            <tr class="animate-fade">
                <td style="font-size:12px">${escapeHtml(w.identifier)}</td>
                <td>${w.module}</td>
                <td>${escapeHtml(w.added_by || 'ADMIN')}</td>
                <td style="font-size:11px">${date}</td>
                <td style="font-size:11px">${expires}</td>
                <td>
                    <button class="btn btn-sm" style="color:var(--accent)" data-action="remove-wl" data-identifier="${escapeHtml(w.identifier)}" data-module="${escapeHtml(w.module)}">Remover</button>
                </td>
            </tr>`;
    }
    tbody.innerHTML = html;
}

function removeWl(identifier, module) {
    API.removeWhitelist(identifier, module);
    showToast('Whitelist removida.', 'success');
    setTimeout(() => API.getWhitelist(), 500);
}
