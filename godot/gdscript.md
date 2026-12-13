# GDScript Standard (Godot 4.x)

Base: official Godot GDScript style guide. Rules below extend or override it.

## Files
- UTF-8, LF line endings.
- Folders `kebab-case`. Files `snake_case`: `res://player-states/jump_state.gd`.
- `class_name Foo` → `foo.gd`. Only add `class_name` if other scripts use it as a type, or it's a reusable custom node.

## Naming
- `PascalCase`: `class_name`, nodes, enums (singular), preloaded class constants.
- `snake_case`: functions, variables, signals.
- `_snake_case`: private members, overridden virtuals.
- `CONSTANT_CASE`: constants, enum members.
- Signals past tense: `health_changed`. Handlers: `_on_<emitter>_<signal>`.
- Booleans: `is_`/`has_`/`can_`.
- No abbreviations except `id`, `ui`, `hp`, loop `i`.

## Formatting
- Tabs. Continuation lines +2 indents; multi-line array/dict/enum contents +1 indent.
- Trailing comma on multi-line array/dict/enum. One enum member per line.
- 2 blank lines between functions. Lines < 100 chars.
- `and`/`or`/`not`. Double quotes.

## Code order
Official guide order: annotations, `class_name`, `extends`, doc comment, signals, enums, constants, static vars, `@export` vars, vars, `@onready` vars, static methods, virtuals (`_init`, `_enter_tree`, `_ready`, `_process`, `_physics_process`, others), other methods. Public before private.

## Typing
- Type everything: variables, constants, params, returns (incl. `-> void`), signal params, collections (`Array[T]`, `Dictionary[K, V]`).
- `:=` only when the type is obvious from the same-line value. Otherwise explicit: `var speed: float = 0`, `var bar: ProgressBar = get_node(...)`.
- No `as` casts for typing (silent `null` on failure).
- Project Settings → Debug → GDScript → Untyped Declaration = Error.

## Structure
- One class per file. No inner classes.
- Enums used by multiple scripts: all in one file, `res://data/enums/enums.gd`, `class_name Enums` (`Enums.Direction.UP`). Enums used by one script stay in that script.
- One script per concrete entity: `evil_chicken.gd`. Its behavior lives there.
- Max one inheritance level: `EvilChicken extends Enemy` is OK. No base-of-base chains.
- No component nodes for behavior (HealthComponent, DamageComponent, etc.).
- Prefer duplicated code over shared abstractions. Finished entities must not break when other code changes.
- No magic numbers: named constants or `@export`.

## Nodes and scenes
- Script-referenced nodes: `%UniqueName`. `$Child` only for direct children.
- Cache node refs in `@onready`.
- Parents call children / read child state. A child may use `get_parent()` or `../` to reach the parent it always lives under (a cast member its cutscene, an entity its map). Never further up than that; anything else is an `@export`.
- External dependencies via `@export`, not paths or group lookups.
- `preload` assets a script always needs. Dynamic loading (e.g. scene manager): `load()` with `uid://` paths.
- Autoloads sparingly: only truly global services (save, audio, scene change).
- Data/config (stats, item definitions): custom `Resource` classes saved as `.tres`. Not JSON or dictionaries.

## Control flow: update loops
- No `await`.
- Game logic lives in `_process`/`_physics_process`. State in variables.
- Movement/physics in `_physics_process`. Visuals/UI in `_process`.
- No allocations, `get_node()`, or group lookups inside `_process`/`_physics_process`.
- Input: default to polling `Input.is_action_*` in the update loop. Project architecture may override.
- Timers: float countdown with `delta`. No `create_timer()`, no `Timer` node for gameplay.
- Multi-step behavior: `enum` state + `match` in update loop.

```gdscript
const ATTACK_COOLDOWN := 0.5

var _attack_cooldown_left := 0.0


func _physics_process(delta: float) -> void:
	_attack_cooldown_left = maxf(_attack_cooldown_left - delta, 0.0)

	if Input.is_action_just_pressed("attack") and _attack_cooldown_left == 0.0:
		_attack()


func _attack() -> void:
	_attack_cooldown_left = ATTACK_COOLDOWN
```

## Signals
- Only for events that matter outside the node: UI (`Button.pressed`), cross-system game events (`player_died`).
- Not for internal logic, sequencing, or anything a direct call / update-loop check handles.
- No global signal bus. Connect directly between nodes.
- `sig.connect(callable)` / `sig.emit(args)`. Never string-based `connect("...")` / `emit_signal("...")`.

## Logging and errors
- All logging, warnings, and errors go through the project's logging script. No direct `print()`, `push_error()`, or `push_warning()`.
- `assert` for programmer mistakes. Stripped in release; no side effects inside `assert`.
- No silent failures.

## Comments
- `##` doc comments on classes, exports, signals, public methods.
- No commented-out code.
