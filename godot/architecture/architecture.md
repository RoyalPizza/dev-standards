# Game Architecture for AI Building and Testing (Godot 4.x, 2D)

How we structure 2D games so AI agents can **build** worlds and **test** the game by playing it. The
design targets Godot, but the ideas work in any engine. It was written from Unicorn Training (UT: big
sprites, real-time combat) and Battle Gem Ponies (BGP: grid tilemaps, turn-based battles, cutscenes).

| File | Contents |
| --- | --- |
| [world.md](world.md) | Map structure: tile layers, entities, collision, walkability, story groups, navigation |
| [map-tools.md](map-tools.md) | How AI reads, edits and validates maps (closed, reachable, wired) |
| [testing.md](testing.md) | Test layers, autopilot, goal commands, sweeps, progression, battle tests |
| [cutscenes.md](cutscenes.md) | Cutscenes as step scripts that share the test command vocabulary |
| [team-presentation.md](team-presentation.md) | For people: what we did in BGP/UT, what hurt, how we build going forward |
| [handoff.md](handoff.md) | Discussion state: decided, open, next steps |

Code style: [`../godot.md`](../godot.md), [`../gdscript.md`](../gdscript.md). Existing test
infrastructure: [`../../unity-to-godot-conversion/parity-testing.md`](../../unity-to-godot-conversion/parity-testing.md).

## The problem in one line
AI can't look at a scene and know it's good, and it can't play the game. Fix both by making the game
**describe itself as data** and **play itself through its own input**.

## Core decisions
1. **Tilemaps are art and terrain. Gameplay objects are scene instances.** No painting prefabs
   through tiles (BGP's STE `TS_Prefabs` layers). See [world.md](world.md).
2. **One walkability function per map.** Player movement, NPC movement, the pathfinder, the
   autopilot and the validator all ask the same question in the same way. If they disagree, tests
   prove nothing.
3. **Every entity has a stable id** (its unique node name in the map). Tests, cutscenes, saves and
   validators refer to entities by id, never by position or by node path.
4. **Maps are checked by tools, not by eye.** Closed, reachable, wired and referenced, checked headless,
   with a text and image dump so AI can see them. See [map-tools.md](map-tools.md).
5. **Tests are goals, not recordings.** `walk_to npc:Mom` then `interact`, solved by a pathfinder and
   carried out by pressing the same input actions a player presses. Input recordings are only for
   reproducing bugs. See [testing.md](testing.md).
6. **One command vocabulary.** Cheats, scenario tests, cutscenes and the autopilot share one set of
   commands (`walk_to`, `face`, `interact`, `say`, `set_flag`, ...). A cutscene is a scenario the
   player watches. See [cutscenes.md](cutscenes.md).
7. **Determinism first.** One seeded RNG, fixed physics tick and timescale control from day one. A
   failing run must be repeatable from its seed and start preset.
8. **Google Sheets is the source for design data** (flags, items, moves, abilities, dialogue,
   encounters). See "Data pipeline" below.
9. **No third-party test framework** (GUT, GdUnit4). Plain headless test scenes, the cheat processor
   and the scenario runner cover it, and they work the same in Unity.

## Bootstrap
- The game always boots through its master scene (game data, player, autoloads). No launching a map
  scene directly, for now; revisit later.
- Launch options jump past menus once boot finishes: `-- --preset <name> --warp <map_id> <marker>`,
  plus `--scenario <file>` to run a test. They call the same cheat commands as the console.
- Debug builds only, like all cheats.

## Data pipeline
The designer edits tables in Google Sheets; the game never reads the sheet directly.
- `tools/sheets_import` downloads each tab as CSV to `data/sheets/<sheet>/<tab>.csv`, then generates
  `.tres` resources and code lists (`res://data/flags.gd`) from them.
- Validates while importing: unique ids, required columns, typed values, every reference resolves
  (move → effect, encounter → pony, flag names). A bad row fails the import with sheet, tab, row and
  column.
- CSVs and generated files are committed: data changes show as diffs; builds and tests never need
  sheet access.
- Generated files are never hand-edited. Fix the sheet, re-import. Re-imports are byte-identical.
- Maps, entities and step scripts are not sheet data; they live in the project.

## Build order for a new game
1. Command processor + logger + seeded RNG + save presets (day 1).
2. Map scene template (layers, `Entities`, `Markers`) + walkability function.
3. Map dump + map validator, run on every map change.
4. Walk grid + pathfinder + autopilot (`walk_to`, `interact`).
5. Scenario runner with goal commands, door and interactable sweeps.
6. Battle test bench generated from data.
7. Cutscene runner on the same commands.
8. Progression chain: chapter scenarios linked by save presets.

## Where this comes from
Evidence from surveying the Unity projects (BGP `D:\yotes-git\BattleGemPonies`, UT
`D:\yotes-git\UnicornTraining`) and the UT Godot port (`D:\local-git\unicorn-training-godot`).

### Keep
- **BGP Yotes Console**: ~60 commands (`warp-to-location`, `skip-to`, `win`, `cutscene`, `debug-save`).
- **BGP BattleBot** (`Code\Debug\BattleBot.cs`): auto-plays battles from 13 profile assets.
- **BGP battle data**: 369 moves, 429 move effects (60 effect classes), 117 abilities, 609 battle
  setups as ScriptableObjects, pulled from Google Sheets.
- **BGP AI tooling**: editor MCP server (timelines, NPEs), `Tools\scene_data_extract.py` scene exports,
  24 `bgp-*` Claude skills, Test Evidence system.
- **UT cheats + scenario runner**: same text commands on Unity and Godot, results as md/json, exit codes.

### Tilemaps (BGP)
- Super Tilemap Editor on all 83 world scenes; no Unity Tilemaps. ~1,000 tileset/brush assets.
- One `TilemapGroup` per map/interior, ~10–20 layers each. HoneydewSprings: 6 groups, 100 layers.
  IvoryCity: 30 groups, 462 layers.
- Layer naming `TS_<Tileset> <Purpose> (<Role>)`. Roles: Base, Decor, Cover, Overhead, Step Effects;
  gameplay `TS_Prefabs Walls/Triggers/Paths/NPEs/Coasts (GameObjects)`; story `TS_Special <state>`;
  cutscene stages `CS_<Name>`.
- `TS_0Prefabs` tileset: 64 tiles → 88 prefabs (Wall, Door_, SpawnPoint_, NPC_, NPE_, Chest_,
  Wild_Encounter, TM_Cut/Push/...). Instances renamed `Name [x, y]`.
- STE tile parameters unused; per-tile behaviour on a `TileProperties` MonoBehaviour.
- 18 scripts reference STE types; serialized `STETilemap` refs in cutscene actions block removal.
  Conversion plans exist in `Notes\Design\STE-To-Unity-Tilemaps-Conversion-Plan.md`.

### Walls and walkability
- BGP: STE layers have no colliders. Walls are painted `Wall` prefabs (tag + 0.1 box). Movement checks
  via `Act_Probe` trigger one tile ahead, tags → `TileType`, `Obj_Wall.disabledDirection` for thin walls,
  `PathManager` for occupancy.
- UT: rooms built from small wall pieces; tag counts across rooms: Wall 1,858, WallB 1,304, Pit 607,
  Void 518. Behaviour chosen by tag and by object-name substring.
- UT Godot: tiles carry no collision; walls are generated `StaticBody2D` boxes.

### Objects
- BGP `Obj_NPE`: 2,684 lines, ~10 entity types, Startup/Idle/Interact/Trigger event lists, ~25
  condition types, ~60 `NPEAction` types. `BattleManager`: 6,220 lines. 297 TODO/FIXME/HACK.
  `Notes\Design\Tech-Debt-Triage.md` lists the giant managers and duplicate walk code.
- UT: ~650 `GameObject.Find` calls; damage/status partly chosen by object-name substrings;
  `Globals` static class ~1,500 lines, ~150 fields.

### Story state
- BGP: `AreaManager.tilemapToggles` shows/hides layers by condition lists (`TS_Special Mom_0..4
  Badges`). 698 overworld events as strings in `OverworldEvents.csv`.
- UT: flags and progress as fields on `Globals`, saved to PlayerPrefs.

### Movement
- BGP: no pathfinding (`Act_NPC_Pathfinder.cs` is empty). `NPEActionWalk` and `NPEActionWalkNew`
  overlap. Waypoint walks are a fixed Manhattan "Z" route; blocked = log error and stop.
- UT (both engines): none. Enemies pick a random direction and reverse on bump.

### Cutscenes (BGP)
- 129 `.playable` timelines. Custom tracks `NPEActionTrack` (wraps `NPEAction`), `TileAnimTrack`,
  `TrainTrack`. `NPEActionCutscene` has six modes. Hard-coded C# cutscenes in
  `World\SceneSpecific\Cutscenes_HardCoded\`.
- `Notes\Cutscenes\Cutscene-Status.md`: 59 open cards, 37 incomplete, 7 can't play.

### Testing
- Neither Unity project has Unity Test Framework tests.
- BGP Test Evidence: JSON step paths over MCP. Runbook traps: `result.json` says `Passed` while still
  running; wrong spawn point → black screen but all steps "Passed"; spawn points named after the room
  you come *from*; recorder slow-motion under 30 fps.
- UT: scenario runner on both engines. Godot `test doors` teleports onto each door (proves wiring, not
  walkability); `test objects`/`test drops` never built. No closed/reachable checks.
- UT Godot: `room_import.py` validates conversion; `world_smoke.gd` checks generated rooms load.

### Other
- UT repo root holds `keystore_password.txt` and the Android signing keystore. Decision: keep doing
  it the BGP way for now (secrets/env vars were forgotten over the years); revisit before release.
  Known risk: anyone with repo access can sign builds as the app.
- UT play mode must start from MainMenu; BGP `GetNPEFromAnyMap` misses unloaded sub-maps.

## What this changes in current projects
| Project | Change |
| --- | --- |
| UT Godot | Add walk grid from `Walls`/`Pits`/`Voids` physics, autopilot, `walk_to`. Change `test doors` to walk instead of teleport. Add map validator (closed, reachable). |
| BGP (when ported) | Collapse ~15 layers per map to the fixed set. Turn painted prefab tiles into entity instances. Turn `TS_Special` layer toggles into story groups. Turn timelines into step scripts. One map per scene, not 30 groups in one scene. |
