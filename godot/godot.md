# Godot Standard (Godot 4.x)

## Project layout
```
project-name/
    godot/         the Godot project (project.godot lives here)
    docs/          design notes and documentation
```
- `res://` is `godot/`. Nothing outside `godot/` is imported by Godot.
- Docs go in `docs/`, not inside `godot/`. Older projects call this folder `Notes/`; rename it to `docs/` when touched.

## Headless scripts
- Godot compiles a `-s` script before it adds the autoloads, so any script that names an autoload
  (or a class that does) fails to compile.
- Every `-s` script runs through [`launch.gd`](launch.gd), copied to `res://tools/launch.gd`:
  `godot --headless --path godot -s res://tools/launch.gd -- res://tests/data/data_check.gd`.
  It waits a frame, then becomes the named script (`_initialize`, then `_process` each frame).
- The script extends `SceneTree`. Its own args are `OS.get_cmdline_user_args().slice(1)`.
- Exit with `quit(code)`; non-zero on failure.
