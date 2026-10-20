# Unity → Godot Conversion (Godot 4.x, 2D)

The process for porting a finished Unity 2D game to Godot so a player can't tell the two builds
apart. Derived from the Unicorn Training port (`D:\local-git\unicorn-training-godot`, tk2d →
Godot 4.7). Companion files in this folder:

| File | Contents |
| --- | --- |
| [unity-data.md](unity-data.md) | Reading Unity's YAML: scenes, prefabs, sprites, animations, tilemaps, UI, units |
| [parity-testing.md](parity-testing.md) | Proving parity: cheats, scenario files, sweeps, screenshot tours, smoke tests |
| [builds.md](builds.md) | Mirroring Unity build profiles as export presets; Android, iOS, size, RAM |
| [gotchas.md](gotchas.md) | Concrete traps: Godot, headless runs, Unity data, Windows, shell |
| [lessons-learned.md](lessons-learned.md) | What went wrong last time and what to do instead |

Code style: follow [`../godot/godot.md`](../godot/godot.md) and [`../godot/gdscript.md`](../godot/gdscript.md).
This file adds only port-specific rules.

## Ground rules
- **The Unity project is read-only.** Never modify, create, delete or move anything in it, for any
  reason. Keep it outside the port repo and reference it by absolute path. Never copy it into the repo.
- Running Unity in the editor or batchmode writes `Library/`, `Logs/`, `Temp/` into the project. Use the
  owner's existing builds instead. If a Unity build or Unity-side feature (cheats, tester) is needed,
  write a request doc in the port repo for the owner.
- **The current Unity project is the spec** for everything a player can perceive: design, features,
  input bindings, UI text, layout, timing, sound, build settings. Internals may differ.
- Never ask "keep the port's version or match Unity?". Match Unity. Port "improvements" are bugs.
- **Fix broken code. Don't implement missing code.** Unity code that is wrong gets fixed and logged in
  the bug register. A feature Unity never implemented goes in the deferred list, not the code.
- A Unity bug a player would notice (glitch, crash, soft-lock) is fixed, logged, and flagged to the owner
  for a ruling. Record the ruling; never raise it again.
- Report build failures with the exact error. Never install SDKs, templates or packages to make a build
  pass. The owner installs.
- No git remote; never push. Commits are fine.
- Windowed test runs stay on screen. Never move windows off screen.
- "Write notes / handoff" means docs only: no games, tests, builds or measurements.

## Repo layout
```
project-name/
    godot/        Godot project only (scenes, scripts, resources, assets)
    tools/        Python conversion/test tools; resolve paths from __file__
    tools/out/    tool reports, tracked
    docs/         Unity analysis + port plan
    build/        exports and test results, gitignored
    CLAUDE.md     binding rules for agents
```
- Gitignore `__pycache__/` and `build/` before the first tool run.
- Generated files (rooms, UI scenes, SpriteFrames, dialogue data, name manifests) are never hand-edited.
  Change the tool and re-run. Re-runs must be byte-identical.

## Phase 0 — Pin the spec (day 1, before anything else)
1. Record the Unity commit the port is built from in `docs/README.md`. Ask the owner whether Unity is
   still changing.
2. At every session start: `git -C <unity> log --oneline <pinned>..HEAD`. If anything landed, audit it
   (see "Re-sync" below) before new work.
3. Check the engine: `godot --version` and installed export templates. Write the real version in
   CLAUDE.md. Never trust a version string in a doc.
4. Check every asset is text YAML: each `.prefab`/`.unity`/`.asset` must start with `%YAML`. Binary
   assets are a blocker; ask the owner to re-serialize (Force Text) in Unity.
5. Get a runnable Unity build (development build) from the owner.

## Phase 1 — Analysis (describe Unity; don't plan yet)
Write `docs/` describing what Unity *is*. One doc per area. Useful docs, in order of value:
1. **Code inventory**: every script, line count, purpose, duplication.
2. **Settings read from data**: camera native resolution and pixels-per-unit, texture `filterMode`,
   audio source settings (2D/3D, rolloff), input bindings, frame-rate cap, build profiles. Never guess
   any of these.
3. **Inspector-only data**: values that live only in scene/prefab YAML (door destinations, chest
   contents, NPC setup, dialogue ids, audio clip assignments). Invisible in C#; required.
4. **Units hazard table**: every speed/distance and which multipliers apply at that call site.
5. **Effective values**: what actually runs after `Awake`/`Start`/reset methods overwrite field
   initialisers. Document the effective value, never the initialiser.
6. **Pre-existing bugs**: location, effect, proposed fix/keep. Becomes the bug register.
7. **Dead/unreachable content**: becomes the deferred list.
8. **Unity-semantics dependencies** that need redesign, not translation (see "Idioms" below).
9. **Concept map**: Unity idiom → Godot equivalent.
10. **Open questions for the owner**: platforms, touch, demo/Lite builds.

Read every behaviour body before designing systems. Never infer behaviour from class names.

Skip: day estimates, phase schedules, hand-authoring trackers, designs for tools nobody will write.

## Phase 2 — Decisions (`docs/plan/00_decisions.md`)
Lock these, with one line of why each:
- GDScript only.
- **1 Godot unit = 1 pixel.** Unity position × PPU, y flipped. Sprites import 1:1.
- Base viewport = Unity camera native resolution; stretch mode matching Unity's scaling.
- Texture filter = Unity's `filterMode`.
- One persistent game host scene with rooms/levels swapped as children; fades as an overlay. Per-room
  reset becomes an explicit contract.
- Split Unity's god objects into a few focused autoloads (≤6). Data tables become typed `Resource` files.
- Saves: typed JSON with atomic write (`.tmp` + rename). Enum ordinals in saves are append-only.
- Rooms and screens are **generated** from Unity YAML, never hand-built.
- Debug cheats exist only in debug builds; every export preset excludes `cheats/*` and `tests/*`.
- Demo/Lite builds: a custom feature tag, not a copied settings snapshot.

## Phase 3 — Tooling (before gameplay code)
Build in this order. Details in [unity-data.md](unity-data.md).
1. **Unity YAML parser + layout dumper** (scene/prefab → positions in Godot px, draw order, Inspector
   values, JSON + Markdown report). Every other tool builds on it.
2. **Asset import + asset audit**: copy art/audio/fonts with snake_case names; audit maps every Unity
   asset to its `res://` path and compares bytes/pixels. Must be all-match. Re-run after every re-sync.
3. **Sprite/animation converter**: Unity sprites + `.anim` → `SpriteFrames`, plus a name manifest.
4. **Animation contract report**: clips in data vs names played in code (played-but-missing = bugs).
5. **Tuning table**: every speed/distance per call site, converted to px.
6. **Room/level importer** and **UI scene generator** from the layout dump.
7. **Dialogue/text extractor** with a `--check` that fails when stale.

## Phase 4 — Test harness (week 1, not last)
Build the cheats + scenario runner in Godot and write the matching spec for the Unity side for the
owner. Same commands, same plain-text scenario files, in-engine screenshots. Details in
[parity-testing.md](parity-testing.md). This is what proves parity; build it before the systems it tests.

## Phase 5 — Port
- Vertical slice first (one room, player, one enemy, HUD), then breadth.
- Commit a smoke test with every system. No system lands untested.
- Generate every room and screen; port behaviour into typed scripts and data resources.
- Assert data integrity at test time: every id, clip, path and scene reference resolves.

## Phase 6 — Parity pass
Per screen and per mechanic: extract the spec from Unity data → capture Unity → build → capture Godot →
diff → record the verdict → commit. Cover layout, art, text, motion (video), timing (measured) and
sound (clip, volume, loop, falloff). Look at every UI change in a screenshot; assertions miss layout bugs.

## Phase 7 — Builds and devices
Mirror every Unity build profile as an export preset. Test on a real phone before calling it done.
Details in [builds.md](builds.md).

## Re-sync (whenever Unity changes)
1. `git -C <unity> diff -w <pinned> HEAD --stat`; group the changes by area.
2. Re-run the asset audit.
3. Audit each changed file against the port: one row per change, verdict MATCH / MISMATCH /
   NOT_PORTED / N/A, with the Godot file:line and the fix.
4. Fix the mismatches, update the docs that describe Unity, move the pinned commit.
5. Watch for moved paths (e.g. `Assets/Resources` → `Assets/Prefabs`); tools with hard-coded paths break.

## Unity idioms to replace (never translate)
| Unity | Godot |
| --- | --- |
| `GameObject.Find("name")`, `(Clone)` suffix lookups | `@onready`, `@export` refs, explicit state |
| `SendMessage("Hit")` | Typed call or signal with a typed payload (e.g. `DamageInfo`) |
| Z position as a visibility flag | `visible` |
| Z / sorting as draw order | `z_index`, y-sort |
| `if (!paused)` in every script | `get_tree().paused` + `process_mode` |
| Polling `IsPlaying()` across frames | `animation_finished` |
| `Resources.Load(path)` | `preload` / validated `load()`; check every id at startup |
| PlayerPrefs | Typed JSON save |
| Loading-scene round trip | One scene router in the host scene |
| Strings as ids, names built by concatenation | Enums; `&"name"` constants; lookup tables |
| `Random.Range(int a, int b)` (max exclusive) | `randi_range(a, b - 1)` |
| `OnTriggerStay` | Tracked overlap state or `has_overlapping_*` |
| `CharacterController.Move` | `move_and_slide()`, skipped when velocity is zero |

## Units
- Godot px = Unity units × PPU. Read PPU per texture (`spritePixelsToUnits`); it can differ.
- Screen: `gx = W/2 + (x - cam_x) * ppu`, `gy = H/2 - (y - cam_y) * ppu`. Room-local: `(x * ppu, -y * ppu)`.
- Every speed/distance from C#: × PPU, after checking which extra multipliers apply **at that call
  site**. Never copy a speed between scripts.
- Measure movement in both builds (px per second per gait) and record it in the tuning table.
- Match Unity's frame-rate cap (`application/run/max_fps`). Per-frame logic tuned for another rate
  feels different.

## Warnings as errors
Promote these GDScript warnings to errors in `project.godot`. Each maps to a real shipped bug class:
`integer_division`, `narrowing_conversion`, `shadowed_global_identifier`, `shadowed_variable`,
`shadowed_variable_base_class`, `unused_variable`, `unused_local_constant`, `unused_signal`,
`unreachable_code`, `standalone_expression`, `confusable_identifier`, `int_as_enum_without_cast`.
Fix by restructuring (`floori(a / b.0)`) or `@warning_ignore("name")` with the intent on record.

## Docs to keep in the port repo
- `docs/` — Unity analysis (descriptive). Update it on every re-sync.
- `docs/plan/00_decisions.md`, `01_architecture.md`, bug register, deferred list, builds + current
  status. Keep current status short: one section, history lives in git.
- `CLAUDE.md` — binding rules, commands, environment facts. Update it on every move or rename.
