'use strict';

const VB_W       = 560;
const VB_H       = 130;
const TIP_X      = 4;    
const TIP_Y      = 65;   
const CONN_SVG_X = 510;  
const CONN_SVG_Y = 65;  
const SNAP_NEEDLE = 55;  
const SNAP_TUBE   = 90;  
const TUBE_COUNT  = 3;


let targetServerId  = null;
let scalpConnected  = false;
let currentTube     = 0;
let tubesDone       = 0;

let scalpDrag = null;  
let tubeDrag  = null;  
let ghostEl   = null;


window.addEventListener('message', ({ data }) => {
  if (data.action === 'open') {
    targetServerId = data.targetServerId;
    openUI();
  } else if (data.action === 'forceClose') {
    closeUI(false);
  }
});


function openUI() {
  resetState();
  document.getElementById('root').classList.remove('hidden');
  positionScalpInitial();
}

function closeUI(success) {
  document.getElementById('root').classList.add('hidden');
  removeGhost();
  scalpDrag = tubeDrag = null;
}


function resetState() {
  scalpConnected = false;
  currentTube    = 0;
  tubesDone      = 0;

  const wrapper = document.getElementById('scalp-wrapper');
  wrapper.classList.remove('connected', 'near-vein', 'snap-bounce', 'dragging');

  document.getElementById('vein-ring').classList.remove('near', 'inserted');

  for (let i = 0; i < TUBE_COUNT; i++) {
    const slot = document.getElementById('tube-' + i);
    const fill = document.getElementById('fill-' + i);
    slot.classList.remove('completed');
    slot.classList.add('inactive');
    fill.classList.remove('filling');
    fill.style.height = '0%';
  }

  ['dot-0','dot-1','dot-2'].forEach(id =>
    document.getElementById(id).classList.remove('filled'));

  document.getElementById('needle-blood').style.opacity = '0';
  setBloodFlow(false);
  setPulse(false);
  setInstruction('Conecte a agulha na veia');
}


function positionScalpInitial() {
  const wrapper = document.getElementById('scalp-wrapper');
  const svgW    = window.innerWidth * 0.42;
  const svgH    = svgW * (VB_H / VB_W);

  const tipTargetX = window.innerWidth  * 0.65;
  const tipTargetY = window.innerHeight * 0.50;

  const tipOffX = (TIP_X / VB_W) * svgW;
  const tipOffY = (TIP_Y / VB_H) * svgH;

  wrapper.style.transition = 'none';
  wrapper.style.left = (tipTargetX - tipOffX) + 'px';
  wrapper.style.top  = (tipTargetY - tipOffY) + 'px';
}

function getNeedleTipPos() {
  const rect = document.getElementById('scalp-svg').getBoundingClientRect();
  return {
    x: rect.left + (TIP_X / VB_W) * rect.width,
    y: rect.top  + (TIP_Y / VB_H) * rect.height,
  };
}

function getConnectorPos() {
  const rect = document.getElementById('scalp-svg').getBoundingClientRect();
  return {
    x: rect.left + (CONN_SVG_X / VB_W) * rect.width,
    y: rect.top  + (CONN_SVG_Y / VB_H) * rect.height,
  };
}

function getVeinCenter() {
  return { x: window.innerWidth * 0.5, y: window.innerHeight * 0.5 };
}

function snapNeedle() {
  const wrapper = document.getElementById('scalp-wrapper');
  const rect    = document.getElementById('scalp-svg').getBoundingClientRect();
  const tipOffX = (TIP_X / VB_W) * rect.width;
  const tipOffY = (TIP_Y / VB_H) * rect.height;

  wrapper.style.transition = 'left .22s ease, top .22s ease';
  wrapper.style.left = (window.innerWidth  * 0.5 - tipOffX) + 'px';
  wrapper.style.top  = (window.innerHeight * 0.5 - tipOffY) + 'px';

  scalpConnected = true;
  playSound('audioagulha');
  wrapper.classList.add('connected');
  wrapper.classList.remove('near-vein', 'dragging');

  document.getElementById('vein-ring').classList.remove('near');
  document.getElementById('vein-ring').classList.add('inserted');

  setTimeout(() => {
    wrapper.style.transition = '';
    wrapper.classList.add('snap-bounce');
    document.getElementById('needle-blood').style.opacity = '1';
    setPulse(true);
    enableTube(0);
    setInstruction('Arraste um tubo até o conector');
  }, 240);
}

document.addEventListener('mousedown', e => {
  if (!scalpConnected) {
    const wrapper = document.getElementById('scalp-wrapper');
    if (e.target.closest('#scalp-wrapper')) {
      e.preventDefault();
      const rect = wrapper.getBoundingClientRect();
      scalpDrag = {
        startMouseX: e.clientX,
        startMouseY: e.clientY,
        startLeft:   rect.left,
        startTop:    rect.top,
      };
      wrapper.classList.add('dragging');
      return;
    }
  }

  if (!scalpConnected) return;    
  const slot = e.target.closest('.tube-slot');
  if (!slot) return;
  const idx = parseInt(slot.dataset.index);
  if (idx !== currentTube) return;
  if (slot.classList.contains('inactive') || slot.classList.contains('completed')) return;
  e.preventDefault();
  tubeDrag = { idx, slot };
  createGhost(slot);
  ghostEl.style.left = e.clientX + 'px';
  ghostEl.style.top  = e.clientY + 'px';
  slot.style.opacity = '0.2';
});

document.addEventListener('mousemove', e => {
  if (scalpDrag) {
    const wrapper = document.getElementById('scalp-wrapper');
    const dx = e.clientX - scalpDrag.startMouseX;
    const dy = e.clientY - scalpDrag.startMouseY;
    wrapper.style.left = (scalpDrag.startLeft + dx) + 'px';
    wrapper.style.top  = (scalpDrag.startTop  + dy) + 'px';

    const tip  = getNeedleTipPos();
    const vein = getVeinCenter();
    const near = Math.hypot(tip.x - vein.x, tip.y - vein.y) < SNAP_NEEDLE;
    wrapper.classList.toggle('near-vein', near);
    document.getElementById('vein-ring').classList.toggle('near', near);
    return;
  }

  if (tubeDrag && ghostEl) {
    ghostEl.style.left = e.clientX + 'px';
    ghostEl.style.top  = e.clientY + 'px';
    const conn = getConnectorPos();
    const near = Math.hypot(e.clientX - conn.x, e.clientY - conn.y) < SNAP_TUBE;
    ghostEl.classList.toggle('near', near);
  }
});

document.addEventListener('mouseup', e => {
  if (scalpDrag) {
    scalpDrag = null;
    const wrapper = document.getElementById('scalp-wrapper');
    wrapper.classList.remove('dragging');

    const tip  = getNeedleTipPos();
    const vein = getVeinCenter();
    if (Math.hypot(tip.x - vein.x, tip.y - vein.y) < SNAP_NEEDLE) {
      snapNeedle();
    } else {
      wrapper.classList.remove('near-vein');
      document.getElementById('vein-ring').classList.remove('near');
    }
    return;
  }

  if (tubeDrag) {
    const { idx, slot } = tubeDrag;
    const conn = getConnectorPos();
    if (Math.hypot(e.clientX - conn.x, e.clientY - conn.y) < SNAP_TUBE) {
      snapAndFill(idx, slot);
    } else {
      removeGhost();
      slot.style.opacity = '';
    }
    tubeDrag = null;
  }
});

function enableTube(i) {
  if (i < TUBE_COUNT) document.getElementById('tube-' + i).classList.remove('inactive');
}

function snapAndFill(idx, slot) {
  const conn     = getConnectorPos();
  const slotRect = slot.getBoundingClientRect();

  slot.style.opacity = '0.12';
  setPulse(false);
  setInstruction('Coletando…');

  ghostEl.style.transition = 'left .22s ease, top .22s ease, transform .22s ease';
  ghostEl.style.left      = (conn.x + 3) + 'px';
  ghostEl.style.top       = (conn.y - 75) + 'px';
  ghostEl.style.transform = 'translate(-50%,-50%) rotate(180deg)';

  setTimeout(() => {
    playSound('audiotubo');
    setBloodFlow(true);      
    animateConnectorSnap();

    ghostEl.style.transition = 'transform .12s ease';
    ghostEl.style.transform  = 'translate(-50%,-50%) rotate(180deg) scale(0.85)';
    setTimeout(() => {
      ghostEl.style.transition = 'transform .12s ease';
      ghostEl.style.transform  = 'translate(-50%,-50%) rotate(180deg) scale(1)';
    }, 130);
  }, 240);

  setTimeout(() => {
    const gFill = ghostEl.querySelector('.tube-fill');
    if (gFill) {
      gFill.style.bottom     = 'auto';
      gFill.style.top        = '0';
      gFill.style.height     = '0%';
      void gFill.offsetWidth;
      gFill.style.transition = 'height 4s cubic-bezier(.25,.46,.45,.94)';
      gFill.style.height     = '91%';
    }
  }, 1740);

  setTimeout(() => {
    ghostEl.style.transition = 'left .28s ease, top .28s ease, transform .28s ease';
    ghostEl.style.left      = (slotRect.left + slotRect.width  * 0.5) + 'px';
    ghostEl.style.top       = (slotRect.top  + slotRect.height * 0.5) + 'px';
    ghostEl.style.transform = 'translate(-50%,-50%) rotate(0deg)';
  }, 5800);

  setTimeout(() => {
    removeGhost();

    const fill = document.getElementById('fill-' + idx);
    fill.style.height = '91%';

    tubesDone++;
    currentTube++;
    slot.style.opacity = '';
    slot.classList.add('completed');
    document.getElementById('dot-' + idx).classList.add('filled');

    if (tubesDone < TUBE_COUNT) {
      enableTube(currentTube);
      setPulse(true);
      setInstruction('Arraste o próximo tubo');
    } else {
      finishCollection();
    }
  }, 6100);
}

function animateConnectorSnap() {
  const inner = document.getElementById('connector-inner');
  inner.classList.remove('snap');
  void inner.offsetWidth;   
  inner.classList.add('snap');
  setTimeout(() => inner.classList.remove('snap'), 420);
}

function finishCollection() {
  setInstruction('Coleta Finalizada!');
  playSound('soundwin', 0.12);
  setTimeout(() => {
    closeUI(true);
    fetch('https://collectblood/complete', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ targetServerId }),
    }).catch(() => {});
  }, 1200);
}

function removeGhost() {
  if (ghostEl) { ghostEl.remove(); ghostEl = null; }
}
function createGhost(slot) {
  removeGhost();
  ghostEl = document.createElement('div');
  ghostEl.id = 'drag-ghost';
  ghostEl.innerHTML = slot.querySelector('.tube').outerHTML;
  document.body.appendChild(ghostEl);
  return ghostEl;
}

function playSound(name, volume) {
  fetch('https://collectblood/playSound', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name, volume: volume ?? 0.25 }),
  }).catch(() => {});
}

function setBloodFlow(on) {
  const p = document.getElementById('blood-flow');
  if (on) {
    const len = p.getTotalLength();
    p.style.transition      = 'none';
    p.style.strokeDasharray = len;
    p.style.strokeDashoffset = len;
    p.style.opacity         = '1';
    void p.getBoundingClientRect(); 
    p.style.transition      = 'stroke-dashoffset 1.5s ease-in-out';
    p.style.strokeDashoffset = '0';
  } else {
    p.style.transition       = 'none';
    p.style.opacity          = '0';
    p.style.strokeDasharray  = '';
    p.style.strokeDashoffset = '';
  }
}
function setPulse(on) {
  const el = document.getElementById('conn-pulse');
  el.style.animationPlayState = on ? 'running' : 'paused';
  el.style.opacity            = on ? '' : '0';
}
function setInstruction(txt) {
  document.getElementById('instructions').textContent = txt;
}
