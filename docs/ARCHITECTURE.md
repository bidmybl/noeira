# First Light technical direction

## Rationale and decisions
Default: Godot 4 stable + typed GDScript. Godot editor/scenes and code-generated procedural geometry are acceptable; use text .tscn/.tres where practical, store reusable scene prefabs. Choose a compatible stable minor/patch actually installed or accessible, record exact version and renderer. Don't invent future versions or rely on latest/unstable docs. Use Forward+ for richer effects if verified usable; provide a tested low preset and explore Compatibility fallback with explicit feature reductions. Don't assume changing renderer at runtime works: renderer-specific options may require restart. Do not add Go backend/HTTP/DB when everything is local. Native desktop integration is optional platform code; keep its interface small.
- Official reference to verify against installed version: https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
- Microsoft image-only wallpaper API: https://learn.microsoft.com/en-us/windows/win32/api/shobjidl_core/nf-shobjidl_core-idesktopwallpaper-setwallpaper — cannot implement live interactive wallpaper by passing an animated renderer to this image-file API.

## Suggested repository structure (adapt actual project, document deviations)
```
AGENTS.md
README.md
docs/               # authoritative specs + status
codex/              # sequential task prompts
assets/references/  # design references, not runtime assets
project.godot       # actual Godot project root (or game/project.godot; choose once)
scenes/app/
scenes/worlds/horizon_apartment/
scenes/objects/
scripts/core/
scripts/world/
scripts/input/
scripts/objects/
scripts/desktop/
scripts/audio/
scripts/ui/
ui/
assets/runtime/     # licensed meshes, textures, materials, fonts
tests/
tools/              # cross-platform check/run helpers; no hidden install
native/windows/     # only if necessary, optional, isolated
.github/workflows/
```

## Boundaries
- AppController owns explicit mode transitions: AmbientStandalone ⇄ Immersive ⇄ Creator; native AmbientDesktop only when available. Overlay is explicit; release capture on focus loss and shutdown. One active camera. No separate duplicated worlds.
- WorldDescriptor = id, display name, entry scene, camera presets, default atmosphere, supported object types; stable IDs; world loads once, camera changes not full reload.
- EnvironmentController owns environment time source (manual/real clock injection), weather and lighting state; view scripts observe sanitized state changes and blend; don't mix wall-clock state into tests. Real clock uses local timezone; document behavior on restart.
- Interactable composition: stable id, node/prefab, interaction component, allowlisted typed action ID + arguments; WorldObjectRegistry validates type/ID, places/removes; actions invoke explicit methods/services, no dynamic script eval. Data from save cannot select arbitrary filesystem paths.
- StateStore (versioned JSON or ConfigFile; pick one and document): local path via user://; default state composed from scene manifest + user overrides. Atomic temp-file write/rename with backup/recovery where supported. Normalize/clamp safe values and preserve last good state on corruption; reject unknown schema versions with clear fallback. Debounce saves after edits, flush on normal exit; tests use injected temporary dir. No user data under repository.
- AudioFeatureSource accepts frame envelopes normalized/clamped [0,1] + validity/source status; use opt-in provider interface Null/DeterministicTest/RealSystemAudio (last only if actually implemented). No microphones silently, no recording/transmission; zero/decay on disabled/disconnect. Treat actual system audio capture as platform-dependent and separate from any in-app generated music.
- DesktopHost interface reports capabilities/attach/detach/errors; default Noop/Standalone mode explicitly not native. Prototype Windows behind-icons approach may need shell-specific APIs; verify correct behavior on physical Windows, not a fake fullscreen window. Keep lifecycle cleanup, focus safety, exit controls outside wallpaper, recovery if Explorer restarts. No admin, registry hacks, auto-start, unsigned downloaded binaries, global input capture. Any undocumented shell technique is opt-in and labeled experimental; stop if risk can't be contained. Fedora Wayland desktop behavior depends on compositor/shell (GNOME, KDE etc); document environment detection on Linux and standalone fallback, no claimed universal integration.

## Performance design
Pool/limit rain particles; instance/batch repeating city objects/window lights, prefer baked or simple distant shading, frustum/distance cull, reuse materials, bound draw distance, avoid full scene rebuild in _process. Cap Ambient to 30 FPS default (option 15) and Immersive to 60 default, independent of actual monitors. Pause or reduce work on focus/visibility/occlusion when reliable, detect and label limitations. No busy waits/shell scanning loops. Reduced-motion turns off camera drift and heavy weather/pulsing. High/Medium/Low presets can reduce shadows, particles, reflections and resolution scaling where supported. Do not assert GPU budget without actual measurement.

## Development/test plan
Headless import and script/runtime checks using verified Godot CLI commands; e.g., after checking --help for installed version, godot --headless --path . --editor --import, godot --headless --path . --script res://tests/run_tests.gd. Tests must exit nonzero on assertion/error; don't terminate by timer alone as proof. Separate actual render/manual validation and native OS tests. CI pin engine version/checksum known upstream and avoid unreviewed download/install; if CI network unavailable, provide local script and clearly state workflow not executed. Exports only if matching templates installed; don't claim build just because source imports. Record commands/OS/hardware/outcomes in docs/STATUS.md.
