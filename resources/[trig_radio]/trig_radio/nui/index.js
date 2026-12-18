let frequencies = [];
let selectedAnimation = "anim@male@holding_radio";
let isMuted = false;
let currentVolume = 100;
let animations = [];

let freqList, animList, freqInput, volumeSlider, volumeValue;
let volumeIconOn, volumeIconOff;
let btnClose, btnAddFreq, btnMute, serverName, radioContainer;

var isMockMode = window.location.hostname !== 'trig_radio' && !window.invokeNative;

function nuiCallback(name, data) {
    if (isMockMode) return Promise.resolve({ json: function() { return Promise.resolve(null); } });
    return fetch('https://trig_radio/' + name, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data || {})
    });
}

function renderFrequencies() {
    freqList.innerHTML = '';
    frequencies.forEach(function(freq, i) {
        var item = document.createElement('div');
        item.className = 'freq-item' + (i === 0 ? ' active' : '');
        item.style.animationDelay = (i * 0.03) + 's';

        var dot = document.createElement('div');
        dot.className = 'freq-dot';

        var info = document.createElement('div');
        info.className = 'freq-info';

        var nameEl = document.createElement('div');
        nameEl.className = 'freq-name';
        nameEl.textContent = freq + ' MHz';

        info.appendChild(nameEl);

        var countBadge = null;

        var disconnectBtn = document.createElement('div');
        disconnectBtn.className = 'freq-disconnect';
        disconnectBtn.innerHTML = '<svg width="10" height="10" viewBox="0 0 10 10" fill="none"><path d="M1 1L9 9M9 1L1 9" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/></svg>';

        disconnectBtn.addEventListener('click', function(e) {
            e.stopPropagation();
            frequencies.splice(i, 1);
            nuiCallback('atualizeFrequencys', { frequencys: frequencies, direction: null });
            renderFrequencies();
        });

        item.addEventListener('click', function() {
            var removed = frequencies.splice(i, 1);
            frequencies.unshift(removed[0]);
            nuiCallback('atualizeFrequencys', { frequencys: frequencies, direction: null });
            renderFrequencies();
        });

        item.appendChild(dot);
        item.appendChild(info);
        item.appendChild(disconnectBtn);
        freqList.appendChild(item);
    });
}

function renderAnimations() {
    animList.innerHTML = '';
    animations.forEach(function(anim, i) {
        var item = document.createElement('div');
        item.className = 'anim-item' + (anim.dict === selectedAnimation ? ' active' : '');
        item.style.animationDelay = (i * 0.03) + 's';

        var check = document.createElement('div');
        check.className = 'anim-check';

        var labelEl = document.createElement('span');
        labelEl.textContent = anim.name;

        item.appendChild(check);
        item.appendChild(labelEl);

        item.addEventListener('click', function() {
            selectedAnimation = anim.dict;
            nuiCallback('selectAnimation', { animation: anim.dict });
            renderAnimations();
        });

        animList.appendChild(item);
    });
}

function updateMuteUI() {
    if (volumeIconOn && volumeIconOff) {
        volumeIconOn.style.display = isMuted ? 'none' : 'block';
        volumeIconOff.style.display = isMuted ? 'block' : 'none';
    }
    if (btnMute) {
        btnMute.classList.toggle('muted', isMuted);
    }
}

function addFrequency() {
    var value = freqInput.value.trim();
    if (!value || parseInt(value) <= 0) return;
    var freq = parseInt(value);

    if (isMockMode) {
        frequencies.push(freq);
        renderFrequencies();
        freqInput.value = '';
        return;
    }

    nuiCallback('addFrequency', { frequency: freq }).then(function() {
        frequencies.push(freq);
        renderFrequencies();
        freqInput.value = '';
    }).catch(function() {});
}

document.addEventListener('DOMContentLoaded', function() {
    freqList = document.getElementById('freq-list');
    animList = document.getElementById('anim-list');
    freqInput = document.getElementById('freq-input');
    volumeSlider = document.getElementById('volume-slider');
    volumeValue = document.getElementById('volume-value');
    volumeIconOn = document.getElementById('volume-icon-on');
    volumeIconOff = document.getElementById('volume-icon-off');
    btnClose = document.getElementById('btn-close');
    btnAddFreq = document.getElementById('btn-add-freq');
    btnMute = document.getElementById('btn-mute');
    serverName = document.getElementById('server-name');
    radioContainer = document.getElementById('radio-container');

    btnClose.addEventListener('click', function() {
        nuiCallback('closeUI', {});
    });

    btnAddFreq.addEventListener('click', addFrequency);

    freqInput.addEventListener('keydown', function(e) {
        if (e.key === 'Enter') addFrequency();
    });

    volumeSlider.addEventListener('input', function() {
        var val = parseInt(volumeSlider.value);
        volumeValue.textContent = val + '%';
        currentVolume = val;
        nuiCallback('handleVolume', { volume: val });
    });

    btnMute.addEventListener('click', function() {
        isMuted = !isMuted;
        nuiCallback('muteSound', { mute: isMuted });
        updateMuteUI();
    });

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') nuiCallback('closeUI', {});
    });

    if (isMockMode) {
        radioContainer.style.display = 'flex';
        serverName.textContent = 'Rádio Tático';

        frequencies = [142, 155, 160];
        renderFrequencies();

        animations = [
            {name: "Padrão", dict: "anim@male@holding_radio"},
            {name: "Radio A", dict: "pazeee@radioa@animations"},
            {name: "Radio B", dict: "pazeee@radiob@animations"},
            {name: "Radio C", dict: "pazeee@radioc@animations"},
            {name: "Radio D", dict: "pazeee@radiod@animations"},
            {name: "Radio E", dict: "pazeee@radioe@animations"},
            {name: "Radio F", dict: "pazeee@radiof@animations"},
            {name: "Radio Q", dict: "radioflow@zacfreitas"},
            {name: "Radio R", dict: "radioflow2@zacfreitas"}
        ];
        selectedAnimation = "anim@male@holding_radio";
        renderAnimations();
    }
});

window.addEventListener('keydown', function(e) {
    var code = e.keyCode || e.which;
    if (code === 33 || e.key === 'PageUp') {
        e.preventDefault();
        e.stopPropagation();
        nuiCallback('atualizeFrequencys', { direction: 'up' });
    }
    if (code === 34 || e.key === 'PageDown') {
        e.preventDefault();
        e.stopPropagation();
        nuiCallback('atualizeFrequencys', { direction: 'down' });
    }
}, true);

window.addEventListener('message', function(event) {
    var data = event.data;
    if (!Array.isArray(data)) return;

    var action = data[0];

    if (action === 'handleUI') {
        var visible = data[1];
        var freqData = data[2];
        radioContainer.style.display = visible ? 'flex' : 'none';
        if (visible && Array.isArray(freqData)) {
            frequencies = freqData;
            renderFrequencies();
        }
    } else if (action === 'atualizeFrequency') {
        var freqData2 = data[1];
        if (Array.isArray(freqData2)) {
            frequencies = freqData2;
            renderFrequencies();
        }
    } else if (action === 'setServerName') {
        if (serverName) serverName.textContent = data[1] || '';
    } else if (action === 'resetCacheVolume') {
        var vol = data[1];
        if (typeof vol === 'number') {
            currentVolume = vol;
            if (volumeSlider) volumeSlider.value = vol;
            if (volumeValue) volumeValue.textContent = vol + '%';
        }
    } else if (action === 'updateTalkingList') {
        var talkers = data[1];
        var container = document.getElementById('talking-list');
        if (!container) return;
        container.innerHTML = '';
        if (!Array.isArray(talkers) || talkers.length === 0) return;
        talkers.forEach(function(t) {
            var item = document.createElement('div');
            item.className = 'talking-item';

            var dot = document.createElement('div');
            dot.className = 'talking-dot';

            var label = document.createElement('span');
            label.className = 'talking-label';
            label.textContent = t.label || '';

            item.appendChild(dot);
            item.appendChild(label);
            container.appendChild(item);
        });
    } else if (action === 'setAnimations') {
        var animData = data[1];
        var selectedDict = data[2];
        if (Array.isArray(animData)) {
            animations = animData;
            if (typeof selectedDict === 'string') selectedAnimation = selectedDict;
            renderAnimations();
        }
    }
});
