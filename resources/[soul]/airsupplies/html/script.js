let itemCount = 0;

const app = document.getElementById('app');
const locationTypeEl = document.getElementById('location-type');
const coordsGroup = document.getElementById('coords-group');
const coordInput = document.getElementById('coord-input');
const itemsList = document.getElementById('items-list');

function parseCoords(raw) {
    const clean = raw.replace(/vec[34]\s*\(/i, '').replace(/\)/g, '');
    const parts = clean.split(',').map(s => parseFloat(s.trim()));
    if (parts.length < 3 || parts.some(isNaN)) return null;
    return { x: parts[0], y: parts[1], z: parts[2] };
}

locationTypeEl.addEventListener('change', function () {
    coordsGroup.classList.toggle('hidden', this.value !== 'custom');
});

window.addEventListener('message', function (event) {
    const data = event.data;
    if (data.action === 'openMegaDrop') {
        itemsList.innerHTML = '';
        itemCount = 0;
        locationTypeEl.value = 'current';
        coordsGroup.classList.add('hidden');
        coordInput.value = '';
        addItemRow();
        app.classList.remove('hidden');
    } else if (data.action === 'closeMegaDrop') {
        app.classList.add('hidden');
    }
});

function addItemRow() {
    itemCount++;
    const id = 'item-' + itemCount;
    const row = document.createElement('div');
    row.className = 'item-row';
    row.id = id;

    const nameWrap = document.createElement('div');
    nameWrap.className = 'item-name';
    const nameInput = document.createElement('input');
    nameInput.type = 'text';
    nameInput.placeholder = 'Spawn do Item';
    nameWrap.appendChild(nameInput);

    const amtWrap = document.createElement('div');
    amtWrap.className = 'item-amount';
    const amtInput = document.createElement('input');
    amtInput.type = 'number';
    amtInput.placeholder = 'Qtd';
    amtInput.min = '1';
    amtInput.value = '1';
    amtWrap.appendChild(amtInput);

    const removeBtn = document.createElement('button');
    removeBtn.className = 'remove-btn';
    removeBtn.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" /></svg>';
    removeBtn.addEventListener('click', function () { row.remove(); });

    row.appendChild(nameWrap);
    row.appendChild(amtWrap);
    row.appendChild(removeBtn);
    itemsList.appendChild(row);
}

document.getElementById('add-item-btn').addEventListener('click', addItemRow);

document.getElementById('cancel-btn').addEventListener('click', function () {
    app.classList.add('hidden');
    fetch('https://airsupplies/closeMegaDrop', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
});

document.getElementById('launch-btn').addEventListener('click', function () {
    const locationType = locationTypeEl.value;
    const items = [];

    document.querySelectorAll('#items-list .item-row').forEach(function (row) {
        const name = row.querySelector('.item-name input').value.trim();
        const amount = parseInt(row.querySelector('.item-amount input').value);
        if (name && amount > 0) {
            items.push({ item: name, amount: amount });
        }
    });

    if (items.length === 0) return;

    const payload = { locationType: locationType, items: items };

    if (locationType === 'custom') {
        const coords = parseCoords(coordInput.value);
        if (!coords) return;
        payload.x = coords.x;
        payload.y = coords.y;
        payload.z = coords.z;
    }

    fetch('https://airsupplies/launchMegaDrop', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
    });

    app.classList.add('hidden');
});

document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && !app.classList.contains('hidden')) {
        app.classList.add('hidden');
        fetch('https://airsupplies/closeMegaDrop', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
    }
});
