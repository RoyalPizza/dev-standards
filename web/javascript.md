# JavaScript Standard (Browser)

Base: MDN JavaScript code style guidelines. Rules below extend or override them. Project rules: [Web](web.md).

## Runtime
- Vanilla JS for current evergreen browsers. No frameworks, no libraries, no TypeScript, no npm, no bundler, no transpiler.
- Plain `<script defer>` files. No ES modules (`import`/`export`).
- Third-party scripts only when the project explicitly lists them. Vendored in `public/js/vendor/`. No CDN links.

## Files
- One script per page: `login.html` → `js/login.js`.
- Code shared by several pages goes in `js/common.js`, loaded before the page script.
- Each page script ends by calling its `setup` on `DOMContentLoaded`:
```js
document.addEventListener('DOMContentLoaded', setup);
```

## Naming
- `camelCase`: functions, variables, parameters.
- `PascalCase`: classes (rare; see Structure).
- `UPPER_SNAKE_CASE`: top-level constants that are fixed values: `const MAX_EMAIL_LENGTH = 254;`.
- Booleans: `is`/`has`/`can`.
- Event handlers: `<element><Event>`: `loginFormSubmitted`, `emailInputChanged`.
- No abbreviations except `id`, `ui`, `url`, loop `i`.

## Formatting
- 4 spaces. Lines < 100 chars.
- Single quotes. Template literals only when interpolating.
- Semicolons always.
- Braces on the same line. Always braces on `if`/`else`/`for`/`while`, even single statements.
- Trailing commas on multi-line arrays and objects.
- Blank line between logical steps inside a function.

## Language
- `const` by default, `let` when reassigned. No `var`.
- `===` and `!==` only.
- `async`/`await` for `fetch`. No `.then()` chains.
- No `eval`, `new Function`, `with`, or `document.write`.
- No changing built-in prototypes.
- No magic numbers or repeated strings: named constants at the top of the file.

## Structure
- Plain functions and plain objects. Classes only for something with real state and several instances.
- Page state in top-level `let` variables in the page script. No global state shared between scripts except what `common.js` defines.
- Keep functions short; one job each. Early return over nested `if`.
- File order: constants, state variables, functions, `setup`, the `DOMContentLoaded` line.

## DOM
- Look up elements by `id` with `document.getElementById`. Look up once in `setup` and store when used more than once.
- Events with `addEventListener`. No `on<event>` properties, no inline handlers.
- Write text with `textContent`. Never `innerHTML` with data from the user or the server.
- Build elements with `document.createElement` or clone a `<template>`.

## API calls
- All `fetch` calls go through one helper in `common.js` that sends/receives JSON and returns `{ ok, status, data }`.
- Always check the result before using data. A `401` sends the user to the login page.
- Show errors in the page. No `alert()`.

```js
async function apiPost(url, body) {
    const response = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    });

    const data = await response.json();
    return { ok: response.ok, status: response.status, data };
}
```

## Logging and errors
- No `console.log` in committed code. `console.error` only in error paths.
- No empty `catch`. No silent failures.

## Comments
- JSDoc (`/** ... */`) on every function: what it does, `@param`, `@returns`.
- No commented-out code.
