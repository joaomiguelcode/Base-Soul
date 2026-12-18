'use strict';

const overlay    = document.getElementById('overlay');
const notesArea  = document.getElementById('notesArea');
const charCount  = document.getElementById('charCount');
const btnSave    = document.getElementById('btnSave');
const btnClose   = document.getElementById('btnClose');
const playerName = document.getElementById('playerName');
const playerPassport = document.getElementById('playerPassport');

window.addEventListener('message', function (event) {
    const data = event.data;

    switch (data.action) {
        case 'open':
            playerName.textContent     = data.name     || 'Aluno';
            playerPassport.textContent = '#' + (data.passport || '0000');
            notesArea.value            = data.notes    || '';
            charCount.textContent      = notesArea.value.length;
            overlay.classList.add('active');
            notesArea.focus();
            break;

        case 'close':
            overlay.classList.remove('active');
            notesArea.value = '';
            break;
    }
});

notesArea.addEventListener('input', function () {
    charCount.textContent = notesArea.value.length;
});

btnSave.addEventListener('click', function () {
    fetch('http://kidsbook/save', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ notes: notesArea.value })
    });
    showToast();
});

btnClose.addEventListener('click', function () {
    fetch('http://kidsbook/close', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
});

document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') {
        fetch('http://kidsbook/close', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
    }
});

function showToast() {
    let toast = document.querySelector('.save-toast');
    if (!toast) {
        toast = document.createElement('div');
        toast.className = 'save-toast';
        toast.textContent = '✔ Anotações salvas!';
        document.querySelector('.notebook-wrapper').appendChild(toast);
    }
    toast.classList.add('show');
    clearTimeout(toast._timer);
    toast._timer = setTimeout(function () {
        toast.classList.remove('show');
    }, 1800);
}
