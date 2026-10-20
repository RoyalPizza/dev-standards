# Lessons Learned

From the Unicorn Training port (Unity 2D + tk2d → Godot 4.7, 2026-07 to 2026-10). Each row: what
happened, what it cost, what to do instead. The rules in the other files already encode these.

| What happened | Cost | Do instead |
| --- | --- | --- |
| Ported from a stale Unity snapshot; Unity took ~20 more PRs during the port | 4 file-by-file audits, ~95 fixes, rework of UI, input and saves | Pin the Unity commit on day 1; check Unity's log every session; audit each PR as it lands |
| Unity project copied into the port repo | Stale copy, confusion about whether edits were allowed | Reference the owner's repo by absolute path, read-only |
| Viewport guessed from HUD extents (1024×576; real 1136×640) | Every screen re-laid out | Read the camera component |
| Nearest filtering assumed for pixel art (Unity used bilinear) | Project-wide rendering mismatch | Read `filterMode` from the texture data |
| Sound effects played flat (Unity used 3D falloff) | Too loud on phones; found late | Read every AudioSource's settings |
| Input bindings invented | Redone to match Unity | Read the input setup code/asset |
| Rooms and screens hand-built | Wrong room entirely; made-up layouts; all discarded | Generate from scene/prefab YAML from the start |
| Port "improvements" (typewriter text, new title flow, extra keys, Escape menu, erase-deletes) | All reverted | Match Unity first; propose changes separately |
| Behaviour designs written from expectations (chasers, flyers, boss phases) | A day, plus invented movement code | Read every behaviour body before designing |
| ×20 unit scale applied, ×100 speed multiplier missed | Every enemy crawled | Build the tuning table per call site before movement code |
| Values read from field initialisers instead of runtime values | Wrong scores, fire rates, HP | Trace `Awake`/`Start`/reset overwrites |
| Phase plan said vertical slice first; menu came before combat, the extraction phase never ran | Plan ordering useless from day 1 | Keep exit criteria; drop schedules |
| ~4,750-line breadth pass with no committed tests | Bugs found weeks later | Commit a smoke test with every system |
| Ported-code bugs (spells never exploded on hit, roamers never started battles, permanent shield) | Found only by the re-sync audit | Behaviour-level scenarios per mechanic |
| Wrong sprite sets / swapped prefixes for 5 enemies (frozen on frame 0) | Silent until looked at | Assert every actor resolves its animations |
| UI bugs passed every assertion | Several rounds of fixes | Screenshot every UI change; compare with Unity |
| Mouse-driven capture harness | Slow, fragile (scan codes, focus, DPI), held the machine | In-engine screenshots driven by cheats on both engines |
| Test automation built last | Weeks of manual clicking first | Cheats + scenario runner for both engines in week 1 |
| Tests deleted real save files | Data-loss risk | Scratch saves; back up real saves first |
| tk2d tile y read top-down | 117 rooms with wrong tiles across several commits | Overlay-check one room against Unity before generating all |
| Nine extraction tools planned; most never written | Planning time | Write one general YAML parser/dumper first; derive everything from it |
| Skipped the planned tuning-table tool | The 100× speed bug | Write the tuning table even if other tools are cut |
| Ran the game during a "write notes" request | Owner upset | Wrap-up = docs only |
| Tried installing an Android build template to fix an export | Rule broken, command hung | Report the error; the owner installs |
| Quoted a RAM number without checking its screenshot | Unverified data in docs | Verify evidence before writing numbers down |
| Stale environment facts in CLAUDE.md (engine version, paths after renames) | Confusion every session | Re-verify environment facts; update CLAUDE.md on every move/rename |
| Status/handoff doc grew to 480 lines mixing history and status | Hard to read; deleted | One short current-status section; history in git |
| Docs describing Unity weren't updated after the Unity re-sync | Docs contradicted the code; open "rulings" that Unity had already settled | Update the analysis docs as part of every re-sync |
| Sprite-sheet regroup analysis done up front | Not needed for memory (Godot used less RAM than Unity) | Profile first; regroup only where it pays |

## What paid off
- One persistent game host scene with a single per-room reset.
- A typed damage payload instead of `SendMessage`.
- One enemy base + data resources + a handful of behaviour scripts covering 29 species.
- Saves as typed JSON with computed max values; append-only enum ordinals.
- Warnings promoted to errors: caught the original's integer-division and float/int bug classes.
- HUD polling game state every frame: it can't desync.
- Generated rooms/UI with a dry-run coverage report and typed stubs for unported kinds.
- Same cheats and scenario files on both engines; screenshot tours ranked by diff.
- Asset audit tool: re-syncing assets after Unity changes became one command.

## What was overestimated
- Typed `Resource` files for every table: small fixed tables were simpler as const dictionaries.
- Detailed phase schedules and day estimates.
