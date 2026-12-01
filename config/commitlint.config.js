// Commitlint configuration for Harbook projects
// Enforces conventional commit messages
// Documentation: https://commitlint.js.org/

export default {
  extends: ["@commitlint/config-conventional"],
  rules: {
    // Type-enum: allowed commit types
    "type-enum": [
      2,
      "always",
      [
        "feat", // New feature
        "fix", // Bug fix
        "docs", // Documentation changes
        "style", // Code style changes (formatting, etc.)
        "refactor", // Code refactoring
        "perf", // Performance improvements
        "test", // Adding or updating tests
        "build", // Build system or external dependencies
        "ci", // CI configuration changes
        "chore", // Other changes that don't modify src or test files
        "revert", // Revert previous commits
        "security", // Security fixes
        "deps", // Dependency updates
      ],
    ],

    // Type-case: type must be lowercase
    "type-case": [2, "always", "lower-case"],

    // Type-empty: type cannot be empty
    "type-empty": [2, "never"],

    // Scope-case: scope must be lowercase
    "scope-case": [2, "always", "lower-case"],

    // Subject-case: subject must be sentence case
    "subject-case": [2, "always", "sentence-case"],

    // Subject-empty: subject cannot be empty
    "subject-empty": [2, "never"],

    // Subject-full-stop: subject must not end with period
    "subject-full-stop": [2, "never", "."],

    // Header-max-length: header must not exceed 100 characters
    "header-max-length": [2, "always", 100],

    // Body-leading-blank: body must start with blank line
    "body-leading-blank": [2, "always"],

    // Body-max-line-length: body lines must not exceed 100 characters
    "body-max-line-length": [2, "always", 100],

    // Footer-leading-blank: footer must start with blank line
    "footer-leading-blank": [2, "always"],

    // Footer-max-line-length: footer lines must not exceed 100 characters
    "footer-max-line-length": [2, "always", 100],
  },
};