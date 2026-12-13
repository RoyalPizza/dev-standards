# Cutscenes (Godot 4.x)

Cutscenes are GDScript: one script per cutscene, extending a small `Cutscene` base class. Its steps
are an `enum` run by a state machine in `_process`.

Why not text steps: a text format reads well for a simple scene, but every complex cutscene ends up
as a text file that's a pain to work with, plus an interpreter to keep in sync. Both were built and
tried in BGP; code won. Why not an `AnimationPlayer` timeline: timelines place actions at fixed
times, so a walk that takes longer desyncs everything after it, and AI can't read or write one well.

## Rules
- One script per cutscene: `res://<area>/cutscenes/<name>_cutscene.gd`, `extends Cutscene`.
- One script per moment the player sees, however it's triggered or split up.
- Steps are an `enum Step`. No step rows (`[seconds, Callable]`), no text steps, no `await` chains,
  no `AnimationPlayer` timeline driving the scene.
- Steps call the game directly: an actor's mover, the camera, audio, the save. The `Cutscene` base
  has no wrapper actions. A helper that is more than a passthrough lives on the thing it moves
  (`Mover.walk(direction, cells)`, `Entity.fade_out(seconds)`), so map scripts and NPCs can use it
  without being a cutscene.
- Lines come from the dialogue data by id. Never inline text in the script.
- Hand-tuned motion (a dramatic camera move, a VFX burst) may be an `AnimationPlayer` animation in
  the map scene, started from a step. The script stays the backbone.
- Movement steps use the map pathfinder and grid stepping, the same as gameplay NPCs.

## The `Cutscene` base
Only runs a cutscene. It holds no steps and no actions.
- `play()`: turn off player control and HUD, make the cast if it has one, call `_start()`,
  `set_process(true)`.
- `_process(delta)`: calls `_update(delta)`; `end()` when it returns `true`.
- `end()`: free the cast, camera back to the player, controls back, set `done_flag`, emit `finished`.
- Exports: `done_flag` (set at the end; a set `done_flag` means it never plays again), `needs_flag`
  (plays only once set), `plays_on_load`.
- `can_play()`: override only for conditions one flag can't hold.

## Steps
Each `_enter(step)` starts its step and sets `_timer` to the wait before the next. `_update` counts
down, waits for anything still running (a walk, a dialogue line), then moves on.

```gdscript
extends Cutscene
## Grunt sees something, looks around and slips off north.

enum Step {
	CAMERA,
	EXCLAIM,
	LOOK_AROUND,
	WALK,
	DONE,
}

const WALK_CELLS := 2

var _step := Step.CAMERA
## Counts down to the next step.
var _timer := 0.0
var _grunt: Human = null


func _start() -> void:
	_grunt = cast.get_node(^"Grunt")
	_step = Step.CAMERA
	_enter(_step)


func _update(delta: float) -> bool:
	_timer -= delta
	if _timer > 0.0 or _grunt.mover.moving or Dialogue.is_open():
		return false
	if _step == Step.DONE:
		return true
	_step = (_step + 1) as Step
	_enter(_step)
	return false


func _enter(step: Step) -> void:
	match step:
		Step.CAMERA:
			World.point_camera(_grunt)
			_timer = 0.7
		Step.EXCLAIM:
			Dialogue.say(&"grunt.exclaim")
			_timer = 0.5
		Step.LOOK_AROUND:
			_grunt.mover.face(Enums.Direction.LEFT)
			_timer = 1.0
		Step.WALK:
			_grunt.mover.walk(Enums.Direction.UP, WALK_CELLS)
			_timer = 0.0
		Step.DONE:
			_timer = 0.0
```

- Things at the same time: start them all in one step; `_update` waits until they're all done.
- Branching (a choice, a battle result): `_enter` picks the next step itself instead of `+ 1`.
- A summon or encounter scripted on an entity (not a `Cutscene`) uses the same pattern with its own
  enum (`enum Summon`, `_enter_summon(step)`).

## Cast
- Characters only the cutscene uses go in its scene: children of the `Cutscene` node, switched by
  flags, or a child scene added with **Load as Placeholder** for a big cast or a crowd. The
  placeholder is drawn in the editor, made in `play()`, freed in `end()`.
- People who live on the map stay where they are; the script finds them by node.
- A cast member has no talk of its own; the cutscene's dialogue is the only entry.

## Triggers
- A `TriggerCells` child plays it when the player steps on one of its cells, unless `done_flag` is
  set or `needs_flag` isn't.
- `plays_on_load`: the map plays it on load once `needs_flag` is set.
- NPCs, signs and doors start a cutscene by calling `play()` on it (an `@export` reference).

## Validation and tests
- **Load check** (part of the map check): every cutscene's actors, markers, dialogue ids and flags
  resolve in its map.
- **Sweep**: for every cutscene, load its start save and map, play it at high timescale. Expect it
  finishes, no errors, no stuck walk, `done_flag` set.
- **Shots** (windowed, optional): a frame after each line gives a storyboard of the scene for review.
