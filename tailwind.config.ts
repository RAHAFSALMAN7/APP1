import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        field: {
          blue: {
            50: "#eef4fb",
            100: "#d9e6f5",
            200: "#b3cce8",
            600: "#2563a8",
            700: "#1a4d8c",
            800: "#123a6e",
            900: "#0c2340",
          },
          green: "#059669",
          red: "#dc2626",
          /** @deprecated use field-blue-900 */
          navy: "#0c2340",
        },
      },
      boxShadow: {
        card: "0 1px 3px 0 rgb(12 35 64 / 0.06), 0 1px 2px -1px rgb(12 35 64 / 0.06)",
        "card-hover":
          "0 4px 12px -2px rgb(12 35 64 / 0.12), 0 2px 4px -2px rgb(12 35 64 / 0.08)",
      },
    },
  },
  plugins: [],
};
export default config;
