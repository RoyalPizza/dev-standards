# Map Tools: AI Reads, Edits and Validates Maps (Godot 4.x)

AI can't open the editor. It needs a text view of a map, an image view, a way to edit it from the
command line, and a checker that says whether the map is good. All four are GDScript in
`res://tools/` (excluded from exports), run headless.

## Reading: map dump
`godot --headless --path godot res://tools/map_dump.tscn -- <map_id|all>` writes
`tools/out/maps/<map_id>.md`:
- Header: id, size, bounds, cell size, layer list, story group list.
- **Walk grid as ASCII**, one char per cell: `.` walkable, `#` blocked, `~` water, `^` hazard,
  `D` door, `N` NPC, `C` chest, `I` other interactable, `S` spawn marker, `?` unreachable walkable.
  Numbered axes every 10 cells.
- Entity table: id, kind, cell, exported settings that matter (destination, item, dialogue, condition).
- Marker table: name, cell.
- One block per story group: condition, contents, and its diff from the base grid.

Windowed (needs a renderer): `map_dump.tscn -- <map_id> --png` also writes
`tools/out/maps/<map_id>.png`, the map with a walk-grid overlay and entity labels. AI reads the PNG to
judge looks; the ASCII to judge layout.

Dumps are tracked in git, so map changes show up as text diffs.

## Editing: map edit
`godot --headless --path godot res://tools/map_edit.tscn -- <map_id> <commands.txt>` loads the map's
`PackedScene`, applies commands, packs and saves it. One command per line:

| Command | Effect |
| --- | --- |
| `terrain <layer> <set>/<terrain> <x1> <y1> [<x2> <y2>]` | Paint terrain over a cell or rect; Godot picks connecting tiles (`set_cells_terrain_connect`) |
| `tile <layer> <source>:<ax>,<ay> <x1> <y1> [<x2> <y2>]` | Paint an exact tile |
| `erase <layer> <x1> <y1> [<x2> <y2>]` | Clear cells |
| `collision <kind> <x1> <y1> [<x2> <y2>]` | Paint `Collision` overrides (`solid`, `open`, `thin_n`, ...) |
| `place <kind> <id> <x> <y> [key=value ...]` | Instance `res://entities/<kind>.tscn` at a cell with exports set |
| `set <id> key=value ...` | Change an entity's exports |
| `move <id> <x> <y>` / `remove <id>` | Move or delete an entity |
| `marker <name> <x> <y>` | Add or move a marker |
| `new <map_id> <w> <h> <tileset>` | Create a map from the template scene |

- Coordinates are cells. Values are typed by the export's type; bad keys are errors.
- After applying, the tool re-runs the validator and the dump and prints the summary. An edit that
  adds a validation failure exits 1 (the file is still saved so the change can be inspected).
- `.tscn` tile data is packed binary (`tile_map_data`). Never edit it by hand in the text file.
  Entity nodes in the `.tscn` may be hand-edited, but `map_edit` is preferred.
- AI building a map: block it out with `terrain` (ground, walls, water), place doors and markers,
  validate, then decorate (`GroundDetail`, `Overhead`, `Objects`), then entities. Humans polish in the
  editor afterwards; the tools must round-trip editor changes without loss.

## Validating: map check
`godot --headless --path godot res://tools/map_check.tscn -- <map_id|all>` writes
`tools/out/maps/check.md`, exits 1 on any error. Run it before every commit that touches a map,
entity scene, tileset or flag list.

### When it runs
**Decided for now: by hand.** Humans run it before committing map changes; the project's `CLAUDE.md`
tells agents to run it and fix failures before committing.

**To try later: git pre-commit hook.** Git runs `.git/hooks/pre-commit` before every commit; if it
exits non-zero, the commit is refused. That would make a broken map impossible to commit.
```sh
#!/bin/sh
# .githooks/pre-commit
changed=$(git diff --cached --name-only -- godot/maps godot/entities godot/art/tilesets data/sheets)
[ -z "$changed" ] && exit 0
timeout 120 godot --headless --path godot res://tools/map_check.tscn -- all || {
	echo "Map check failed. See tools/out/maps/check.md"
	exit 1
}
```
- Hooks aren't cloned. Commit them in `.githooks/` and run `git config core.hooksPath .githooks`
  once per clone.
- Works on Windows: Git for Windows runs hooks with its bundled `sh`. Needs `godot` on `PATH`.
- Only runs when the commit touches map-related paths; otherwise it costs nothing.
- Checks the working tree, not exactly what's staged. Partial staging can pass or fail wrongly.
- `git commit --no-verify` skips it (for emergencies; agents must never use it).
- Trial: install on one project, live with it for a few weeks, check commit-time cost and false
  failures, then decide.

### Structure
- Scene matches the template: required nodes exist, no extra tile layers.
- Entity ids are unique; ids match the naming rule; entities sit on cell centres (grid games).
- No entity on a blocked cell unless it is itself the blocker.
- Every export reference resolves: scenes, items, dialogue ids, battle setups, flags, sprites.
  Typo'd references otherwise make silent, inert actors.
- Tiles use only the map's tileset; no orphan tile ids.

### Closed
- Flood-fill walkable cells from every spawn marker and door arrival marker. If the fill reaches a
  cell on or outside `bounds`, the map leaks. Report the first leaking cell and the path to it.
- Free-movement maps: same fill on the physics walk grid; `bounds` is the camera limit rect.
- Doors out of the map are the only allowed exits; they're entities, not gaps.

### Reachable
- From each spawn/arrival marker, every door, every interactable's interact cells and every marker are
  reachable. Report unreachable entities and the walk-grid region they sit in.
- Gates (locked doors, element gates, story blockers) split the map into regions. Report the region
  graph: `region A --[gate GateFire needs spell:fire]--> region B`. Unreachable is an error only if no
  gate leads there.
- Run once per story state (each distinct combination of `active_when` results the flag list can
  produce for this map; usually a handful).

### Wired
- Every door's `destination_map` exists and its `arrival_marker` exists in that map.
- Every door has a return path: some door in the destination leads back here (warn, not error, for
  one-way drops).
- World graph: maps as nodes, doors as edges, written to `tools/out/maps/world.md`. Every map is
  reachable from the new-game spawn, given flags.

### Progression (whole game)
- Every flag read (`active_when`, conditions, dialogue branches) has at least one writer.
- Every flag written is read somewhere (warn).
- Soft-lock check: walk the world graph with the flag writers in order; every gate's requirement must
  be obtainable before the gate is needed. Report the first unsatisfiable gate.

## Rules
- Validators read the same data and call the same `is_walkable` and `path` as the game. No
  re-implementation in Python. Python tools are fine for converting from Unity, not for checking.
- Every check failure names the map, the cell or entity id, and what to do.
- Known, accepted problems are listed in `tools/map_check_known.txt` and print as `KNOWN`, not failures.
