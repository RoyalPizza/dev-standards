# Builds and Platforms

## Export presets
- Mirror every Unity build profile as one Godot export preset. Source the values from
  `Assets/Settings/Build Profiles/*.asset`, `ProjectSettings.asset`, `QualitySettings.asset` and the
  editor scripts that post-process builds (signing hooks, iOS plist edits).
- Keep a table in `docs/plan/<nn>_builds.md`: each Unity field → Godot key → value.
- Shared settings: product name, version, orientation, fullscreen mode, frame cap, splash color, icon.
- Orientation: Unity landscape-only auto-rotate → `display/window/handheld/orientation=4`
  (SENSOR_LANDSCAPE). 6 (SENSOR) allows portrait.
- Fullscreen only in exported builds: `display/window/size/mode.template`. Editor and test runs stay
  windowed.
- Unity frame cap + VSync → `application/run/max_fps`.
- Demo/Lite builds: `custom_features="lite"` per preset, checked with `OS.has_feature("lite")`. Use
  `config/name.lite` / `config/icon.lite` overrides. A version bump stays one edit.
- Renaming `config/name` moves the desktop `user://` folder. Old saves aren't migrated; update docs.
- One script runs every preset headless (`--export-release`), creates output folders, and captures
  Godot's output on failure.
- Secrets (keystore passwords) come from environment variables, never committed. Godot 4.3+ stores
  `keystore/*` in `.godot/export_credentials.cfg`; keep it ignored.

## Android
- Gradle build template must be installed (Project → Install Android Build Template, by the owner;
  the headless flag hung).
- `rendering/textures/vram_compression/import_etc2_astc=true`, or the export is refused.
- Min/target SDK, version code (higher than the store's current), package id, signing alias from the
  Unity profile.
- First Gradle export ~2 min, later ~20 s. Verify outputs with `aapt2`, `apksigner`, `jarsigner`.
- APK size: Godot stores the engine `.so` uncompressed (~71 MB of a ~98 MB APK vs Unity's 39 MB).
  Compressed packaging roughly halves it; a stripped engine build needs the NDK. Owner's call.
- **Test on a real phone over adb** before calling it done. The phone found three bugs desktop never
  showed: portrait allowed, effects too loud (Unity's 3D falloff missing), touch joystick missing.

## iOS
- On Windows Godot exports only the Xcode project, and refuses without an App Store Team ID.
- Compiling, signing and uploading need Xcode on a Mac (or a rented/CI Mac).

## Desktop
- Windows: embedded PCK, company/product/file version set, PNG icon.
- A Godot release export runs borderless fullscreen even with `--windowed`; measure Unity fullscreen
  too when comparing.

## Memory comparison
- Same machine, same resolution, same save, same room. Sample working set and private bytes once a
  second for ~25 s, take a screenshot as evidence.
- Check each run's screenshot before quoting a number.
- Do sprite-sheet/atlas regrouping only when profiling shows a memory or draw-call problem.
