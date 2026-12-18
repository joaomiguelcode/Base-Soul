/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{html,tsx}"],
  theme: {
    fontFamily: {
      sans: ["Lexend", "sans-serif"],
    },
    extend: {
      colors: {
        primary: "var(--primary-color)",
      },
      backgroundImage: {
        bg: "url(./background.png)",
      },
    },
  },
  plugins: [],
};
