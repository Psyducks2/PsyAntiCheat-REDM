// Bans JS (separate file for module organization)
// Main bans logic is in penalties.js alongside whitelist
// This file contains additional ban-specific utilities

function formatBanDuration(seconds) {
    if (!seconds || seconds <= 0) return 'Permanente';
    const hours = Math.floor(seconds / 3600);
    if (hours < 24) return hours + 'h';
    const days = Math.floor(hours / 24);
    if (days < 30) return days + 'd';
    return Math.floor(days / 30) + ' meses';
}
