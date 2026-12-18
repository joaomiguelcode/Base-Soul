class App {
  constructor() {
    this.actualTask
    this.repeat = 1
    this.duration
    this.delay = 5
    this.inTask
  }

  init(repeat, time) {
    const task = this.generateRandomArray();
    task.map((letter, index) => {
      const key = document.createElement('div');
      key.innerHTML = `<span>${letter}</span>`;
      key.classList.add('letter');
      document.querySelector('#app main').appendChild(key);
    });

    repeat && (this.repeat = repeat);
    this.actualTask = 0;
    this.duration && clearTimeout(this.duration);
    this.inTask = true
    this.duration = setTimeout(() => {
      const correctKeys = document.querySelectorAll('.letter.correct').length;
      if (correctKeys < 6 && this.actualTask <= 6) {
        fetch('https://taskbar/fail', {
          method: 'POST',
          body: JSON.stringify({}),
        })
        this.close()
      }
    }, 1000 * (time ?? this.delay))

    document.body.style.display = 'flex';
    document.querySelector('.attempts span').innerText = this.actualTask;
  }
  generateRandomArray() {
    const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const array = [];
    for (let i = 0; i < 6; i++) {
      const randomIndex = Math.floor(Math.random() * characters.length);
      const randomCharacter = characters[randomIndex];
      array.push(randomCharacter);
    }
    return array;
  }
  close() {
    document.body.style.display = 'none';
    document.querySelector('#app main').innerHTML = '';
    this.inTask = false
  }
}

const app = new App();

window.addEventListener('keydown', (event) => {
  if (!app.inTask) return
  const key = document.querySelectorAll('.letter')[app.actualTask];
  if (key.innerText === event.key.toUpperCase()) {
    key.classList.add('correct');
    app.actualTask++;
    document.querySelector('.attempts span').innerText = app.actualTask;
    if (app.actualTask === 6) {
      document.querySelector('#app main').innerHTML = '';
      if (app.repeat > 1) {
        app.repeat--
        app.init();
      } else {
        app.close();
        fetch('https://taskbar/success', {
          method: 'POST',
          body: JSON.stringify({}),
        })
        app.actualTask = null
        app.repeat = null
      }
    }
  } else {
    key.classList.add('wrong');
    document.querySelector('#app main').style.animation = 'shake 0.3s';
    setTimeout(() => {
      document.querySelector('#app main').style.animation = '';
    }, 300);
  }
});

if (!window.invokeNative) {
  document.body.style.background = '#1c1c1c';
  app.init(3, 10);
} 

window.addEventListener('message', ({data}) => {
  if (data.action === 'init') app.init(data.repeatCount, data.time)
  if (data.action === 'close') app.close()
}) 