# Handoff: Game Architecture Discussion

Last session: 2026-10-20. Continue from here.

## What this is
The owner and Claude are designing how our 2D games (Godot going forward, Unity-compatible) are built so
AI can **build** worlds and **test** the game by playing it. Docs in this folder:
- [team-presentation.md](team-presentation.md): short version for showing the dev team while talking.
- [architecture.md](architecture.md) + [world.md](world.md), [map-tools.md](map-tools.md),
  [testing.md](testing.md), [cutscenes.md](cutscenes.md): the detailed version. `architecture.md`
  "Where this comes from" holds the evidence from the BGP/UT surveys.

Projects discussed:
- `D:\yotes-git\BattleGemPonies` (BGP): Unity, STE tilemaps, turn-based, timelines. Most recent game.
- `D:\yotes-git\UnicornTraining` (UT): Unity, tk2d, big sprites, real-time combat.
- `D:\local-git\unicorn-training-godot`: UT's Godot port, almost finished. Has cheats + scenario runner.

## How to run the discussion
- **One topic at a time, one question per message.** Wait for the answer before moving on.
- Give a recommendation, not a survey of options.
- After each answer, update the detailed doc *and* the presentation (keep it short there).

## Decided
| # | Topic | Decision |
| --- | --- | --- |
| 1 | Tilemaps | Tiles = art + terrain, 5 fixed layers. Big art = props (y-sorted entities with cell footprints). Grid style enforced by tools. One map per scene, grouped into areas; preload door destinations. |
| 2 | Walkability | One master `WalkGrid` per map. Tile data, `Collision` layer and entities only fill it; everything asks it. `why x y` explains any cell. |
| 3 | Objects | One small script per kind. NPE event lists replaced by text step scripts (`on_interact = "mom_talk"`). |
| 4 | Story changes | `active_when` on entities + `StoryGroup` nodes; active = own condition AND all parent groups. "For now; adjust when it's time." |
| 5 | Flags / data | Google Sheets is the source for all design data (owner's designer loves it). Import validates and generates `.tres` + `flags.gd`; CSVs + output committed. |
| 6 | Movement | One `AStarGrid2D` pathfinder + one walk implementation. Patrols = marker lists. Blocked: wait 1 s, re-path, else keep waiting; cutscene/test walks time out loudly. |
| 8 | Testing | Goals not recordings; autopilot presses real input. Cheats free in setup, then fair play (`# fair` = no teleport/flags). Watchdog. Battle bench generated from data; BattleBot stays. Chapters = BGP badges, `skip-to` milestones as steps inside. |
| 9 | Map check | Run **by hand** for now. |
| 10 | Keystore in repo | Keep the BGP way for now (env vars/secrets kept getting forgotten). Revisit before release. |
| 10 | Bootstrap | Always boot through the master scene. Launch options warp past menus: `--preset`, `--warp`, `--scenario`. |

## Open (owner wants to decide later)
- **Cutscenes: interpreter (a) vs spec-only, AI writes code (b).** Owner unsure, especially for heavy
  parallel scenes. Trial plan in `cutscenes.md`. Also decides how NPC step scripts run (topic 3).
- **Git pre-commit hook for map check.** New to the owner; very interested. Documented in
  `map-tools.md` with a trial plan.
- **Bootstrap / direct map launch.** Owner wants a deeper talk: games need game data, a player, a
  master scene set up first.
- **Story groups** and **chapters**: agreed for now, refine in practice.
- **Signing keys**: before release.

## Next steps (pick one with the owner)
1. **Bootstrap deep-dive** (owner flagged it as needing a deeper talk): what the master scene sets up,
   how `--warp`/`--preset` hook in, what tests need.
2. **Cutscene trial**: pick 3–5 BGP cutscenes (one heavy parallel, one branching/battle) from
   `D:\yotes-git\BattleGemPonies\Assets\_Yotes\Data\World\Cutscenes\` and `Notes\Cutscenes\Cutscene-Status.md`.
3. **Pre-commit hook trial** on one project.
4. **Apply to UT Godot**: walk grid from `Walls`/`Pits`/`Voids`, autopilot + `walk_to`, door sweep
   that walks instead of teleporting, map check (closed/reachable). Biggest immediate payoff.
5. **Review the presentation** with the owner before it goes to the team.

## Notes
- Topic 7 (cutscenes) and 3 (NPC behaviour) share the step-script runner; keep them consistent.
- The detailed docs still describe option (a) for cutscenes; if (b) wins, rewrite `cutscenes.md` and
  the step-script parts of `world.md`.
