# Cutscenes (Godot 4.x)

Cutscenes are step scripts: plain text, one command per line, run by a cutscene runner using the
same commands as scenario tests. A cutscene is a scenario the player watches.

Why not an `AnimationPlayer` timeline (the Unity Timeline equivalent): timelines place actions at
fixed times, so a walk that takes longer because the path changed desyncs everything after it. AI
can't read or write a timeline well. Steps wait for each other, use the pathfinder, and diff as text.

## Status: open, decide by trial
Agreed: cutscenes are written as text steps. **Not decided**: how they run.
- **(a) Interpreter.** The game runs the text. One runner shared with tests and NPC behaviour; skip
  via each keyword's `finish()`; validated at load; designer edits without code changes.
- **(b) Spec only.** The text is a design doc; AI writes GDScript for each cutscene from it. No
  vocabulary limit; one state machine per cutscene (no `await`); text and code can drift.
- Main worry: cutscenes with many things happening at once. ` &` + `wait_all` may not read well
  for heavy parallel scenes.

**Trial**: port 3–5 BGP cutscenes both ways, including one with heavy parallel action (e.g. several
actors moving with camera and effects) and one with branching or a battle. Compare:
- Unique keywords needed, and how many one-offs were left.
- Whether the parallel scene reads clearly as text.
- Skip end state = watched end state.
- Time for the designer to make a change; how often AI gets a new cutscene right first try.

Rest of this file describes (a); if (b) wins, the step format stays as the spec language.

## Step scripts are also NPC behaviour
The same runner runs entity events: what an NPC does when you talk to it, what a sign or trigger does.
A cutscene is a step script that starts with `lock_input`. Replaces BGP's `Obj_NPE` event lists.

```
# mom_talk (npc Mom, on_interact)
if not met_mom
  say Mom intro_01
  give potion 2
  set_flag met_mom
else
  say Mom idle_01
end
```

## Files
- `res://events/<area>/<event_id>.txt`. One event or cutscene per file.
- Dialogue text lives in the dialogue table, referenced by line id. Never inline text in the script.
- This is an exception to "data as `Resource`": cutscenes are scripts, like scenario files.

## Example
```
# mom_intro
# start: preset chapter_1, map honeydew/kari_house_f1
# end_flags: met_mom
lock_input
walk_to Mom marker:KitchenDoor
face Mom player
face player Mom
say Mom intro_01
say player intro_02
emote Mom heart &
camera pan marker:Window 1.0
wait_all
walk_to Mom marker:Stove
set_flag met_mom
unlock_input
```

## Steps
- Each step runs to completion before the next starts.
- A trailing ` &` starts the step and moves on immediately. `wait_all` waits for every running step.
- Actors are entity ids in the current map, or `player`/`partner`. Unknown ids fail at load.
- Movement steps use the map pathfinder and grid stepping, the same as gameplay NPCs.
- Core vocabulary: `walk_to`, `step <actor> <dir> <n>`, `face`, `say`, `choose`, `emote`, `anim`,
  `wait`, `wait_all`, `camera follow|pan|shake`, `fade in|out`, `music`, `sfx`, `spawn`, `despawn`,
  `set_flag`, `give`, `battle <setup>`, `load_map <map> <marker>`, `lock_input`, `unlock_input`,
  `play <anim_player_node> <anim>`.
- Hand-tuned motion (a dramatic camera move, a VFX burst) is an `AnimationPlayer` animation in the
  map scene, started with `play`. The script stays the backbone.
- Branching: `if <flag expr>` / `else` / `end`, and `choose` results as `if choice == 2`. No loops.
- The runner is a state machine in `_process`. No `await` (see `gdscript.md`).

## Triggers
- Entities and maps start cutscenes: `npc.on_interact = "mom_intro"`, `trigger.on_enter = "..."`,
  `map.on_enter`, each with `active_when`.
- The cutscene sets its own end flags. A trigger whose cutscene's end flags are all set doesn't fire again.

## Skip
- Every step implements `finish()`: jump to its end state (actor at destination, flag set, music
  changed). Skip calls `finish()` on the running step and every remaining step in order.
- The end state of a skipped cutscene must equal the end state of a watched one. The cutscene sweep
  checks this.

## Validation and tests
- **Load check** (part of map check): every cutscene parses; actors, markers, dialogue ids, flags,
  animations and battle setups resolve in the start map.
- **Sweep**: for every cutscene, load its `start` preset and map, trigger it, run at high timescale.
  Expect it finishes, no errors, no stuck walk, and `end_flags` are set. Run again with skip; the state
  dump must match.
- **Shots** (windowed, optional): `shot` after every `say` gives a storyboard of the scene for review.

## Converting Unity Timelines (BGP)
- Order clips by start time. Clips that overlap in time become ` &` steps followed by `wait_all`.
- `NPEActionTalk` → `say`, `NPEActionWalk` → `walk_to`/`step`, `NPEActionCamera*` → `camera`.
- Layer-toggle and stage-instance modes become story groups or `spawn` steps; no layer toggles.
- Hard-coded C# cutscenes are rewritten as step scripts. Anything that can't be expressed as steps
  becomes a new step command, not a special-case script.
