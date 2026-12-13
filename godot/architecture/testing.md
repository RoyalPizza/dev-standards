# Testing and Autoplay (Godot 4.x)

The game tests itself by playing itself. Tests drive the player through the same input actions a
human uses, toward goals ("walk to Mom, talk"), and check the result. Builds on the existing cheat
and scenario system in [`parity-testing.md`](../../unity-to-godot-conversion/parity-testing.md);
read that first.

## Layers
| Layer | What it proves | Runs |
| --- | --- | --- |
| Logic tests | Pure functions: damage math, save round-trip, flag expressions | `-s` through `launch.gd`, ms |
| Smoke scenes | One system with a real tree, ticked by hand | headless scene, seconds |
| Map check | Maps are closed, reachable, wired ([map-tools.md](map-tools.md)) | headless, seconds |
| Battle bench | Every move/spell/item/effect does what its data says | headless scene, generated from data |
| Scenarios | A player can do X: goal commands + expects | headless or windowed |
| Sweeps | Every door, every interactable, every arena, every cutscene | generated scenarios |
| Playthrough | The game can be finished, chapter by chapter | scenario chain via save presets |
| Shots | It looks right | windowed scenarios, compared or eyeballed |

- No GUT or GdUnit4. Every test is a scene or script that exits non-zero on failure.
- Run every test under `timeout`. A parse error leaves a scene with no script that never exits.

## Autopilot
An autoload-free node, added in debug builds by the cheat loader, that turns goals into input.

- **Plays by input only.** It calls `Input.action_press`/`action_release` (with strength for analog)
  on the real actions. The player script keeps polling `Input.is_action_*` and doesn't know the
  autopilot exists. No `if autopilot:` branches in game code.
- **Path following.** Gets a path from `map.path()`, then each physics frame presses the direction
  toward the next waypoint. Grid games press one direction per step and wait for the step to finish.
  Free-movement games steer and skip waypoints with clear line of sight.
- **Stuck detection.** No progress toward the next waypoint for 1.5 s (game time) = fail with
  position, target and a map dump around the player. This is how blocked doors and bad colliders show up.
- **Interaction.** Walks to the nearest reachable interact cell, faces the entity, presses `interact`.
- **Dialogue.** Presses `confirm` until the text box closes; `choose <n>` picks a menu option.
- Only one goal at a time. Goals are commands; the scenario runner waits for them to finish.

## Goal commands
Added to the cheat processor, so scenarios and cutscenes can use them.

| Command | Does | Done when |
| --- | --- | --- |
| `walk_to <target>` | Path to the target (`npc:Mom`, `marker:X`, `door:Y`, `cell x y`) | Standing at it / interact cell |
| `interact <target>` | `walk_to` + face + press `interact` | Something responded (dialogue, menu, state change) |
| `talk <target>` | `interact` + advance dialogue to the end | Text box closed |
| `choose <n>` | Pick a dialogue/menu option | Menu closed |
| `use_door <door>` | Walk through the door with real input | Arrived in the destination map |
| `go <map_id>` | Shortest route over the world graph, door by door | In that map |
| `battle_auto <policy>` | Battle bot plays the current battle | Battle over |
| `pickup_all` | Interact with every item/chest in the map | None left |

- `<target>` must resolve, or the command errors immediately. No guessing.
- Every goal has a timeout (default: path length × expected speed × 3, minimum 5 s).

## What counts as cheating
Allowed in any test: `preset`, `seed`, `timescale`, `god` (outside battle tests), `freeze` (shots only).
Allowed only in setup lines, before the first goal: `room`, `goto`, `pos`, `flag`, `give`.

A scenario marked `# fair` at the top allows only the first list. Playthrough scenarios are `fair`.
The runner rejects forbidden commands in a fair scenario.

## Replays vs goals
- Goals are the main tool. They survive map edits, timing changes and new content.
- Input recordings (`record start|stop <name>` writes per-physics-frame action states) are for
  reproducing one bug exactly. They need the same preset, seed and build. Never keep them as
  regression tests; they break on the first map edit. Turn a fixed bug into a goal scenario.

## Determinism
- One game RNG autoload, seeded by `seed <n>`. No `randf()`/`randi()` in game code.
- Fixed physics tick. `timescale` changes `Engine.time_scale` and `Engine.physics_ticks_per_second`
  together so physics steps stay identical.
- Every failure prints the seed, preset, map and game time. The results file has a one-line repro.

## Watchdog
Runs during every scenario. Fails the run if:
- An error or warning was logged (`no_errors` on by default).
- Nothing changed for 10 s of game time (player cell, map, battle turn, dialogue line, flags): a
  soft-lock.
- The player is on a non-walkable cell (stuck in a wall) or outside the map bounds.

## Sweeps
Generated from data or the map dump; each one is a scenario file plus a summary table in
`tools/out/tests/`.
- **Doors**: for every door, arrive at a reachable marker, `use_door` by walking. Check destination map
  and arrival marker. Replaces teleport-onto-trigger door tests, which only prove wiring.
- **Interactables**: for every interactable in every map, `interact` it from a preset where it should
  work. Expect a response and no errors. Chests: item gained. NPCs: dialogue opened.
- **Explore**: `go` to every map from the new-game preset with all flags set; walk to every marker.
  Catches leaks the static check missed (physics differs from grid).
- **Arenas / encounters**: enter, `battle_auto`, leave; check where the player returns.
- **Cutscenes**: every cutscene from its start preset at high timescale (see [cutscenes.md](cutscenes.md)).

## Battle tests
Combat is tested out of the world, on a **bench**: a scene that builds a battle from data with fixed
stats and a fixed seed.

- **Generated cases.** One case per move/spell/item/ability, generated from the data folder. Adding a
  move adds a test.
- **Per effect class, one hand-written check.** Each effect script (burn, freeze, stat change, heal,
  status) has a test that asserts its exact result. Each generated case then asserts: the move runs
  without errors; damage happened iff the data says it does damage; each attached effect's check
  passes (RNG forced to "effect triggers", crit off).
- **Real-time games (UT)**: the bench is a firing range. Spawn a dummy enemy with known resistances at
  a fixed distance, cast through the real input path (press the spell action), run until projectiles
  despawn. Assert hit, damage, status, knockback, projectile lifetime. Every spell × every level.
- **Turn-based games (BGP)**: the bench is a 1v1 battle with two test ponies. Execute the move via the
  battle menu input path. Every move × a defender per type for effectiveness.
- **Battle bot** for whole battles: policies `first`, `random`, `strongest`, `every_move` (cycles all
  known moves). Runs N seeded battles per encounter; fails on errors, soft-locks (turn count limit),
  or impossible state (HP < 0, dead unit acting). Logs the failing seed.

## Progression: chapter chain
- Split the game into chapters at natural checkpoints (dungeon cleared, badge won).
  - BGP: one chapter per badge. The existing `skip-to` milestones (41 story-ordered presets in
    `AdventureCutsceneSkipCommands.cs`) become steps inside chapters: each is a fair scenario from its
    milestone preset to the next. Refine when building it.
- Each chapter is a `fair` scenario: start from preset `chapter_<n>`, play with goal commands, end by
  checking the chapter's end flags and writing a save as preset `chapter_<n+1>`.
- Run the whole chain for a full playthrough, or one chapter from its committed preset.
- Committed presets are regenerated by the chain, never hand-edited. If a chapter changes, re-run the
  chain from there and commit the new presets.
- The static soft-lock check in [map-tools.md](map-tools.md) runs first; the chain proves it in play.

## Results
- `build/test_results/<stamp>/results.md` + `results.json` + shots, exit 1 on any failure.
- Sweep summaries tracked in `tools/out/tests/` so changes show in diffs.
- One command runs everything headless (`tools/test_all`), another runs the windowed shot scenarios.
