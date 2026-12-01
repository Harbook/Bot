// Prettier configuration for Harbook projects
// Documentation: https://prettier.io/docs/en/options.html

export default {
  // Print width
  printWidth: 100,

  // Indentation
  tabWidth: 2,
  useTabs: false,

  // Semicolons
  semi: true,

  // Quotes
  singleQuote: false,
  quoteProps: "as-needed",
  jsxSingleQuote: false,

  // Trailing commas
  trailingComma: "all",

  // Brackets
  bracketSpacing: true,
  bracketSameLine: false,

  // Arrows
  arrowParens: "always",

  // Line endings
  endOfLine: "lf",

  // HTML
  htmlWhitespaceSensitivity: "css",

  // Vue
  vueIndentScriptAndStyle: false,

  // Prose
  proseWrap: "preserve",

  // Overrides for specific file types
  overrides: [
    {
      files: "*.md",
      options: {
        proseWrap: "always",
      },
    },
    {
      files: "*.yaml",
      options: {
        tabWidth: 2,
        singleQuote: false,
      },
    },
  ],
};