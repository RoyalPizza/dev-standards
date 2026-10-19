# C# Standard (Unity)

Base: Microsoft .NET C# coding conventions. Rules below extend or override it.

## Files
- UTF-8, LF line endings.
- Folders and files `PascalCase`, standard Unity naming: `Assets/Scripts/PlayerStates/JumpState.cs`.
- Script files named after the one type they contain: `EvilChicken.cs` → `class EvilChicken`.

## Naming
- `PascalCase`: types, methods, properties, events, enums (singular), enum members, constants.
- `camelCase`: locals, parameters.
- `_camelCase`: private fields, including `[SerializeField]` fields.
- No public fields. Expose state through read-only properties: `public int Health => _health;`.
- Events past tense: `HealthChanged`. Handlers: `On<Emitter><Event>`.
- Booleans: `Is`/`Has`/`Can`.
- No abbreviations except `id`, `ui`, `hp`, loop `i`.

## Formatting
- 4 spaces. Allman braces.
- Always use braces, even for one-line `if`/`for`.
- One statement per line. One enum member per line, trailing comma.
- 1 blank line between methods. Lines < 100 chars.
- Explicit access modifiers on everything, including `private`.

## Code order
Constants, static fields, `[SerializeField]` fields, private fields, properties, events, Unity messages (`Awake`, `OnEnable`, `Start`, `Update`, `FixedUpdate`, `LateUpdate`, `OnDisable`, `OnDestroy`, others), public methods, private methods.

## Typing
- `var` only when the type is obvious from the same-line value: `var enemies = new List<Enemy>();`. Otherwise explicit.
- No `as` casts (silent `null` on failure). Use a direct cast or `TryGetComponent`.
- No `dynamic`. No `object` where a concrete type works.
- No `?.` or `??` on `UnityEngine.Object` types (bypasses Unity's destroyed-object check).

## Structure
- One type per file. No nested types.
- Enums used by multiple scripts: one per file. Enums used by one script stay in that script.
- One `MonoBehaviour` per concrete entity: `EvilChicken.cs`. Its behavior lives there.
- Max one inheritance level below `MonoBehaviour`: `EvilChicken : Enemy` is OK. No base-of-base chains.
- No component scripts for behavior (`Health`, `DamageDealer`, etc.).
- No interfaces for gameplay entities. Prefer duplicated code over shared abstractions. Finished entities must not break when other code changes.
- No magic numbers: `const` or `[SerializeField]`.

## GameObjects and prefabs
- References via `[SerializeField]` fields assigned in the Inspector.
- No `GameObject.Find`, `FindObjectOfType`/`FindFirstObjectByType`, `transform.Find`, or tag lookups.
- Cache `GetComponent` results in `Awake`.
- Parents call children / read child state. Children never use `transform.parent`, `GetComponentInParent`, or reach upward.
- Singletons sparingly: only truly global services (save, audio, scene change).
- Data/config (stats, item definitions): `ScriptableObject` assets. Not JSON or dictionaries.
- No `Resources` folder or `Resources.Load`.

## Control flow: update loops
- Update loop by default. Coroutines and `async`/`await` only when there is no way to do it in the update loop. Comment why at the call site.
- No `Invoke`/`InvokeRepeating`.
- Game logic lives in `Update`/`FixedUpdate`. State in fields.
- Movement/physics in `FixedUpdate`. Visuals/UI in `Update`. Camera follow in `LateUpdate`.
- No allocations, LINQ, string building, `GetComponent`, or lookups inside `Update`/`FixedUpdate`/`LateUpdate`.
- Input: default to polling Input System actions (`WasPressedThisFrame()`) in `Update`. Project architecture may override.
- Never poll "this frame" input in `FixedUpdate` (presses get missed). Read in `Update`, store in a field, consume in `FixedUpdate`.
- Timers: float countdown with `Time.deltaTime`/`Time.fixedDeltaTime`.
- Multi-step behavior: `enum` state + `switch` in update loop.

```csharp
public class Player : MonoBehaviour
{
    private const float AttackCooldown = 0.5f;

    [SerializeField] private InputActionReference _attackAction;

    private float _attackCooldownLeft;

    private void Update()
    {
        _attackCooldownLeft = Mathf.Max(_attackCooldownLeft - Time.deltaTime, 0f);

        if (_attackAction.action.WasPressedThisFrame() && _attackCooldownLeft == 0f)
        {
            Attack();
        }
    }

    private void Attack()
    {
        _attackCooldownLeft = AttackCooldown;
    }
}
```

## Events
- Only for events that matter outside the object: UI (`Button.onClick`), cross-system game events (`PlayerDied`).
- Not for internal logic, sequencing, or anything a direct call / update-loop check handles.
- No global event bus. Subscribe directly between objects.
- C# `event Action<T>` for game events. Subscribe in `OnEnable`, unsubscribe in `OnDisable`.
- `UnityEvent`s (e.g. `Button.onClick`) subscribed in code with `AddListener`. No Inspector-wired event callbacks.
- No `SendMessage` / `BroadcastMessage`.

## Logging and errors
- All logging, warnings, and errors go through the project's logging class. No direct `Debug.Log`, `Debug.LogWarning`, or `Debug.LogError`.
- `Debug.Assert` for programmer mistakes. Stripped in release; no side effects inside `Debug.Assert`.
- No silent failures. No empty `catch`.

## Comments
- `///` XML doc comments on classes, serialized fields, events, public methods.
- No commented-out code.
