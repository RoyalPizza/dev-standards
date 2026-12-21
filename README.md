# Standards

Standards for how AI agents should build things in my projects: mostly code, but also anything else that benefits from a written-down way of doing it.

Each standard is a set of instructions for an AI coding agent. It is not documentation for people. The goal is that every project, and every agent working on it, does things the same way.

## Standards

| Standard | Scope | Status |
| --- | --- | --- |
| [Principles](principles/principles.md) | How all software is built: native not web, small and light, few dependencies, purpose-built tools, Python for scripts | Draft |
| [Git](git/git.md) | Attribution: no AI co-authors or footers in commits, PRs or code (all projects) | Draft |
| [GitHub](github/github.md) | Repo description, README contents and screenshots, review before making a repo public (all projects) | Draft |
| [Godot](godot/godot.md) | Project layout, headless scripts (Godot 4.x) | Draft |
| [GDScript](godot/gdscript.md) | GDScript style, typing, script layout, nodes, update loops, signals (Godot 4.x) | Draft |
| [Godot architecture](godot/architecture/architecture.md) | 2D game architecture for AI building and testing: maps, walkability, map tools, autoplay testing, cutscenes | Draft |
| [Unity](unity/unity.md) | Project layout, scenes | Draft |
| [C# (Unity)](unity/csharp.md) | C# style, typing, script layout, GameObjects, update loops, events (Unity) | Draft |
| [Unity → Godot conversion](unity-to-godot-conversion/unity-to-godot-conversion.md) | Porting a Unity 2D game to Godot 4.x: process, Unity data, parity testing, builds, gotchas, lessons | Draft |
| [C++](cpp/cpp.md) | C-style C++: allowed C++ subset, structs + free functions, switch dispatch, script-only builds | Draft |
| [Themes](themes/themes.md) | Colour themes for desktop apps (Dear ImGui); [Matsuri](themes/matsuri.md) is the default; [visual taste](themes/visual-taste.md) for inspiration | Draft |
| [Web](web/web.md) | Web project layout, architecture, HTTP API, security, data, settings, running | Draft |
| [HTML/CSS](web/html.md) | HTML markup, page skeleton, classless CSS base + app.css | Draft |
| [JavaScript](web/javascript.md) | Vanilla browser JS, no build: style, DOM, API calls | Draft |
| [PHP](web/php.md) | Procedural PHP (PSR style): endpoints, PDO/SQLite, errors, logging | Draft |

## Using a standard

Point the project's agent instructions (`CLAUDE.md`, `AGENTS.md`, etc.) at the standards it should follow, either by copying the file into the project or by referencing it.

## Repository layout

```
dev-standards/
├── README.md        # This file: what the repo is and an index of standards
└── <topic>/         # One folder per topic, e.g. godot/
    └── <name>.md    # One file per standard, e.g. gdscript.md
```

Supporting files (scripts to copy into projects, images) sit next to the standard that uses them, e.g. `godot/launch.gd`. A large topic can use subfolders, e.g. `godot/architecture/`.

Folders are `kebab-case`. Standard files are `kebab-case.md`.

Exceptions, always all caps: `README.md`, `TASKS.md`, and any name a tool requires (`CLAUDE.md`, `AGENTS.md`). No other file is all caps.

## Writing a standard

Standards are read by AI, so optimize for that:

- **Terse.** Short imperative rules grouped under headings. No intros, rationale, or filler.
- **Unambiguous.** One way to do each thing. "Either is fine" is not a rule.
- **Examples only when needed.** Add a short code snippet only when the text alone could be misread.
- **Official baseline first.** Start from the upstream style guide (e.g. Godot's docs), then add or override with our rules inline.
- **Explicit prohibitions.** Say "No X" plainly when something is banned (e.g. "No `await`").

## Changing a standard

Edit the file directly. Existing projects don't need to be rewritten. Apply changes to new work and to code as it's touched.
