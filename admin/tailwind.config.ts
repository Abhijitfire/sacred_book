import type { Config } from 'tailwindcss';

const config: Config = {
  content: ['./src/**/*.{js,ts,jsx,tsx,mdx}'],
  theme: {
    extend: {
      colors: {
        ivory: '#FAF7F2',
        forest: '#1B4332',
        gold: '#B08D57',
      },
    },
  },
  plugins: [],
};

export default config;
