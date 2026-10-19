# PHP Standard

Base: PSR-1 and PSR-12 / PER Coding Style, PHP 8.2+. Rules below extend or override them. Project rules: [Web](web.md).

## Runtime
- Procedural PHP: functions in `lib/` files, loaded with `require_once`.
- No classes, interfaces, or traits. Enums are allowed.
- No Composer, no frameworks, no third-party packages unless the project explicitly lists them.
- Required extensions only: `pdo_sqlite`. Add others only when the project lists them.

## Files
- Every PHP file starts with:
```php
<?php

declare(strict_types=1);
```
- No closing `?>` tag. Nothing before `<?php`.
- `lib/` files are modules: `lib/auth.php`, `lib/db.php`, `lib/log.php`, `lib/config.php`. A module holds related functions only. No code runs when it is included.
- Endpoint files live in `public/api/` and are the only files that run code at the top level.
- Includes use `__DIR__`: `require_once __DIR__ . '/../../../lib/auth.php';`. Never a bare relative path. Never `include` or `require` (without `_once`).

## Naming
- `camelCase`: functions, variables, parameters: `buildAccessToken()`, `$userId`.
- `PascalCase`: enums. Enum cases `PascalCase`: `TokenState::Expired`.
- `UPPER_SNAKE_CASE`: constants.
- Booleans: `is`/`has`/`can`.
- Function names start with their module: `authBuildToken()`, `dbOpen()`, `logError()`, `configGet()`.
- No abbreviations except `id`, `db`, `url`, loop `i`.

## Formatting
- PSR-12: 4 spaces, function braces on their own line, control-flow braces on the same line.
- Always braces on `if`/`else`/`for`/`foreach`/`while`, even single statements.
- Single quotes unless interpolating. Short arrays `[]`.
- Lines < 100 chars.

## Typing
- Type every parameter and return value, including `: void` and nullable `?string`.
- No `mixed` where a concrete type works.
- Arrays with a fixed shape get a PHPDoc shape: `@return array{id: int, email: string}`.

## Constants and data
- `const` at file top. No `define()`.
- No magic numbers or repeated strings: named constants.
- No mutable globals. No `global` keyword. No `$GLOBALS`.
- Config values come from `configGet()`. Never read `config.ini` anywhere else.

## Endpoints
Each endpoint follows this order: includes, method check, read input, validate, do the work, respond.
```php
<?php

declare(strict_types=1);

require_once __DIR__ . '/../../../lib/api.php';
require_once __DIR__ . '/../../../lib/auth.php';

apiRequireMethod('POST');
$input = apiReadJson();

$email = $input['email'] ?? '';
$password = $input['password'] ?? '';

if (!authIsValidEmail($email)) {
    apiRespondError(400, 'Invalid email.');
}

$userId = authLogin($email, $password);
if ($userId === null) {
    apiRespondError(401, 'Invalid email or password.');
}

apiRespond(200, ['userId' => $userId]);
```
- All responses go through `apiRespond()` / `apiRespondError()` in `lib/api.php`. They set the status code and content type, echo JSON, and `exit`.
- No `echo`, `print`, or `header()` in endpoints outside `lib/api.php`.
- Endpoints that need a login call `authRequireUser()` first; it responds `401` and exits on failure.

## Database
- PDO only. No `SQLite3` class, no `mysqli`.
- One way in: `dbOpen()` in `lib/db.php`. It sets `PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION`, `PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC`, and runs `PRAGMA foreign_keys = ON`.
- Prepared statements with named parameters for every query that takes a value.
- SQL lives in the `lib/` module that owns the table. Endpoints never write SQL.
- Multi-step writes in a transaction.

## Errors
- Expected failures (user not found, bad password) return `null` or `false`. Document which in PHPDoc.
- Unexpected failures (database, file system) throw. Don't catch them in `lib/`.
- `lib/api.php` installs one exception handler: log the exception, respond `500` with a generic message.
- No `@` error suppression. No empty `catch`.
- Dev: `display_errors=1`. Production: `display_errors=0`, `log_errors=1`.

## Logging
- All logging goes through `lib/log.php` (`logInfo`, `logWarning`, `logError`), writing to `data/logs/`.
- No `error_log`, `var_dump`, `print_r`, or `echo` for debugging in committed code.

## Tools
- `php -l` on every changed file before committing.

## Comments
- PHPDoc on every `lib/` function: what it does, `@param`, `@return`, what it returns on failure.
- No commented-out code.
