// eslint-slop.config.mjs
// Flat config. Run: npx eslint -c slop-check/eslint-slop.config.mjs src/
// Needs in the project: npm i -D eslint @eslint/js typescript-eslint
//
// Stricter than the source kit, per SKILL.md §4.2:
//   C10  no-explicit-any is an error. Justify with
//        // eslint-disable-next-line @typescript-eslint/no-explicit-any -- <reason>
//   C11  TODO / FIXME / XXX / HACK are errors (definition of done: no TODOs).

import js from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  js.configs.recommended,
  ...tseslint.configs.recommended,
  {
    files: ["**/*.{js,mjs,cjs,jsx,ts,tsx}"],
    linterOptions: { reportUnusedDisableDirectives: "error" },
    rules: {
      // dead code
      "no-unused-vars": "off",
      "@typescript-eslint/no-unused-vars": ["error", {
        argsIgnorePattern: "^_",
        varsIgnorePattern: "^_",
        caughtErrors: "all",
        ignoreRestSiblings: true,
      }],
      "no-unreachable": "error",
      "no-constant-condition": ["error", { checkLoops: false }],
      "no-empty": ["error", { allowEmptyCatch: false }],

      // prod hazards
      "no-console": ["error", { allow: ["error", "warn"] }],
      "no-debugger": "error",
      "no-alert": "error",

      // type safety
      "@typescript-eslint/no-explicit-any": ["error", {
        fixToUnknown: false,
        ignoreRestArgs: true,
      }],
      "@typescript-eslint/no-non-null-assertion": "warn",

      // copy-paste detection (structural)
      "no-dupe-keys": "error",
      "no-dupe-args": "error",
      "no-duplicate-imports": "error",
      "no-self-compare": "error",

      // banned APIs
      "no-eval": "error",
      "no-implied-eval": "error",
      "no-new-func": "error",
      "no-script-url": "error",

      // commented-out code is caught by check-commented-code.sh
      "no-warning-comments": ["error", {
        terms: ["TODO", "FIXME", "XXX", "HACK"],
        location: "anywhere",
      }],
    },
  },
  {
    ignores: ["dist/**", "build/**", "node_modules/**", "coverage/**", ".next/**", "**/*.d.ts"],
  }
);
