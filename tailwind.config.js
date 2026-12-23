/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        ink: '#202835',
        muted: '#434C59',
        paper: '#F8FAFC',
        surface: {
          DEFAULT: '#FFFFFF',
          subtle: '#F3F4F6',
          soft: '#F1F4F9',
        },
        brand: {
          50: '#EFF4FF',
          100: '#E8EFFE',
          200: '#D2DAEB',
          600: '#2563EB',
          700: '#1D4ED8',
        },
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