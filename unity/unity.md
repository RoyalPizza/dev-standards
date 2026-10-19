# Unity Standard

## Project layout
```
project-name/
    unity/         the Unity project (Assets/, Packages/, ProjectSettings/ live here)
    docs/          design notes and documentation
```
- Open `unity/` in Unity Hub, not the repo root.
- Docs go in `docs/`, not inside `unity/`. Older projects call this folder `Notes/`; rename it to `docs/` when touched.

## Scenes
- Keep scenes small. Hard limit: 10 MB per `.unity` file.
- `MasterScene` is the root controller of the entire game. It loads first and stays loaded until the game shuts down. Never unloaded.
