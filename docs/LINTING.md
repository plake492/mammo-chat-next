# Linting & Code Quality Guide

Complete guide to the project's linting and formatting setup.

## Overview

This project uses a comprehensive linting setup to ensure code quality, security, and consistency:

- **ESLint** - Code quality and bug detection
- **Prettier** - Code formatting
- **TypeScript** - Type safety (strict mode)
- **Prisma Lint** - Database schema validation
- **Husky + lint-staged** - Pre-commit automation
- **GitHub Actions** - CI enforcement

## Quick Commands

```bash
# Check for issues
npm run lint                # ESLint
npm run format:check        # Prettier formatting check
npm run type-check          # TypeScript type errors
npm run prisma:lint         # Prisma schema validation
npm run check-all           # Run all checks

# Auto-fix issues
npm run lint:fix            # Fix ESLint issues
npm run format              # Format with Prettier
```

## ESLint Configuration

### Rules Overview

**TypeScript (Moderate Strictness)**

- ✅ Errors on unused variables (except `_` prefix)
- ⚠️ Warns on `any` types and non-null assertions
- ✅ Errors on floating promises and misused promises
- ⚠️ Suggests nullish coalescing and optional chaining
- ⚠️ Prefers type imports (`import type`)

**Security (HIPAA Compliance)**

- ✅ Detects unsafe regex patterns
- ✅ Prevents `eval()` usage
- ⚠️ Warns on possible timing attacks
- ✅ Detects insecure randomness
- ⚠️ Warns on object injection vulnerabilities

**Import Organization**

- ⚠️ Enforces consistent import order
- ✅ Prevents duplicate imports
- ✅ Detects circular dependencies
- Auto-sorts imports alphabetically

**Accessibility**

- ⚠️ Warns on missing alt text
- ✅ Errors on ARIA violations
- ⚠️ Validates anchor tags

**Code Quality**

- ⚠️ Warns on `console.log` (allows `console.error`/`warn`)
- ✅ Requires `const` over `let` when possible
- ✅ Enforces strict equality (`===`)
- ⚠️ Suggests template literals over concatenation

### Adjusting Rules

Edit `eslint.config.mjs`:

```javascript
rules: {
  // Change severity: "off" | "warn" | "error"
  "no-console": "off",  // Disable console warnings
  "@typescript-eslint/no-explicit-any": "error",  // Make stricter
  "import/order": "off",  // Disable import sorting

  // Add new rules
  "max-lines": ["warn", { max: 500 }],
  "complexity": ["warn", 15],
}
```

## Prettier Configuration

### Settings (`.prettierrc.json`)

```json
{
  "semi": true, // Semicolons at end of statements
  "singleQuote": true, // Single quotes for strings
  "tabWidth": 2, // 2 space indentation
  "useTabs": false, // Spaces, not tabs
  "trailingComma": "es5", // Trailing commas where valid
  "printWidth": 100, // Max line width
  "arrowParens": "avoid", // No parens for single arg arrows
  "endOfLine": "lf" // Unix line endings
}
```

### Customizing

Edit `.prettierrc.json`:

```json
{
  "singleQuote": false, // Use double quotes
  "printWidth": 120, // Wider lines
  "tabWidth": 4, // 4 space indent
  "trailingComma": "all" // Always add trailing commas
}
```

## TypeScript Strict Mode

### Enabled Checks

All strict checks enabled in `tsconfig.json`:

- `strict: true` - Enable all strict checks
- `noImplicitAny` - No implicit any types
- `strictNullChecks` - Null/undefined handling
- `noUnusedLocals` - Detect unused variables
- `noUnusedParameters` - Detect unused params
- `noImplicitReturns` - Explicit return types
- `noUncheckedIndexedAccess` - Safe array/object access

### Adjusting Strictness

Edit `tsconfig.json`:

```json
{
  "compilerOptions": {
    // Disable specific checks
    "noUnusedLocals": false,
    "noImplicitReturns": false,

    // Add additional checks
    "exactOptionalPropertyTypes": true,
    "noPropertyAccessFromIndexSignature": false
  }
}
```

## Pre-commit Hooks

### What Runs Automatically

When you `git commit`, Husky + lint-staged automatically:

1. **TypeScript/JavaScript files** (`.ts`, `.tsx`, `.js`, `.jsx`)
   - Run ESLint with auto-fix
   - Format with Prettier

2. **JSON/Markdown files** (`.json`, `.md`, `.yml`)
   - Format with Prettier

3. **Prisma schema** (`prisma/schema.prisma`)
   - Format with `prisma format`

### Configuration

Edit `.lintstagedrc.json`:

```json
{
  "*.{ts,tsx}": [
    "eslint --fix",
    "prettier --write",
    "tsc --noEmit" // Add type checking
  ],
  "*.test.ts": [
    "eslint --fix",
    "prettier --write",
    "jest --bail --findRelatedTests" // Run related tests
  ]
}
```

### Bypassing Hooks (NOT Recommended)

```bash
# Skip pre-commit hooks (use with caution!)
git commit --no-verify -m "message"
```

## GitHub Actions CI

### Workflow (`.github/workflows/lint.yml`)

Runs on:

- Push to `main`, `develop`, `feature/**`
- Pull requests to `main`, `develop`
- Manual trigger

Steps:

1. ESLint check (`npm run lint`)
2. Prettier check (`npm run format:check`)
3. TypeScript check (`npm run type-check`)
4. Prisma validation (`npm run prisma:lint`)
5. Build verification (`npm run build`)

### Customizing CI

Edit `.github/workflows/lint.yml`:

```yaml
# Add test step
- name: Run tests
  run: npm test

# Add security audit
- name: Security audit
  run: npm audit --audit-level=moderate

# Add license check
- name: Check licenses
  run: npx license-checker --production --onlyAllow 'MIT;Apache-2.0;BSD-3-Clause'
```

## Editor Integration

### VSCode (Recommended)

1. Install recommended extensions:
   - ESLint (`dbaeumer.vscode-eslint`)
   - Prettier (`esbenp.prettier-vscode`)
   - Prisma (`Prisma.prisma`)

2. Settings applied automatically via `.vscode/settings.json`:
   - Format on save
   - Auto-fix ESLint on save
   - Organize imports

### Other Editors

**EditorConfig** (`.editorconfig`) works with all editors:

- Enforces 2-space indentation
- Unix line endings (LF)
- UTF-8 encoding
- Trim trailing whitespace

## Common Issues

### "ESLint errors on save"

Check VSCode settings:

```json
{
  "editor.codeActionsOnSave": {
    "source.fixAll.eslint": "explicit"
  }
}
```

### "Prettier conflicts with ESLint"

Already handled! `eslint-config-prettier` disables conflicting rules.

If issues persist:

```bash
npm run format  # Format first
npm run lint    # Then lint
```

### "Pre-commit hook fails"

Fix issues before committing:

```bash
npm run lint:fix     # Auto-fix linting
npm run format       # Auto-format
npm run type-check   # Check types
```

### "Too strict, can't commit"

Temporarily adjust rules in `eslint.config.mjs`:

```javascript
// Change errors to warnings
"@typescript-eslint/no-explicit-any": "warn",
"no-console": "warn",
```

## Best Practices

### 1. Fix Issues Early

Run checks during development:

```bash
# Watch mode
npm run dev  # Next.js shows errors in terminal

# Before committing
npm run check-all
```

### 2. Use Type Imports

```typescript
// Good
import type { User } from './types';
import { getUser } from './api';

// Bad (will warn)
import { User, getUser } from './types';
```

### 3. Handle Promises

```typescript
// Good
await fetchData();
void fetchData(); // Fire and forget

// Bad (will error)
fetchData(); // Floating promise
```

### 4. Avoid console.log

```typescript
// Good
console.error('Error:', error);
console.warn('Warning:', warning);

// Bad (will warn)
console.log('Debug:', data);
```

### 5. Use Nullish Coalescing

```typescript
// Good
const value = input ?? defaultValue;

// Less ideal (will suggest ??)
const value = input || defaultValue;
```

## Exemptions

### Disabling Rules

**For one line:**

```typescript
// eslint-disable-next-line no-console
console.log('Debugging');
```

**For a file:**

```typescript
/* eslint-disable no-console */
console.log('File-wide exemption');
```

**For a block:**

```typescript
/* eslint-disable @typescript-eslint/no-explicit-any */
const data: any = {};
/* eslint-enable @typescript-eslint/no-explicit-any */
```

### Ignoring Files

Add to `.eslintignore` or `eslint.config.mjs`:

```javascript
ignores: ['node_modules/**', 'legacy-code/**', '**/*.generated.ts'];
```

## Security Rules (HIPAA Critical)

These rules help prevent security vulnerabilities:

- `security/detect-unsafe-regex` - ReDoS attacks
- `security/detect-eval-with-expression` - Code injection
- `security/detect-possible-timing-attacks` - Timing vulnerabilities
- `security/detect-pseudoRandomBytes` - Weak randomness

**DO NOT disable** these rules without security review!

## Resources

- [ESLint Rules](https://eslint.org/docs/rules/)
- [TypeScript ESLint](https://typescript-eslint.io/rules/)
- [Prettier Options](https://prettier.io/docs/en/options.html)
- [Security Plugin](https://github.com/eslint-community/eslint-plugin-security)
- [Import Plugin](https://github.com/import-js/eslint-plugin-import)

## Maintenance

### Updating Dependencies

```bash
# Check for updates
npm outdated

# Update linting tools
npm update eslint prettier @typescript-eslint/eslint-plugin

# Regenerate Prisma client after schema changes
npm run prisma:generate
```

### Adding New Rules

1. Update `eslint.config.mjs`
2. Run `npm run lint:fix` on codebase
3. Fix remaining issues
4. Commit changes
5. Update this documentation

## Summary

✅ **Automatic on commit** - Husky + lint-staged
✅ **Enforced in CI** - GitHub Actions
✅ **Editor integration** - VSCode settings
✅ **Fully configurable** - Edit config files
✅ **HIPAA security** - Security rule enforcement

Run `npm run check-all` before pushing to ensure code quality!
