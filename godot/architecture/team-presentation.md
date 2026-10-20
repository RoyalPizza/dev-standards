# How We Build Games Going Forward

Lessons from BGP and UT. Applies to Unity or Godot. Details: [architecture.md](architecture.md).

**The idea:** AI can build and test our games, if the game **describes itself as data** and **plays
itself through its own input**.

## Keep doing
- Yotes Console (text commands)
- BattleBot
- Battle data in ScriptableObjects from Sheets
- AI tooling: MCP, scene exports, skills

## 1. Tilemaps
- **Today:** 10–20 STE layers per map (IvoryCity: 462). Objects painted as tiles, then set up by hand.
- **Going forward:**
  - Tilemaps = art + terrain. 5 fixed layers.
  - Objects = placed instances with a unique name.
  - Big art (buildings, big trees) = props, sorted against the player by y. No layer juggling.
  - Everything snaps to the grid, enforced by tools, not by care.
  - One map per scene (one-scene towns kill performance). Maps grouped by area, so a town is still one town.
  - Engine tilemaps, no plugins.

## 2. Walls and walkability
- **Today:** walls are invisible painted prefabs. Art and collision are separate and drift apart.
- **Going forward:**
  - One master walk grid per map. Tiles, collision overrides and objects only *fill* it; everything
    *asks* it: player, NPCs, pathfinding, tests.
  - Painting a wall tile blocks the cell. Tree trunk blocks, canopy doesn't.
  - Every blocked cell explains itself: `why 12 7` → `blocked by tile oak_trunk`.

## 3. Objects
- **Today:** `Obj_NPE` 2,700 lines, `BattleManager` 6,200 lines. UT: ~650 `GameObject.Find`.
- **Going forward:**
  - One small script per kind: door, chest, npc.
  - No NPE event lists. Per-NPC behaviour is a text step script, the same language as cutscenes and tests.
  - References are fields, never names.

## 4. Story changes
- **Today:** whole tile layers toggled by story state.
- **Going forward:**
  - Objects have `active_when <flags>`.
  - Story groups: a named group (`FestivalDecor`) shows/hides everything in it, tiles included.
  - Active = own condition AND every group above it.
  - Each story state is checked.

## 5. Story flags
- **Today:** 698 hand-typed strings. A typo = silently broken progression.
- **Going forward:**
  - Flags live in the Google Sheet like all design data; the import generates the flag list.
  - Unknown flag = error. Bad sheet row = import fails with tab, row, column.
  - A tool proves every flag can be set before it's needed.

## 6. Movement
- **Today:** no pathfinding, two walk systems, fixed routes that stop when blocked.
- **Going forward:**
  - One grid pathfinder per map. One walk implementation for NPCs, cutscenes and tests.
  - Patrols = lists of markers; moving a wall doesn't break them.
  - Blocked: wait 1 s, path around, else keep waiting. Cutscene/test walks time out loudly.

## 7. Cutscenes
- **Today:** 129 timelines, 6 modes, hard-coded ones. 37 incomplete, 7 can't play.
- **Going forward:**
  - Text scripts, one step per line, each step waits for the last.
  - Same commands as tests. Skip is built in.
  - **Open:** game interprets the text, or AI writes code from it? Decide by trial on 3–5 real
    cutscenes, including a heavy parallel one.

## 8. Testing
- **Today:** no world tests. Test Evidence reports "Passed" on a black screen. UT's door test teleports.
- **Going forward:**
  - Tests are goals: `walk_to npc:Mom`, `talk Mom`. The bot presses real inputs.
  - Stuck = fail, with where.
  - A watchdog catches errors, soft-locks and being stuck in walls.
  - Sweeps: every door, NPC, chest, cutscene, arena.
  - One generated test per move.
  - Chapter-by-chapter playthrough. BGP: badge = chapter, `skip-to` milestones = steps inside.
  - Seeded RNG, so every failure can be replayed.

## 9. Map checks
- **Today:** checked by playing.
- **Going forward:** in-engine tools.
  - **Dump:** the map as text + image.
  - **Edit:** from the command line.
  - **Check:** closed, reachable, wired, no soft-locks. Run by hand before map commits.
  - **To try:** a git pre-commit hook that runs the check, so a broken map can't be committed.

## 10. Housekeeping
- Signing keystore + password live in the repo (BGP and UT). Accepted for now because env vars and
  secrets got forgotten over the years. Revisit before release.
- Name things for what they are (BGP spawn points are named after the *other* room).
- Never hand-edit generated files.
- Bootstrap: always boot through the master scene (no direct map launch, for now). A launch option
  warps straight to any map after boot: `--preset chapter_2 --warp ivory_city/market marker:SpawnA`.
  Revisit later.

## Open decisions
- Cutscenes: interpreter vs AI-written code. Trial on 3–5 cutscenes.
- Story groups: agreed for now; revisit on BGP's first maps.
- Chapters: badges for now; refine with `skip-to` milestones.
- Map check as a git pre-commit hook. Trial on one project.
- Bootstrap: launching maps directly.
- Signing keys out of the repo. Before release.

## Order of work
1. Console, RNG, presets
2. Map template + walkability
3. Map dump/check
4. Pathfinder + autopilot
5. Scenarios, sweeps, watchdog
6. Battle bench
7. Cutscene runner
8. Chapter playthrough
