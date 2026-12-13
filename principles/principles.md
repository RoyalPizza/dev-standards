# Principles

How the owner wants software built, in every project. Standards in this repo follow from these;
when a choice isn't covered by a standard, pick the option that fits them best.

## Native, never web

- **No web apps** for desktop tools: no Electron, no browser-in-a-window, no web stack behind a
  native face. Native code and the platform's own APIs.
- (Websites themselves follow [web](../web/web.md); this is about apps.)

## Small and light

- Small on disk, in memory and on the CPU. Given a 2 MB tool and a 120 MB one that do the job,
  the 2 MB one wins. Example: Hanko, a PDF stamping app, is about 2 MB; a general PDF suite is
  hundreds.
- Aim for computers that run well with 4 to 6 GB of RAM. Every app should behave like it's
  sharing a small machine: no idle CPU use (sleep until input), no memory held "just in case".
- No runtime installs: one exe, nothing else to download or set up.

## No excess frameworks or abstraction

- As few dependencies as possible; each one needs a clear reason. Prefer writing the small
  piece ourselves to pulling in a library for it.
- C-style C++ ([cpp](../cpp/cpp.md)): plain structs, free functions, direct native calls. No
  layers of abstraction "for later".

## Purpose-built tools

- One tool, one job, done well. No all-in-one apps.
- Leave features out on purpose. Each feature should serve the job the tool was built for;
  the smaller feature set is part of what keeps the tool fast and small.

## Scripts run anywhere

- Prefer Python 3 for dev scripts (tooling, wrappers, test runners, data processing), so they run
  on Windows and Linux. Use only the standard library where possible, and `pathlib` for paths.
- Preferred, not required. Use something else when it fits better: a script that runs inside an
  engine (Godot `-s` tools are GDScript), build scripts the language standard sets (C++
  `build.bat`/`build.sh`), or a script that needs a platform-only API.
- New scripts follow this. Existing PowerShell or batch scripts don't need rewriting.
- This is about scripts, not shipped apps: apps still follow "No runtime installs" above.

## Looks

- Small doesn't mean plain: see [visual-taste](../themes/visual-taste.md) and the
  [Matsuri](../themes/matsuri.md) theme.
