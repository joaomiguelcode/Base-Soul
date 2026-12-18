let timeRemaining = 0;
let totalTime = 0;

const COOLDOWN_MS = 30000;
const cooldowns = {};

const ecg = {
  canvas: null,
  ctx: null,
  animationId: null,
  x: 0,
  y: 40,
  points: [],
  maxPoints: 200,
  baseY: 40,
  intensity: 1,

  init: () => {
    ecg.canvas = document.getElementById('ecg-canvas');
    if (!ecg.canvas) return;
    ecg.ctx = ecg.canvas.getContext('2d');
    ecg.x = 0;
    ecg.y = ecg.baseY;
    ecg.points = [];
    ecg.intensity = 1;
  },

  getHeartbeatValue: (x) => {
    const cycle = x % 100;
    if (cycle < 10) return 0;
    if (cycle < 15) return -15 * ecg.intensity;
    if (cycle < 20) return 10 * ecg.intensity;
    if (cycle < 25) return -25 * ecg.intensity;
    if (cycle < 30) return 35 * ecg.intensity;
    if (cycle < 35) return -10 * ecg.intensity;
    if (cycle < 40) return 0;
    return 0;
  },

  draw: () => {
    if (!ecg.ctx) return;

    const ctx = ecg.ctx;
    const width = ecg.canvas.width;
    const height = ecg.canvas.height;

    ctx.clearRect(0, 0, width, height);

    ecg.x += 1.5;
    if (ecg.x > width) {
      ecg.x = 0;
      ecg.points = [];
    }

    const heartbeat = ecg.getHeartbeatValue(ecg.x);
    ecg.y = ecg.baseY + heartbeat;

    ecg.points.push({ x: ecg.x, y: ecg.y });

    if (ecg.points.length > 1) {
      ctx.beginPath();
      ctx.moveTo(ecg.points[0].x, ecg.points[0].y);

      for (let i = 1; i < ecg.points.length; i++) {
        ctx.lineTo(ecg.points[i].x, ecg.points[i].y);
      }

      const alpha = 0.3 + (0.7 * ecg.intensity);
      const g = Math.floor(20 + 109 * ecg.intensity);
      const b = Math.floor(100 + 65 * ecg.intensity);
      ctx.strokeStyle = `rgba(20, ${g}, ${b}, ${alpha})`;
      ctx.lineWidth = 3;
      ctx.shadowBlur = 15 * ecg.intensity;
      ctx.shadowColor = `rgba(20, 129, 165, ${alpha * 0.8})`;
      ctx.stroke();
      ctx.shadowBlur = 0;
    }

    ecg.animationId = requestAnimationFrame(ecg.draw);
  },

  setIntensity: (intensity) => {
    ecg.intensity = Math.max(0.2, Math.min(1, intensity));
  },

  stop: () => {
    if (ecg.animationId) {
      cancelAnimationFrame(ecg.animationId);
      ecg.animationId = null;
    }
  },

  start: () => {
    ecg.init();
    ecg.draw();
  }
};

const app = {
  interval: null,
  open: ({ deathCode, seconds }) => {
    document.body.style.display = 'flex';
    const respawnInfo = document.getElementById('respawn-info');
    respawnInfo.classList.remove('visible');

    clearInterval(app.interval);
    ecg.stop();

    timeRemaining = seconds;
    totalTime = seconds;

    const timerElement = document.getElementById('timer');
    timerElement.textContent = app.formatTime(timeRemaining);

    const deathCodeElement = document.getElementById('death-code');
    deathCodeElement.textContent = deathCode || '---';

    ecg.start();

    app.interval = setInterval(() => {
      timerElement.textContent = app.formatTime(timeRemaining);

      const progressRatio = timeRemaining / totalTime;
      ecg.setIntensity(progressRatio);

      if (timeRemaining <= 0) {
        respawnInfo.classList.add('visible');
        app.enableNuiFocus();
        clearInterval(app.interval);
        ecg.stop();
      }
      timeRemaining--;
    }, 1000);
  },
  close: () => {
    document.body.style.display = 'none';
    clearInterval(app.interval);
    ecg.stop();
  },
  formatTime: (seconds) => {
    seconds = Math.max(0, seconds);
    const minutes = Math.floor(seconds / 60);
    const remainingSeconds = seconds % 60;
    return `${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`;
  },
  triggerRespawn: () => {
    fetch('https://survival/respawn', {
      method: 'POST',
      body: JSON.stringify({}),
    }).catch(() => {});
  },
  enableNuiFocus: () => {
    fetch('https://survival/SetNuiFocus', {
      method: 'POST',
      body: JSON.stringify({}),
    }).catch(() => {});
  },
};


const tencode = {
  init: () => {
    const section = document.getElementById('tencode-section');
    if (section && TencodeConfig) {
      section.innerHTML = TencodeConfig.map((code, i) => {
        return `<container>
          <span id="btn-${i}" onclick="tencode.handleSend(${i})">${code.code}</span>
          <p></p>
        </container>`;
      }).join('');
    }
  },
  handleSend: (index) => {
    if (!TencodeConfig || !TencodeConfig[index]) return;

    const now = Date.now();
    if (cooldowns[index] && now - cooldowns[index] < COOLDOWN_MS) return;
    cooldowns[index] = now;

    const tencodeInfo = { "QTI": "1", "QTH": "2", "QRR": "3", "QRT": "4" };
    const code = TencodeConfig[index].code;
    if (tencodeInfo[code]) {
      fetch('https://survival/sendCode', {
        method: 'POST',
        body: JSON.stringify({ code: code })
      }).catch(() => {});
    }

    const btn = document.getElementById(`btn-${index}`);
    const originalText = code;
    btn.classList.add('on-cooldown');

    let remaining = Math.ceil(COOLDOWN_MS / 1000);
    btn.textContent = remaining;

    const interval = setInterval(() => {
      remaining--;
      if (remaining <= 0) {
        clearInterval(interval);
        btn.textContent = originalText;
        btn.classList.remove('on-cooldown');
      } else {
        btn.textContent = remaining;
      }
    }, 1000);
  },
  show: () => {
    const container = document.getElementById('tencode-container');
    if (container) {
      container.style.display = 'block';
      container.style.opacity = '1';
    }
  },
  hide: () => {
    const container = document.getElementById('tencode-container');
    if (container) {
      container.style.opacity = '0';
      setTimeout(() => {
        container.style.display = 'none';
      }, 600);
    }
  }
};

window.addEventListener('message', ({ data }) => {
  if (data.action === 'open') {
    app.open(data);
  } else if (data.action === 'close') {
    app.close();
    tencode.hide();
  } else if (data.action === 'showTencode') {
    tencode.show();
  } else if (data.action === 'hideTencode') {
    tencode.hide();
  }
});

function initRespawnButton() {
  const respawnButton = document.getElementById('respawn-button');
  if (respawnButton) {
    respawnButton.addEventListener('click', () => {
      app.triggerRespawn();
    });
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => {
    initRespawnButton();
    tencode.init();
  });
} else {
  initRespawnButton();
  tencode.init();
}