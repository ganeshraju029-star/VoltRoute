/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './app/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      fontFamily: {
        body: ['Inter', 'sans-serif'],
        headline: ['Manrope', 'sans-serif'],
      },
      colors: {
        primary: '#004ac6',
        'primary-container': '#2563eb',
        secondary: '#006c49',
        'secondary-container': '#6cf8bb',
        surface: '#faf8ff',
        'surface-container': '#ededf9',
        'surface-container-low': '#f3f3fe',
        'surface-container-lowest': '#ffffff',
        'on-surface': '#191b23',
        'on-surface-variant': '#434655',
        outline: '#737686',
        'outline-variant': '#c3c6d7',
        error: '#ba1a1a',
        'error-container': '#ffdad6',
      },
    },
  },
  plugins: [],
};
