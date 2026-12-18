const fg = require('fast-glob');
const fs = require('fs');
const path = require('path');

const root = __dirname;

/** Caminhos com colchetes (ex.: [FIVEM]) quebram o glob do Tailwind no Windows. */
function getContent() {
  return fg.sync(['index.html', 'src/**/*.{js,ts,jsx,tsx}'], { cwd: root }).map((file) => ({
    raw: fs.readFileSync(path.join(root, file), 'utf8'),
    extension: path.extname(file).slice(1) || 'html',
  }));
}

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: getContent(),
  theme: {
    extend: {
      fontFamily: {
        archivo: "'Archivo', sans-serif",
        archivob: "'Archivo Black', sans-serif",
      },
      colors: {
        neutral: '#ff006828',
        primary: 'var(--primary-color)',
      },
      borderWidth: {
        1: '1.4px',
        4: '3px',
      },
      borderColor: {
        base: '#ffffff1e',
      },
    },
  },
  plugins: [require('tailwindcss-animated')],
};
