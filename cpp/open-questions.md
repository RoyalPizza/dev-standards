# C++ standard: open questions

Notes from applying [cpp.md](cpp.md) (at 84fc7bb) to Pixeluna, to discuss later. Each is a suggested change, not a rule yet. Delete an entry once it's decided.

## 1. Replacing a file safely

The File I/O section allows the platform API only for memory-mapped files, async I/O and locking. Saving safely needs one more case: write a temp file, then swap it over the real file. C `rename` can't replace an existing file on Windows, so this needs `ReplaceFileW` or `MoveFileExW`. (Flushing to disk works in stdio with `_commit(_fileno(f))`.)

Suggestion: add "or replacing a file safely (write a temp file, then swap it in)" to the platform API exceptions.

## 2. `std::filesystem`

Not mentioned, so the allowlist ("Anything not listed is not allowed") bans it, but every other ban now has a reason. Pixeluna uses it (about 80 calls) and was told it's allowed.

Suggestion: list it under Allowed C++, or ban it with a reason.

## 3. tomlc99 named as the TOML parser

"TOML uses a vendored parser (tomlc99)" reads as a requirement. Pixeluna uses tomlc17, the same author's newer library.

Suggestion: "for example tomlc17".

## 4. Build examples

- The examples compile only `src\` with `/W4 /WX`. A project with vendored source (Dear ImGui, tomlc17) needs that code compiled separately at `/W0`, and its headers included with `/external:I` and `/external:W0`, or warnings in vendored code fail the build.
- "Every `.cpp` under `src`" doesn't fit a project with more than one program (Pixeluna builds an editor and a CLI from the same `src\`).

Suggestion: show the vendored-code step, and add "list the sources per program when a project builds more than one".

## 5. Enum members that collide with `<windows.h>`

`CONSTANT_CASE` enum members can hit Windows macros: `ERROR`, `DELETE`, `IN`, `OUT`, `min`, `max`. Pixeluna's `YotesLogLevel::ERROR` didn't compile and became `LOG_ERROR`.

Suggestion: one line saying to prefix members that would collide.

## 6. Program output in command-line tools

"No direct `printf` … outside the logging module" also catches a CLI's normal results ("Added object hero"), which scripts read and which aren't log messages. Pixeluna routes them through an output function in the logging module.

Suggestion: say that program output also goes through the logging module (an output function), or that it's exempt.

## 7. Tests that report every failure

"Plain functions using `assert`" stops at the first failure. Pixeluna's UI tester runs scripts, reports every check and exits non-zero, which keeps to "no frameworks" but isn't `assert`.

Suggestion: "plain functions that `assert` or report failures and exit non-zero".
