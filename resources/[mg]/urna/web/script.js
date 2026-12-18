const resourceName =
  typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'urna'

function postNui(eventName, data) {
  return fetch(`https://${resourceName}/${eventName}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data ?? {})
  })
}

class VotingMachine {
  playClick() {
    const el = document.querySelector('#audio-click');
    if (!el) return;
    el.currentTime = 0;
    void el.play().catch(() => {});
  }

  playVoteConfirm() {
    const el = document.querySelector('#audio-vote-confirm');
    if (!el) return;
    el.currentTime = 0;
    void el.play().catch(() => {});
  }

  constructor() {
    this.initializeKeyboardListeners();
    this.currentDigit = 0;
    this.tickets = [];
    this.voteDigit = undefined;
  }

  open({ tickets }) {
    const appElement = document.querySelector('#app');
    appElement.style.display = 'block';

    const screen = appElement.querySelector('.screen');
    this.clearCandidateInfo(screen);

    this.currentDigit = 0;
    this.voteDigit = undefined;
    const digits = document.querySelectorAll('.keys .key');
    digits.forEach((digit) => (digit.textContent = ''));

    this.tickets = Array.isArray(tickets) ? tickets : [];

    const titleElement = screen.querySelector('h3');
    titleElement.textContent = 'CHAPA';
  }

  clearCandidateInfo(screen) {
    const details = screen.querySelectorAll('.vote-details p');
    details[0].textContent = 'Prefeito: ';
    details[1].textContent = 'Vice-Prefeito: ';

    const pictures = screen.querySelector('.pictures');
    const mayorImg = pictures.querySelector('.mayor img');
    const viceImg = pictures.querySelector('.vice-mayor img');

    mayorImg.src = '';
    viceImg.src = '';
  }

  updateTicketInfo(screen, ticket) {
    const details = screen.querySelectorAll('.vote-details p');
    const pictures = screen.querySelector('.pictures');
    details[0].textContent = `Prefeito: ${ticket.mayorName}`;
    details[1].textContent = `Vice-Prefeito: ${ticket.viceName}`;
    pictures.querySelector('.mayor img').src = ticket.mayorImage;
    pictures.querySelector('.vice-mayor img').src = ticket.viceImage;
    this.voteDigit = String(ticket.digit);
  }

  insertNumber(number) {
    if (this.currentDigit >= 2) return;

    const digits = document.querySelectorAll('.keys .key');
    digits[this.currentDigit].textContent = number;
    this.currentDigit++;

    if (this.currentDigit === 2) {
      const vote = digits[0].textContent + digits[1].textContent;
      const ticket = this.tickets.find((t) => String(t.digit) === vote);
      const screen = document.querySelector('.screen');

      if (ticket) {
        this.updateTicketInfo(screen, ticket);
      } else {
        this.voteDigit = undefined;
        const details = screen.querySelectorAll('.vote-details p');
        const pictures = screen.querySelector('.pictures');
        details[0].textContent = 'Chapa: NÚMERO INVÁLIDO';
        details[1].textContent = '';
        pictures.querySelector('.mayor img').src = '';
        pictures.querySelector('.vice-mayor img').src = '';
      }
    }
  }

  clearDigits() {
    const digits = document.querySelectorAll('.keys .key');
    digits.forEach((digit) => (digit.textContent = ''));
    this.currentDigit = 0;
    this.voteDigit = undefined;
    const screen = document.querySelector('.screen');
    this.clearCandidateInfo(screen);
    const titleElement = screen.querySelector('h3');
    titleElement.textContent = 'CHAPA';
  }

  async confirmNull() {
    const screen = document.querySelector('.screen');
    const details = screen.querySelectorAll('.vote-details p');
    const pictures = screen.querySelector('.pictures');
    details[0].textContent = 'Prefeito: NULO';
    details[1].textContent = 'Vice-Prefeito: NULO';
    pictures.querySelector('.mayor img').src = '';
    pictures.querySelector('.vice-mayor img').src = '';

    document.querySelector('.screen').style.display = 'none';
    document.querySelector('.screen-finish').style.display = 'flex';
    this.playVoteConfirm();
    await postNui('VOTE', { nulo: true });
  }

  async confirmVote() {
    if (this.currentDigit !== 2) return;

    const digits = document.querySelectorAll('.keys .key');
    const vote = digits[0].textContent + digits[1].textContent;
    const ticket = this.tickets.find((t) => String(t.digit) === vote);

    if (!ticket || this.voteDigit !== vote) {
      const screen = document.querySelector('.screen');
      const details = screen.querySelectorAll('.vote-details p');
      const pictures = screen.querySelector('.pictures');
      details[0].textContent = 'Chapa: NÚMERO INVÁLIDO';
      details[1].textContent = '';
      pictures.querySelector('.mayor img').src = '';
      pictures.querySelector('.vice-mayor img').src = '';
      return;
    }

    document.querySelector('.screen').style.display = 'none';
    document.querySelector('.screen-finish').style.display = 'flex';
    this.playVoteConfirm();
    await postNui('VOTE', { digit: vote });
  }

  resetUi() {
    const appEl = document.querySelector('#app');
    appEl.style.display = 'none';
    const screen = appEl.querySelector('.screen');
    const keyboard = appEl.querySelector('.keyboard');
    const screenFinish = appEl.querySelector('.screen-finish');
    screen.style.removeProperty('display');
    keyboard.style.removeProperty('display');
    screenFinish.style.display = 'none';

    this.currentDigit = 0;
    this.voteDigit = undefined;
    this.tickets = [];
    this.clearDigits();

    document.querySelectorAll('#audio-click, #audio-vote-confirm').forEach((el) => {
      el.pause();
      el.currentTime = 0;
    });
  }

  async close() {
    try {
      await postNui('CLOSE', {});
    } catch {
      /* ignorado */
    }
  }

  triggerPressAnim(el) {
    el.classList.remove('key-pressed');
    void el.offsetWidth;
    el.classList.add('key-pressed');
  }

  initializeKeyboardListeners() {
    document.querySelectorAll('.keyboard-key').forEach((key) => {
      key.addEventListener('click', (e) => {
        const button = e.target.closest('.keyboard-key');
        if (!button) return;

        this.triggerPressAnim(button);
        this.playClick();
        const keyValue = button.querySelector('p').textContent;
        this.insertNumber(keyValue);
      });
    });

    document.querySelector('#del').addEventListener('click', () => {
      this.triggerPressAnim(document.querySelector('#del'));
      this.playClick();
      this.clearDigits();
    });

    document.querySelector('#confirm').addEventListener('click', () => {
      this.triggerPressAnim(document.querySelector('#confirm'));
      this.playClick();
      void this.confirmVote();
    });

    document.querySelector('#null').addEventListener('click', () => {
      this.triggerPressAnim(document.querySelector('#null'));
      this.playClick();
      void this.confirmNull();
    });
  }
}

const app = new VotingMachine();

window.addEventListener('message', ({ data }) => {
  if (!data || typeof data !== 'object') return;
  if (data.type === 'open') {
    app.open(data.payload);
  }
  if (data.type === 'close') {
    void app.close();
  }
  if (data.type === 'reset') {
    app.resetUi();
  }
});

window.addEventListener('keydown', (e) => {
  if (e.key !== 'Escape') return;
  const appEl = document.querySelector('#app');
  if (appEl.style.display !== 'block') return;
  e.preventDefault();
  void app.close();
});

if (!window.invokeNative) {
  window.postMessage(
    {
      type: 'open',
      payload: {
        tickets: [
          {
            digit: '33',
            mayorName: 'Ruan Jkz',
            mayorImage: 'https://github.com/ruanjkz.png',
            viceName: 'Caio Duarte',
            viceImage: 'https://github.com/caio-duarte.png'
          },
          {
            digit: '12',
            mayorName: 'Caio Duarte',
            mayorImage: 'https://github.com/caio-duarte.png',
            viceName: 'Ruan Jkz',
            viceImage: 'https://github.com/ruanjkz.png'
          }
        ]
      }
    },
    '*'
  );
}
