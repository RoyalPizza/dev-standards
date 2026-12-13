# Parity Testing

Goal: prove a player can't tell the Godot build from the Unity build. Spec comes from Unity data;
screenshots and scenarios confirm. Build this in week 1. Reference implementation:
`D:\local-git\unicorn-training-godot\godot\cheats\`, `godot\tests\`, `docs\test_automation.md`.

## Layers
| Layer | Runs | Purpose |
| --- | --- | --- |
| Logic tests | `godot --headless -s res://tools/launch.gd -- res://tests/test_x.gd` | Pure logic (save, math), autoloads available |
| Smoke scenes | `godot --headless res://tests/x_smoke.tscn` | Real tree, autoloads active, per system |
| Scenarios | scenario runner + plain-text files | Drive the game like a player via cheats |
| Sweeps | scenario commands | Every door, every arena, every room |
| Screenshot tours | same file on Unity and Godot | Visual parity, ranked by diff |

Every test exits non-zero on failure. Run every test under `timeout`.

## Smoke tests
- One per system, committed with the system.
- Drive components by hand for determinism: `set_process(false)`, then call `_process(delta)`
  yourself. A test with no `await` can't be interleaved by engine ticks.
- Anything needing real physics frames goes in a separate smoke scene.
- Data integrity asserts: every id, clip, path, scene and projectile reference resolves. Typo'd paths
  otherwise produce silent, inert actors.
- Known-but-deferred findings print as `KNOWN` lines, not failures.

## Cheats (both engines)
- Debug builds only. Added at runtime by an autoload when `OS.is_debug_build()` and the cheat script
  exists. Every export preset excludes `cheats/*` and `tests/*` (an autoload entry pointing at an
  excluded script breaks the export).
- One entry point: `run(line) -> "ok: ..." | "error: ..."`.
- Same command names and arguments in Unity and Godot. The Godot `cheats/README.md` is the
  cross-engine spec; write the Unity version as a request doc for the owner.
- Minimum set: go to room, set stats, give items/spells, win/kill all, freeze actors, save presets
  (new/mid/end game, ported from Unity's own test saves), input (`hold`/`release`/`tap`/`pointer`
  delivered as real input events), state dump, screenshot.

## Scenario files
- Plain text, one command per line: cheats plus `wait <s>`, `wait_until <cond>`, `expect <cond>`, `shot <name>`.
- Conditions: room, mode, marker near, enemy count, battle won, stats, flags, node exists, text box
  open, no errors.
- Results to `build/test_results/<stamp>/` as `results.md` + `results.json`; exit 1 on any failure.
- Stamp `state` and `shot` with game time and frame so timelines line up across engines.
- After each scenario, reset held input, pointer override and open text boxes.
- The runner's clock keeps running while the game is paused.
- Never touch real save files. Use scratch saves; back up real saves (Godot JSON and Unity PlayerPrefs
  registry: `reg export HKCU\Software\<Company>\<Product>`) before anything that resets them.

## Sweeps
- Doors: walk into every door with real input; check the destination room and arrival marker.
- Arenas/levels: enter, win, leave each one.
- Write a report to `tools/out/tests/`.

## Screenshot tours
- A tool writes tour files (visit every room/arena, `freeze`, `shot`). The same file runs on both games.
- In-engine screenshots at the base resolution, windowed and on screen. No mouse, no OS capture.
- Compare tool pairs shots by name, counts per-channel diffs above a threshold, ranks worst first, and
  writes side-by-side sheets. Accept a few % from roaming actors, animation phase, edge
  antialiasing and font rasterizing. Rank; only big diffs need eyes.
- Random content (wave makeup, spawn points) can't line up: test structure and outcomes, not frames.
- Know the reference's own noise (Unity dev-build overlay, Unity's own logged errors); mask or ignore it.

## Parity pass per screen
Extract the spec from Unity data → capture Unity → build → capture Godot → diff → record the verdict
→ commit. Also compare:
- Motion: record video of both (`ffmpeg -f gdigrab`) and step frames.
- Timing: measure fades/transitions (sample brightness every ~30 ms). Play Unity's fade clips; their
  alpha curves aren't linear.
- Sound: clip, volume, loop, 2D/3D falloff, from data.
- Static state that survives scenes (facing direction, flags) when matching arrival behaviour.

## Look at UI
Assertions miss layout bugs (tiled instead of stretched textures, stretched pills, overflowing rows,
distorted 9-slice corners). Screenshot every UI change. `--headless` has no renderer, so capture
windowed: `get_viewport().get_texture().get_image().save_png("user://shot.png")`.
