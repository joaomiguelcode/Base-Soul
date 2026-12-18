'use strict';

const overlay        = document.getElementById('overlay');
const canvas         = document.getElementById('drawCanvas');
const ctx            = canvas.getContext('2d');
const btnPencil      = document.getElementById('btnPencil');
const btnEraser      = document.getElementById('btnEraser');
const btnClear       = document.getElementById('btnClear');
const btnSave        = document.getElementById('btnSave');
const btnClose       = document.getElementById('btnClose');
const elPlayerName   = document.getElementById('playerName');
const elPlayerPassport = document.getElementById('playerPassport');

let isDrawing    = false;
let currentColor = '#1a1a1a';
let currentSize  = 3;
let isEraser     = false;
let pts          = [];

ctx.lineCap  = 'round';
ctx.lineJoin = 'round';

function fillWhite() {
    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, canvas.width, canvas.height);
}

fillWhite();

window.addEventListener('message', function (e) {
    const data = e.data;

    if (data.action === 'open') {
        elPlayerName.textContent     = data.name     || 'Aluno';
        elPlayerPassport.textContent = '#' + (data.passport || '0000');
        fillWhite();
        if (data.drawing && data.drawing.length > 10) {
            const img = new Image();
            img.onload = function () { ctx.drawImage(img, 0, 0); };
            img.src = data.drawing;
        }
        overlay.classList.add('active');
    } else if (data.action === 'close') {
        overlay.classList.remove('active');
        fillWhite();
    }
});

function getPos(e) {
    const r = canvas.getBoundingClientRect();
    return {
        x: (e.clientX - r.left) * (canvas.width  / r.width),
        y: (e.clientY - r.top)  * (canvas.height / r.height)
    };
}

function applyTool() {
    if (isEraser) {
        ctx.strokeStyle = '#ffffff';
        ctx.lineWidth   = currentSize * 3.5;
    } else {
        ctx.strokeStyle = currentColor;
        ctx.lineWidth   = currentSize;
    }
}

canvas.addEventListener('mousedown', function (e) {
    isDrawing = true;
    pts = [];
    const p = getPos(e);
    pts.push(p);
    applyTool();
    ctx.beginPath();
    ctx.arc(p.x, p.y, ctx.lineWidth / 2, 0, Math.PI * 2);
    ctx.fillStyle = ctx.strokeStyle;
    ctx.fill();
});

canvas.addEventListener('mousemove', function (e) {
    if (!isDrawing) return;
    const p = getPos(e);
    pts.push(p);

    const n = pts.length;
    if (n < 3) {
        ctx.beginPath();
        ctx.moveTo(pts[0].x, pts[0].y);
        ctx.lineTo(p.x, p.y);
        ctx.stroke();
    } else {
        const p0 = pts[n - 3];
        const p1 = pts[n - 2];
        const p2 = pts[n - 1];
        const mx0 = (p0.x + p1.x) / 2;
        const my0 = (p0.y + p1.y) / 2;
        const mx1 = (p1.x + p2.x) / 2;
        const my1 = (p1.y + p2.y) / 2;
        ctx.beginPath();
        ctx.moveTo(mx0, my0);
        ctx.quadraticCurveTo(p1.x, p1.y, mx1, my1);
        ctx.stroke();
    }
});

canvas.addEventListener('mouseup',    function () { isDrawing = false; pts = []; });
canvas.addEventListener('mouseleave', function () { isDrawing = false; pts = []; });

document.querySelectorAll('.crayon').forEach(function (el) {
    el.addEventListener('click', function () {
        document.querySelectorAll('.crayon').forEach(function (c) { c.classList.remove('active'); });
        el.classList.add('active');
        currentColor = el.dataset.color;
        isEraser = false;
        btnPencil.classList.add('active');
        btnEraser.classList.remove('active');
        canvas.classList.remove('eraser-mode');
    });
});

btnPencil.addEventListener('click', function () {
    isEraser = false;
    btnPencil.classList.add('active');
    btnEraser.classList.remove('active');
    canvas.classList.remove('eraser-mode');
});

btnEraser.addEventListener('click', function () {
    isEraser = true;
    btnEraser.classList.add('active');
    btnPencil.classList.remove('active');
    canvas.classList.add('eraser-mode');
    document.querySelectorAll('.crayon').forEach(function (c) { c.classList.remove('active'); });
});

document.querySelectorAll('.size-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
        document.querySelectorAll('.size-btn').forEach(function (b) { b.classList.remove('active'); });
        btn.classList.add('active');
        currentSize = parseInt(btn.dataset.size);
    });
});

btnClear.addEventListener('click', function () {
    fillWhite();
});

function sendSave() {
    const dataURL = canvas.toDataURL('image/jpeg', 0.38);
    fetch('http://drawbook/save', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ drawing: dataURL })
    });
}

btnSave.addEventListener('click', function () {
    sendSave();
    const original = btnSave.textContent;
    btnSave.textContent = '✔ Salvo!';
    btnSave.style.background = '#388e3c';
    setTimeout(function () {
        btnSave.textContent = original;
        btnSave.style.background = '';
    }, 1600);
});
    
function doClose() {
    sendSave();
    fetch('http://drawbook/close', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

btnClose.addEventListener('click', doClose);

document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') doClose();
});
