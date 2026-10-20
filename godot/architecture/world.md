# World Structure (Godot 4.x, 2D)

How maps are built so humans paint them comfortably and AI can read, edit and check them.

## One map = one scene
- `res://maps/<area>/<map_id>.tscn`, root script `map.gd` (`class_name GameMap`).
- Interiors are their own maps. No multi-map scenes (BGP's IvoryCity: 30 tilemap groups, 462 layers;
  a performance killer).
- **Areas** keep the "one town" view: all maps of a town in `res://maps/<area>/`, shared settings
  (name, music, region) in `res://maps/<area>/area.tres`, and `map_dump -- area <area>` renders every
  map of the area on one page.
- No load pause at doors: when the player is within a few cells of a door, start
  `ResourceLoader.load_threaded_request` on its destination map.
- Root exports: `map_id`, `bgm`, `bounds: Rect2i` (cells), `cell_size`, area settings.

## Scene layout
```
Map (GameMap)
    Tiles/                  Node2D
        Ground              TileMapLayer   floor, water, paths
        GroundDetail        TileMapLayer   decor drawn on the floor
        Objects             TileMapLayer   walls, trees, furniture art; y_sort_enabled
        Overhead            TileMapLayer   roofs, canopies; drawn above actors
        Collision           TileMapLayer   invisible override tiles; hidden in game
    Art/                    Node2D         big sprites (UT-style rooms); y-sorted
    Entities/               Node2D         y_sort_enabled; every gameplay object
    Markers/                Node2D         Marker2D spawns and named points
    (StoryGroup nodes live under Entities; see "Story groups")
```
- Fixed layer set. Add a layer only when two tiles must stack on the same cell in the same role.
  Five layers per map, not 15–20.
- Sprite-room games (UT) leave `Tiles` empty and use `Art` plus `StaticBody2D` walls under
  `Entities/Walls`. Tile games leave `Art` empty or use it for one-off set pieces.
- Use Godot terrains (`TileSet` terrain sets) for every autotiled surface: grass, cliffs, water,
  walls, roads. Humans and AI paint **terrain**, Godot picks the tile.

## Tiles vs entities
- **Tiles**: anything that is only art or only terrain. A tile has no identity, no state, no script.
- **Entities**: anything with identity, state or behaviour: doors, NPCs, chests, items, switches,
  signs, spawners, triggers, gates, encounter zones, push blocks. Always a scene instance under
  `Entities`, one `.tscn` per kind (`res://entities/door.tscn`).
- No scene-collection tiles (`TileSetScenesCollectionSource`) and no prefab-painting tools.
  - Why: painted prefabs have no per-instance properties, no stable names, and can't be addressed by
    tests or cutscenes. BGP configures each painted prefab by hand afterwards anyway.
- **Props**: big multi-cell art (buildings, large trees, fountains, statues) is an entity, not tiles.
  - Root `Node2D` with its origin on the prop's base line, under the y-sorted `Entities` node, so the
    whole prop sorts against characters by y. Its art (a `Sprite2D`, or a non-y-sorted `TileMapLayer`
    of existing sliced tiles) draws as one unit.
  - Exports `footprint: Array[Vector2i]` (cells relative to origin) that it blocks.
  - Single-cell art (bush, rock, fence, sign) stays on the `Objects` tile layer, y-sorted per cell.
  - `Overhead` is only for things you walk under (bridges, canopies), not roofs.
- **Grid games stay on the grid.** Retro grid style is a design rule, enforced three ways:
  - `map_edit` takes cells only. Editor grid snap = cell size.
  - The validator rejects any entity or prop whose origin is not on a cell; footprints are whole cells.
  - Characters move one whole cell per step and tween between cells; they rest only on cells.
  - `rendering/2d/snap/snap_2d_transforms_to_pixel` on.
- Per-instance behaviour (what this NPC says, gives, does) is a **step script**, not inspector action
  lists (BGP `Obj_NPE` event/condition/action chains). Entities export `on_interact`, `on_touch`,
  `on_enter_view` as step script ids; see [cutscenes.md](cutscenes.md). The entity script only does
  what every instance of its kind does.
- Configure entities with `@export` vars in the inspector (`door.destination_map`,
  `door.arrival_marker`, `chest.item`, `npc.dialogue_id`). No config by tag or object name (UT's
  `GameObject.Find` and name-substring damage rules).

## Entity ids
- The node name is the id: `Mom`, `ChestPotion`, `DoorToHouse`. Unique within the map.
- Global address: `<map_id>/<node>`. Tests and cutscenes use `npc:Mom`, `door:DoorToHouse`,
  `marker:KitchenDoor`; the prefix is the entity kind, checked by the command processor.
- Save data is keyed by global address. Renaming an entity is a save migration; the validator lists
  renamed or removed ids against the previous dump.

## Collision and walkability
Grid games and free-movement games use different sources, but each map exposes the same API:

```gdscript
## True if a player-sized body can stand in this cell right now.
func is_walkable(cell: Vector2i) -> bool:
```

- **Grid games (BGP style): one master `WalkGrid` per map.** It stores, per cell, whether it blocks
  and why. It is the only thing anything asks; sources only fill it.

  | Source | Writes when | Writes |
  | --- | --- | --- |
  | Tile data | Map load, story group change | `TileSet` custom data `block: bool` per tile piece (tree trunk yes, canopy no) |
  | `Collision` layer | Map load | `solid` (invisible wall), `open` (overrides art block), `thin_n/e/s/w`, `ledge_s`, `water` |
  | Entities | Spawn, move, state change | NPC cell, prop `footprint`, gate closed/open, push block |

  - Precedence: entity > `Collision` > tile data.
  - Painting a wall tile blocks the cell; no second step. "Walk behind a tree": the trunk piece
    blocks, the canopy piece doesn't, and the canopy sorts over the player by the trunk's base.
  - Every cell can explain itself: `walk_grid.reason(cell)` → `tile Objects/oak_trunk`,
    `entity Mom`, `Collision/open over Objects/cliff`. Exposed as cheat `why <x> <y>`, a debug
    overlay colouring cells by reason, and the map dump.
  - No colliders for walls, no tag checks. Triggers and interact checks are cell lookups too.
  - Player stepping, NPC stepping, pathfinding, autopilot and validation all call `is_walkable`.
- **Free-movement games (UT style).** Walkability is physics:
  - Walls are `StaticBody2D` boxes on the `walls` physics layer. Tile walls use a `TileSet` physics
    layer on the wall tiles, never separate hand-placed boxes over tile art.
  - Pits and voids are `Area2D` on a `hazards` layer.
  - The **walk grid** is built at map load by testing the player's own collision shape at every cell
    centre (`PhysicsDirectSpaceState2D.intersect_shape`) against `walls` and `hazards`. Cell size =
    half the player's width.
  - Real movement still uses physics; the grid is only for pathfinding and validation. Because both
    come from the same shapes, they agree.
- Never hide walkability in code (`if map == "2O_1" and x > 300`). If it isn't in tiles, shapes or
  entity state, tools can't see it.

## Navigation
- `AStarGrid2D` built from `is_walkable`, owned by the map (`map.path(from_cell, to_cell)`).
  - Grid games: 4-way, `DIAGONAL_MODE_NEVER`.
  - Free movement: 8-way, `DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES`. The follower skips waypoints it has a
    clear line to.
- Update solid points when blocking entities move or gates change. No full rebuild per frame.
- No `NavigationRegion2D`/`NavigationAgent2D`. Grids are deterministic, dump as text, and match
  tile games exactly.
- One walk implementation for every mover: player autopilot, NPC wander/patrol/chase, cutscene walks.
- Patrols are marker lists (`patrol: Array[NodePath]` to `Markers/*`); the pathfinder joins them, so
  map edits don't break routes.
- Blocked by another mover (usually the player): wait up to 1 s, then re-path around it; if no path,
  keep waiting. Never give up silently. In cutscenes and tests, a walk that can't finish within its
  timeout fails loudly with mover, target and blocker.
- NPC walking (patrols, cutscenes, "walk to the player") uses the same pathfinder. No fixed "Z"
  routes that stop when blocked (BGP `NPEActionWalk`).

## Interaction points
- Each interactable answers `interact_cells() -> Array[Vector2i]` and `interact_facing(cell)`.
  Default: walkable neighbour cells, facing the entity. Override with child `Marker2D` nodes named
  `InteractFrom*` (counter clerks, signs read from below only).
- The autopilot and the validator use these. "Is the chest reachable" = "is any interact cell
  reachable".

## Story groups
Replaces toggled tilemap layers (BGP `TS_Special Mom_0..4`, `AreaManager.tilemapToggles`). One
mechanism, two levels:
- **Single entity**: exports `active_when: String`, a flag expression (`met_mom and not left_home`).
- **Group**: a `StoryGroup` node (`Node2D`, `y_sort_enabled`, exports `active_when`) under `Entities`,
  holding entities, props and, for tile changes, its own `TileMapLayer`s drawn over the base layers.
  Named for what it is: `FestivalDecor`, `BridgeBuilt`.
- An entity is active only if its own condition **and** every `StoryGroup` above it are true.
  Groups may nest.
- Inactive = hidden, not processed, removed from the walk grid.
- The map re-applies conditions on load and when a flag changes.
- The map dump lists each group with its condition and contents.
- The validator checks each map once per reachable flag state that changes what's active (see
  [map-tools.md](map-tools.md)).
- Status: agreed for now; revisit when building BGP's first maps.

## Flags and progression state
- Flags are declared in the flags tab of the design sheet (id, description, who sets it). The
  importer generates `res://data/flags.gd`; never edit it by hand. No flag exists unless it's in the
  sheet (BGP's 698 `OverworldEvents` rows were typed by hand into conditions).
- Flag expressions are parsed at load. An unknown flag is an error, not `false`.
- Progression state = flags + inventory + per-entity state keyed by global address. No ~150-field
  static class (UT `Globals`).
