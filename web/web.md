# Web Standard

Base: plain web platform. Static HTML pages, vanilla JS, procedural PHP JSON API, SQLite. No frameworks, no build step, no package managers. Language rules: [HTML/CSS](html.md), [JavaScript](javascript.md), [PHP](php.md).

## Project layout
```
project-name/
    public/          web root: the only folder the server serves
        index.html
        css/
            vendor/  vendored stylesheets, never edited
            app.css
        js/
            vendor/  vendored scripts, never edited
            common.js
            <page>.js
        api/
            <area>/<action>.php
    lib/             shared PHP, never served
    config/
        config.example.ini   committed
        config.ini           ignored by git
    data/            database, logs, uploads; ignored by git
    docs/
    start.sh
    start.bat
```
- Nothing outside `public/` is reachable by URL. Shared code, config, data, and setup scripts never go in `public/`.
- `vendor/` code is exempt from these standards.

## Files
- UTF-8, LF line endings.
- Folders and files `kebab-case`: `public/api/users/who-am-i.php`, `public/js/time-entry.js`.
- One page = `<page>.html` + `js/<page>.js`. Same base name.

## Architecture
- Pages are static `.html`. No server-rendered HTML. No PHP in pages.
- Pages get and change data only by calling `public/api/` with `fetch`.
- One endpoint per file: `api/<area>/<action>.php`. Each file does one job.
- Navigation is full page loads. No client-side routing, no single-page app.

## HTTP API
- Request bodies are JSON. Response bodies are JSON, `Content-Type: application/json`.
- `GET` reads only. Anything that changes state is `POST`. Every endpoint checks the method and returns `405` otherwise.
- Success: `200` (or `201` for create) with the data as the body.
- Failure: a real status code with `{"error": "<message for the user>"}`.
    - `400` bad input, `401` not logged in, `403` not allowed, `404` not found, `405` wrong method, `409` conflict (e.g. email taken), `500` server error.
- Never return `200` for a failure.
- Error messages are safe to show to the user. Internal details (exception text, SQL, paths) go to the log only.

## Security
- Validate all input on the server. Client validation is for UX only.
- SQL through prepared statements only. Never build SQL from strings with user data.
- Passwords: `password_hash($password, PASSWORD_DEFAULT)` and `password_verify`. Never trim or change a password before hashing or verifying.
- Compare secrets, tokens, and signatures with `hash_equals`. Never `===`.
- Auth cookies: `HttpOnly`, `Secure`, `SameSite=Lax`, `Path=/`.
- State-changing endpoints are `POST` with a JSON body. Reject requests whose `Content-Type` is not `application/json`.
- Output escaping: JS writes text with `textContent`, never `innerHTML` with data. PHP escapes with `htmlspecialchars` if it ever outputs HTML.
- Secrets live in `config/config.ini`. Never in code, never committed.

## Data
- Database: SQLite, file in `data/`. Use another database only when the project instructions say so.
- Schema changes are SQL files in `lib/schema/`, numbered: `001-users.sql`, `002-time-entries.sql`. Applied in order by `lib/db.php` on open, tracked with `PRAGMA user_version`.
- Table and column names `snake_case`. Tables plural: `users`, `time_entries`.
- Timestamps stored as UTC ISO 8601 text. Convert to local time only in JS for display.

## Settings
- Settings are INI in `config/config.ini`, read with `parse_ini_file(..., true)`. No JSON, YAML, or `.env`.
- `config.example.ini` lists every key with a safe dev value. Keep it in sync.
- Paths in config are relative to the project root. Default data path is `data/`. The app never needs root or `sudo` to run.

## Running
- Dev server: PHP built-in server with `public/` as the web root.
- `start.sh` and `start.bat` in the project root start it and open the browser.

```sh
#!/bin/sh
php -S localhost:8000 -t public
```

## Comments
- Comments explain why, not what.
- No commented-out code.
- `TODO:` comments allowed. Remove them when done.
