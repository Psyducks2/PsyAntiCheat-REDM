// Players logic
function refreshPlayers() {
    API.getPlayers();
}

function renderPlayers(players) {
    const tbody = document.getElementById('players-tbody');
    if (!players || !players.length) {
        tbody.innerHTML = '<tr><td colspan="5" class="empty-state"><p>Nenhum jogador online.</p></td></tr>';
        return;
    }

    let html = '';
    for (const p of players) {
        html += `
            <tr class="animate-fade">
                <td>${p.id}</td>
                <td>${escapeHtml(p.name)}</td>
                <td style="font-size:11px;color:var(--text-muted)">${p.steam || 'N/A'}</td>
                <td>${p.ping || '-'}ms</td>
                <td>
                    <button class="btn btn-sm" data-action="kick" data-id="${p.id}" data-name="${escapeHtml(p.name)}">Kick</button>
                    <button class="btn btn-sm" style="color:var(--accent)" data-action="ban" data-id="${p.id}" data-name="${escapeHtml(p.name)}">Ban</button>
                </td>
            </tr>`;
    }
    tbody.innerHTML = html;
}

function promptKick(targetId, name) {
    openModal('Expulsar Jogador', `
        <p>Tem certeza que deseja expulsar <strong>${name}</strong>?</p>
        <input type="text" class="input" id="kick-reason" placeholder="Motivo do kick...">
    `, () => {
        const reason = document.getElementById('kick-reason').value || 'Kick administrativo';
        API.kickPlayer(targetId, reason);
        closeModal();
        showToast('Jogador expulso.', 'success');
        setTimeout(refreshPlayers, 1000);
    });
}

function promptBan(targetId, name) {
    openModal('Banir Jogador', `
        <p>Banir <strong>${name}</strong></p>
        <input type="text" class="input" id="ban-reason" placeholder="Motivo do ban...">
        <select class="input" id="ban-duration">
            <option value="0">Permanente</option>
            <option value="3600">1 hora</option>
            <option value="86400">24 horas</option>
            <option value="259200">3 dias</option>
            <option value="604800">7 dias</option>
            <option value="2592000">30 dias</option>
        </select>
    `, () => {
        const reason = document.getElementById('ban-reason').value || 'Ban administrativo';
        const duration = parseInt(document.getElementById('ban-duration').value);
        API.banPlayer(targetId, reason, duration);
        closeModal();
        showToast('Jogador banido.', 'success');
        setTimeout(refreshPlayers, 1000);
    });
}
