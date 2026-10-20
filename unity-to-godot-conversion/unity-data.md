# Reading Unity Data

How to extract a Unity 2D project's data for conversion. All tools are Python in `tools/`, read Unity
read-only, and write tracked reports to `tools/out/`. Reference implementations:
`D:\local-git\unicorn-training-godot\tools\`.

## Unity YAML
- Every scene/prefab/asset is a stream of documents: `--- !u!<classID> &<fileID>` with an optional
  `stripped` suffix. Standard YAML libraries choke on the tags. Write a small parser (flow maps,
  folded scalars). `tools/unity_layout.py` has one; reuse it.
- Asset references are `{fileID: N, guid: G, type: T}`. Build a GUID index from every `.meta` file
  (`guid:` line → asset path) once per run.
- Prefab instances: the instance holds `m_SourcePrefab` and `m_Modifications` (property overrides by
  `propertyPath`). Stripped documents stand in for source objects; their fileIDs are instance XOR
  source. Expand instances recursively and apply overrides before reading values.
- Transforms: compose parent chains (`m_Father`, `m_LocalPosition`, `m_LocalScale`, `m_LocalRotation`)
  to world positions. Per-prefab scale matters (effects often carry ×2/×3).
- Identify components by script GUID (`m_Script`), never by file or object name.
- Inspector values (`MonoBehaviour` fields) are data the C# never shows. Dump them all.
- Check every asset starts with `%YAML` before trusting it. Binary assets need a Force Text re-save
  in Unity by the owner.

## Layout dumper (build first)
For each scene/prefab, write JSON + Markdown: every renderer with position in Godot px, size, flip,
color, sorting, sprite path, and Inspector values. Optional overlay PNG on a Unity screenshot to check
alignment. Everything else (room importer, UI generator) consumes this dump.

## Sprites (built-in, no tk2d)
- Texture `.meta`: `spriteMode` (1 single, 2 multiple), `spritePixelsToUnits` (PPU, per texture),
  `filterMode`, `spriteSheet.sprites[]` with `rect` (x, y, width, height), `pivot`, `border` (9-slice),
  `internalID`.
- **Sprite rects count y from the bottom of the texture.** Convert: `godot_y = tex_h - y - h`. Check
  one sheet against a Unity screenshot before converting everything.
- `.spriteatlas` is packing only. Ignore it; resolve sprites to their source textures.
- Import PNGs 1:1. A sprite becomes an `AtlasTexture` region of its texture (or a `Sprite2D` with
  `region_rect`). Pivot → `offset`.

## Animations
- `.anim` YAML: sprite frames are in `m_PPtrCurves` with `attribute: m_Sprite`; each key has `time`
  and `value: {fileID: <internalID>, guid}`. `m_SampleRate`; loop =
  `m_AnimationClipSettings.m_LoopTime`.
- Uneven key spacing → per-frame `duration` in `SpriteFrames`.
- Non-sprite curves (position, color, enabled) and `m_Events` need `AnimationPlayer` tracks or code.
  List them in the report; don't drop them silently.
- `.controller`: states (`m_Motion` → clip), transitions with conditions, parameters. Write the state
  machine as code (enum + `match`) and emit a report of states/transitions. Don't auto-port blend
  trees.
- Write a name manifest (Unity clip name → Godot animation name and SpriteFrames file). Rename only in
  the converter's rename table, never by hand. Detect rename collisions.
- **Animation contract report**: compare clip/state/parameter names in data against literals in C#
  (`Play("X")`, `SetTrigger/SetBool/SetFloat("P")`, `Animator.StringToHash`). Played-but-missing names
  are shipping bugs. Strip comments with a real lexer, not a regex (`//***` dividers contain `/*`).

## Tilemaps
- `Grid`: `m_CellSize`. `Tilemap`: `m_Tiles` (cell position → indices into the arrays below),
  `m_TileAssetArray` (Tile `.asset` → `m_Sprite`), `m_TileSpriteArray`, `m_TileMatrixArray`
  (flip/rotate), `m_TileColorArray`.
- `TilemapRenderer`: sorting layer and order → layer order / `z_index`.
- `TilemapCollider2D` / `CompositeCollider2D` → TileSet physics layers.
- RuleTiles: bake the placed tiles. Port the rules only if the game paints tiles at runtime.
- Rank tilemaps in draw order explicitly. On ties, put art behind the player.
- Extrude tile edges 1 px when packing tiles into an atlas with bilinear filtering.

## Draw order
Built-in 2D: sorting layer → order in layer → Transparency Sort Mode axis (usually Y for top-down).
Map to `z_index` per sorting layer + y-sort. Don't use z position.

## UI
- `RectTransform` (anchorMin/Max, pivot, sizeDelta, anchoredPosition) + `CanvasScaler` (reference
  resolution, match mode) → Control anchors/offsets at the base viewport.
- `Image` → `TextureRect` (simple) or `NinePatchRect` (sliced). `Text`/TMP → `Label` with the same
  font, size, color, alignment, line spacing. Check wrapping against Unity screenshots.
- Generate UI scenes from the layout dump; scripts drive nodes by the Unity names.

## Camera and scale
- Orthographic: view height in px = `2 * orthographicSize * PPU`. The base viewport is Unity's design
  resolution; pick the Godot stretch mode/aspect that reproduces Unity's scaling.
- World → screen and room-local formulas: see the main file, "Units".

## Audio
- Read each `AudioSource`: clip, volume, loop, `spatialBlend` (2D/3D), rolloff mode, min/max distance.
  3D sources make effects quieter and panned; reproduce it (custom attenuation or `AudioStreamPlayer2D`).
- Copy audio byte-for-byte when the format is OGG/WAV. Transcode only if Godot can't load it.

## Text and dialogue
Extract every player-visible string (C# literals, prefab Text, ScriptableObjects, localization tables)
into one data file, byte-exact. The extractor has `--check` that exits 1 when the data is stale.

## Room / level importer
- Rule table, first match wins: renderer → sprite; collider by tag → wall/trigger; door component →
  door with destination; etc.
- Unported kinds become typed placeholder nodes (stub) that keep their Inspector values, so coverage
  is measurable.
- `--all --dry-run` prints coverage across every room.
- Tag every generated node with `metadata/unity_path` for tracing.
- Bad Unity data (a door to a nonexistent room) is reported and fixed with a named override table in
  the importer, never by editing generated output.

## Asset audit
Map every Unity PNG/audio/font to its `res://` path by the naming rule; compare bytes/pixels; report
missing, extra, changed. Must be all-match. Put the naming (slug) rule in one shared module.
