// NUI API communication layer
const API = {
    post(event, data = {}) {
        const resourceName = (typeof window.GetParentResourceName === 'function' ? window.GetParentResourceName() : null) || 'ImperiumAnticheat';
        const url = `https://${resourceName}/${event}`;
        console.log('[API] POST', event, 'to', url);
        return fetch(url, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        }).catch(err => {
            console.error('[API] Fetch error:', event, err);
            throw err;
        });
    },

    closePanel() { this.post('closePanel'); },
    getDashboard() { this.post('getDashboard'); },
    getPlayers() { this.post('getPlayers'); },
    getPenalties(page) { this.post('getPenalties', { page }); },
    getBans() { this.post('getBans'); },
    getWhitelist() { this.post('getWhitelist'); },
    kickPlayer(targetId, reason) { this.post('kickPlayer', { targetId, reason }); },
    banPlayer(targetId, reason, duration) { this.post('banPlayer', { targetId, reason, duration }); },
    unbanPlayer(banId) { this.post('unbanPlayer', { banId }); },
    addWhitelist(identifier, module) { this.post('addWhitelist', { identifier, module }); },
    removeWhitelist(identifier, module) { this.post('removeWhitelist', { identifier, module }); }
};
