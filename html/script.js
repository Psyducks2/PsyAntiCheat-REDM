// Communication with FiveM
const isProduction = window.GetParentResourceName !== undefined;

function PostMessage(action, data) {
    if (isProduction) {
        const resourceName = GetParentResourceName() || 'PsyAntiCheat-REDM';
        fetch(`https://${resourceName}/${action}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });
    }
}

// Show loading check on player join
window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === 'showLoadingCheck') {
        showLoadingCheck(data.penaltyCount, data.lastPenalty);
    } else if (data.action === 'showPenaltyNotice') {
        showPenaltyNotice(data.reason);
    } else if (data.action === 'showAdminAlert') {
        showAdminAlert(data.playerName, data.penaltyCount);
    } else if (data.action === 'hideLoadingCheck') {
        hideLoadingCheck();
    }
});

function showLoadingCheck(penaltyCount, lastPenalty) {
    const element = document.getElementById('loading-check');
    if (!element) return;

    element.classList.remove('hidden');

    // Simulate 4 seconds of scanning
    const startTime = Date.now();
    const totalDuration = 4000; // 4 seconds

    const progressInterval = setInterval(() => {
        const elapsed = Date.now() - startTime;
        const progress = Math.min((elapsed / totalDuration) * 100, 100);

        const progressBar = document.getElementById('progress-bar');
        if (progressBar) {
            progressBar.style.width = progress + '%';
        }

        // Update status messages
        const progressText = document.getElementById('progress-text');
        if (progressText) {
            if (progress < 30) {
                progressText.textContent = 'Escaneando...';
            } else if (progress < 60) {
                progressText.textContent = 'Validando dados...';
            } else if (progress < 85) {
                progressText.textContent = 'Verificando histórico...';
            } else {
                progressText.textContent = 'Finalizando...';
            }
        }

        if (progress >= 100) {
            clearInterval(progressInterval);
        }
    }, 50);

    // Show penalty warning if has penalties
    if (penaltyCount > 0) {
        const warningDiv = document.getElementById('penalty-warning');
        if (warningDiv) {
            warningDiv.classList.remove('hidden');
            document.getElementById('penalty-count').textContent = penaltyCount;

            if (lastPenalty) {
                const daysAgo = calculateDaysAgo(lastPenalty);
                document.getElementById('days-ago').textContent = daysAgo;
            }
        }
    }

    // Auto hide after 4 seconds
    setTimeout(() => {
        hideLoadingCheck();
        clearInterval(progressInterval);
    }, totalDuration);
}

function hideLoadingCheck() {
    const element = document.getElementById('loading-check');
    if (element) {
        element.classList.add('hidden');
    }
}

function showPenaltyNotice(reason) {
    const element = document.getElementById('penalty-notice');
    if (!element) return;

    document.getElementById('notice-message').textContent = reason || 'Você recebeu uma violação no servidor.';
    element.classList.remove('hidden');

    // Auto hide after 8 seconds or on click
    setTimeout(() => {
        element.classList.add('hidden');
    }, 8000);
}

function acknowledgeNotice() {
    document.getElementById('penalty-notice').classList.add('hidden');
    PostMessage('noticeAcknowledged', {});
}

function showAdminAlert(playerName, penaltyCount) {
    const element = document.getElementById('admin-alert');
    if (!element) return;

    document.getElementById('alert-title').textContent = 'Alerta Anticheat';
    document.getElementById('alert-text').textContent = `${playerName} conectou com histórico de ${penaltyCount} violação(ões).`;

    const details = document.getElementById('alert-details');
    details.innerHTML = `
        <p><strong>Player:</strong> ${playerName}</p>
        <p><strong>Penalidades:</strong> ${penaltyCount}</p>
        <p><strong>Ação:</strong> Verificação recomendada</p>
    `;

    element.classList.remove('hidden');

    // Auto hide after 10 seconds
    setTimeout(() => {
        closeAlert();
    }, 10000);
}

function closeAlert() {
    document.getElementById('admin-alert').classList.add('hidden');
}

function calculateDaysAgo(lastPenaltyDateString) {
    if (!lastPenaltyDateString) return 'Desconhecido';

    try {
        const lastDate = new Date(lastPenaltyDateString);
        const now = new Date();
        const diff = now - lastDate;
        const days = Math.floor(diff / (1000 * 60 * 60 * 24));

        if (days === 0) return 'Hoje';
        if (days === 1) return '1 dia';
        return `${days} dias`;
    } catch (e) {
        return 'Desconhecido';
    }
}

// Listen for Escape key to close alerts
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        document.getElementById('loading-check').classList.add('hidden');
        document.getElementById('penalty-notice').classList.add('hidden');
    }
});
