'use strict';

const hud       = document.getElementById('hud');
const rowStore  = document.getElementById('row-store');
const rowSit    = document.getElementById('row-sit');
const rowHold   = document.getElementById('row-hold');
const labelSit  = document.getElementById('label-sit');
const labelHold = document.getElementById('label-hold');

function applyState(data) {
    rowStore.classList.toggle('disabled', !data.canStore);

    rowSit.style.display = data.isChild ? '' : 'none';
    if (data.isChild) {
        if (data.amPassenger) {
            labelSit.textContent = 'Sair do Carrinho';
            rowSit.classList.remove('disabled');
        } else {
            labelSit.textContent = 'Sentar no Carrinho';
            rowSit.classList.toggle('disabled', !data.canSit);
        }
    }

    if (data.amHolder) {
        labelHold.textContent = 'Largar Carrinho';
        rowHold.classList.remove('disabled');
    } else {
        labelHold.textContent = 'Segurar Carrinho';
        rowHold.classList.toggle('disabled', !data.canHold);
    }
}

window.addEventListener('message', function(event) {
    const msg = event.data;

    if (msg.action === 'show') {
        applyState(msg);
        hud.classList.remove('hidden');
    } else if (msg.action === 'hide') {
        hud.classList.add('hidden');
    }
});
