# GitHub Repository Standard

Every project repo on GitHub has a description and a good `README.md`. Check both when creating a
repo, when making it public, and when the project changes in a way a visitor would notice.

## Description

- Every repo has one. No empty descriptions.
- One sentence, under about 120 characters. Says what the project is and what it's built with.
  Example: "Small native Windows app for stamping PDFs with initials, signatures, check marks,
  dates and text, without altering the original."
- Specific: name the kind of thing (Git client, 2D engine, rhythm game) and the stack (C++ and
  Dear ImGui, Godot 4.7, PHP and SQLite).
- No filler or jokes ("Meant as a portfolio piece.", "Yohohoho!"), no "my"/"I", no emoji.
- Sentence case, ends with a period.
- Avoid status that goes stale. "On hold" or "prototype" is fine; feature progress belongs in the
  README.
- Set it with `gh repo edit <owner>/<repo> --description "..."`.

## README

- Every repo has a `README.md` at the root. A title alone counts as missing.
- Write it for a visitor on GitHub, not for an agent. Agent rules go in `CLAUDE.md`.
- Base every claim on the repo's code and docs. Run the build and run commands it lists. No
  invented features.
- Plain, short sentences. No marketing language, no emoji.
- Sections, in this order, leaving out any that don't apply:
  1. **Title and intro**: one short paragraph on what it is and why it exists.
  2. **Screenshot**: near the top, for anything with a UI (see below).
  3. **Features**: what it does, as a short list.
  4. **Status**: what works, what's next. Link `TASKS.md` for detail.
  5. **Requirements**: OS, toolchain and versions, submodules.
  6. **Building**: exact commands, including `git clone --recurse-submodules` when there are
     submodules.
  7. **Running / usage**: exact commands, flags, controls.
  8. **Tests**: how to run them.
  9. **Docs**: links to the design docs and standards.
  10. **Credits / third-party**: libraries and assets with their licenses.
- Use relative links inside the repo. For other repos, link their GitHub URL. No local paths
  (`D:\...`, `C:\Users\...`).
- No editor tips ("press ctrl+shift+v to preview").
- A collection repo (examples, sandbox) has a section or table row per subproject, saying what
  each one is and how to run it.
- Update the README in the same commit as a change that makes it wrong.

## Screenshots

- Any app, game or website with a UI has at least one real screenshot near the top of the README.
- Show it doing something: a document open, a scene playing. Not an empty window.
- Take it from a real build. Prefer the app's own `--screenshot` flag. Otherwise capture the
  window with `PrintWindow`, not a screen grab.
- Look at every screenshot before committing it.
- No personal data: only sample or throwaway files and accounts.
- Store them in `docs/screenshots/` (or the repo's existing images folder). PNG for UI, JPG for
  large game scenes. Under about 400 KB each.
- Retake them when the UI changes noticeably.

## Before making a repo public

Review the whole history, not only the current files:

- **Secrets**: keys, tokens, passwords, `.env`, `.pem`/`.key`/`.pfx`, connection strings. Mark
  placeholder secrets as placeholders in the README.
- **Copyrighted material**: commercial music, art, fonts, tabs, manuals, vendor docs. Free assets
  need their license and the credit it requires.
- **Personal data**: databases, logs, personal email addresses in commit authors. Commit with the
  GitHub no-reply address.
- **Size**: large binaries and media.
- Deleting a file in a new commit doesn't remove it from history. Rewrite the history or keep the
  repo private.
- The repo has a description and a README that meet this standard.
