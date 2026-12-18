'use strict';

var root      = document.getElementById('root');
var timerText = document.getElementById('timer-text');
var groupName = document.getElementById('group-name');
var barFill   = document.getElementById('bar-fill');

var state = {
    active:    false,
    duration:  0,
    startTime: 0,
    interval:  null,
};

function formatTime(secs) {
    var s = Math.max(0, Math.ceil(secs));
    var m = Math.floor(s / 60);
    var r = s % 60;
    return (m < 10 ? '0' + m : m) + ':' + (r < 10 ? '0' + r : r);
}

function tick() {
    var elapsed   = (Date.now() - state.startTime) / 1000;
    var remaining = state.duration - elapsed;
    var progress  = Math.min(1, elapsed / state.duration);

    timerText.textContent = formatTime(remaining);
    barFill.style.width   = (progress * 100).toFixed(1) + '%';

    if (remaining <= 0) {
        timerText.textContent = '00:00';
        barFill.style.width   = '100%';
    }
}

function startDomination(name, duration) {
    state.active    = true;
    state.duration  = duration;
    state.startTime = Date.now();

    groupName.textContent = (name || 'FACÇÃO').toUpperCase();
    timerText.textContent = formatTime(duration);
    barFill.style.width   = '0%';

    root.classList.add('visible');

    if (state.interval) clearInterval(state.interval);
    state.interval = setInterval(tick, 200);
}

function stopDomination() {
    state.active = false;
    if (state.interval) {
        clearInterval(state.interval);
        state.interval = null;
    }
    root.classList.remove('visible');
    timerText.textContent = '10:00';
    barFill.style.width   = '0%';
}

window.addEventListener('message', function (event) {
    var data = event.data;
    if (!data || !data.action) return;

    if (data.action === 'start') {
        startDomination(data.groupName, data.duration);
    } else if (data.action === 'cancel' || data.action === 'complete') {
        stopDomination();
    }
});
