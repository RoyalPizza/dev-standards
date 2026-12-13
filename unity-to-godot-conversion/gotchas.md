# Gotchas

Concrete traps hit during the Unicorn Training port. Each cost real time.

## Godot, headless runs
- `--check-only` prints no warnings. Only the warnings-as-errors promotion makes them visible.
- Autoloads don't exist when a `--script` is compiled. Run every `-s` script through `launch.gd`
  ([`godot.md`](../godot/godot.md#headless-scripts)). `--check-only` reporting "Identifier not found:
  <Autoload>" is expected, not a real error.
- A new `class_name` needs an import pass before headless runs see it:
  `godot --headless --editor --quit-after 2000 --path godot`. Otherwise `Could not find type "…"`.
- A parse error leaves a test scene with no script; nothing calls `quit()` and the run hangs forever.
  Always run tests under `timeout`.
- `change_scene_to_file` / a scene router frees `current_scene`. A test that is the current scene hangs
  on its next `await`. Instance the game scene as a child of the test instead.
- `--headless` has no renderer: screenshots need a windowed run.
- A newer editor rewrites `project.godot` (feature string, default keys dropped). Review its diff.
- Check `godot --version` and the installed export templates. Docs lag the real binary.

## GDScript
- Lambdas capture locals by value: `connect(func(): flag = true)` never changes the outer `flag`. Use a
  member variable and a method.
- `CONNECT_ONE_SHOT` disconnects only if the signal fires. An aborted flow leaves it connected and the
  next `connect()` errors. Connect once in `_ready()`.
- `bool(null)` throws. `has_method("get")` is true for every Object. Use typed casts.
- A parameter named `show`, `name`, etc. shadows a Node member; with warnings-as-errors the script
  fails to load, and everything that depends on it silently stops (one case killed room load, battle
  and music at once).
- Names that shadow built-ins or native classes (`exp`, `MenuButton`): rename (`experience`, `PillButton`).
- `get_tree().create_timer(t)` runs while paused by default. Gameplay timers: `create_timer(t, false)`.
- A timer whose callback touches a freed node: parent the timer to that node.
- Input events serialize in `project.godot` as unreadable `Object(InputEventKey, …)` blobs. Generate the
  input map with a script; support several axes per action.

## Godot nodes vs Unity behaviour
- `move_and_slide()` at zero velocity still depenetrates. Unity's `CharacterController` resolves overlaps
  only inside `Move`. Skip `move_and_slide()` when not moving, or actors drift off markers.
- Use Unity's exact collider shape and size for the player. A different shape changes where the player
  stops against furniture.
- Trigger edges: a spawn just inside a trigger may not fire in Unity. Inset sensors 1 px to match.
- `TextureRect` stretch mode 1 is TILE, not SCALE. Use `NinePatchRect` for sliced panels.
- Audio manager must run while paused (`process_mode = ALWAYS`) or pause-menu sounds freeze.
- Fades: play Unity's fade clips; their alpha curves aren't linear.
- Text line pitch differs: tune `line_spacing` (−1 matched Unity TextMesh). Port Unity's own wrapping
  rule if it wraps by character count.
- A Unity object without a renderer (tilemap root) has no draw rank. Rank it explicitly.
- Godot reaches the title ~3 s sooner than Unity after the window opens. Align scenario waits.

## Unity data
- Unity YAML tags break YAML libraries; stripped docs and prefab fileIDs (instance XOR source) need care.
- Old projects may have binary-serialized assets: check each starts with `%YAML`.
- Sprite rects and tk2d regions count y from the bottom. One mistake drew wrong tiles in 117 rooms.
- Field initialisers lie: `Awake`/`Start`/reset methods overwrite them. Use effective values.
- Speed multipliers (e.g. `SPEED_ADJUSTMENT ×100`) applied at some call sites only. Missing one made
  every enemy 100× too slow.
- `Random.Range(int, int)` excludes the max.
- `static` fields persist across scene loads (e.g. facing direction).
- Inspector data can be wrong (a door to a room that doesn't exist). Report it; override in the importer.
- Asset paths move between Unity versions (`Assets/Resources` → `Assets/Prefabs`); tools break.
- C# comment stripping needs a lexer: `//*****` dividers contain `/*`; a regex swallowed 614 lines.

## Windows, harness, shell
- Unity's Input System reads scan codes: synthetic key presses must send scan codes; arrows need the
  extended flag. Mouse harnesses need DPI awareness. Prefer in-engine cheats over OS input.
- Killing Unity mid-run can drop PlayerPrefs. Unity saves live in the registry
  (`HKCU\Software\<Company>\<Product>`): `reg export` before, `reg import` after.
- Centered windows get covered by the terminal; the harness can't always take focus.
- `'''` inside a quoted bash heredoc (`<<'EOF'`) breaks the Git Bash shell. Use a file-write tool or
  `"""` in embedded Python. `\a` in a Python string inside a heredoc becomes a BEL character.
- `ffprobe` has no `-nostdin`; `ffmpeg` needs it in loops.
- Write tool reports with LF line endings.
- Parallel agents in git worktrees work for disjoint tasks; changes to a shared tool conflict on merge.
  Serialize work on shared tools. Remove worktrees and branches when merged.
