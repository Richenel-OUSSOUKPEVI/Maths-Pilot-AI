/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        ink: '#14213d',
        paper: '#f7f8fb',
        brand: { 50: '#eef3ff', 100: '#dbe6ff', 600: '#2f5bea', 700: '#2447c4' },
        amber: { accent: '#f2a93b' },
      },
      fontFamily: {
        display: ['"Bricolage Grotesque"', 'system-ui', 'sans-serif'],
        sans: ['Figtree', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
};