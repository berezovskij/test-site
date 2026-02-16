/**
 * Time Display Script
 * Updates the current time display in HH:MM:SS format
 */

function updateTime() {
    const now = new Date();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    const seconds = String(now.getSeconds()).padStart(2, '0');

    const timeString = `${hours}:${minutes}:${seconds}`;

    const timeElement = document.getElementById('current-time');
    if (timeElement) {
        timeElement.textContent = timeString;
    }
}

// Update time immediately when script loads
updateTime();

// Update time every second
setInterval(updateTime, 1000);

// Update time when page becomes visible again (for better UX)
document.addEventListener('visibilitychange', function() {
    if (!document.hidden) {
        updateTime();
    }
});