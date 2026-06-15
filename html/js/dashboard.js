// Dashboard logic
function refreshDashboard() {
    API.getDashboard();
}

function renderDashboard(data) {
    if (!data) return;

    const stats = data.stats || {};
    document.getElementById('stat-total').textContent = stats.total || 0;
    document.getElementById('stat-today').textContent = stats.today || 0;
    document.getElementById('stat-week').textContent = stats.week || 0;
    document.getElementById('stat-online').textContent = data.onlineCount || 0;

    renderViolationsChart(data.byType || []);
}

function renderViolationsChart(byType) {
    const container = document.getElementById('violations-chart');
    if (!byType.length) {
        container.innerHTML = '<div class="empty-state"><p>Sem dados de violações nos últimos 30 dias.</p></div>';
        return;
    }

    const maxCount = Math.max(...byType.map(v => v.count));
    let html = '';

    const typeLabels = {
        'afk_detected': 'AFK',
        'speed_hack': 'Speed Hack',
        'resource_injection': 'Injeção de Resource',
        'network_disconnect': 'Desconexão de Rede',
        'fx_spam': 'FX Spam',
        'explosion_spam': 'Spam de Explosões',
        'client_detection': 'Detecção Client',
        'admin_kick': 'Kick Admin',
        'unknown': 'Outros'
    };

    for (const item of byType) {
        const pct = maxCount > 0 ? (item.count / maxCount) * 100 : 0;
        const label = typeLabels[item.violation_type] || item.violation_type;
        html += `
            <div class="chart-bar-row animate-fade">
                <span class="chart-bar-label">${label}</span>
                <div class="chart-bar-track">
                    <div class="chart-bar-fill" style="width: ${pct}%">${item.count}</div>
                </div>
            </div>`;
    }

    container.innerHTML = html;
}
