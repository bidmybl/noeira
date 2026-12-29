# NOEIRA · First Light

**0.1.0-dev · Standalone prototype** · [Руководство на русском](docs/MANUAL_TEST_RU.md)

Explore a local 3D apartment, change the light and weather, and arrange
small objects by the window. No backend or account. Runs in a normal
window. Desktop wallpaper integration and system audio capture are
unavailable. [Platform limits](docs/DESKTOP.md) · [Release evidence](docs/RELEASE.md)

![Horizon Apartment in Godot](docs/screenshots/blue-hour.jpg)

[Dawn](docs/screenshots/dawn.jpg) · [Night](docs/screenshots/night.jpg) ·
[Rain](docs/screenshots/rain.jpg) · [Desk](docs/screenshots/desk.jpg) ·
[Creator](docs/screenshots/creator.jpg) · [Interaction](docs/screenshots/interact.jpg)

## Run

Use the [Godot 4.7.2 stable standard editor](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)
(official ed1daf0bf, Compatibility, OpenGL 3.3). Check the archive against
the release SHA512-SUMS.txt. Import project.godot and press F5. Or put
the executable on PATH as godot and run from the project root:

```sh
godot --headless --path . --import
godot --path .
```

## Controls

- **F1** or **Controls** opens the menu. Switch Room / Desk. H hides or
  restores controls in Ambient. Tab navigates and Enter activates focus.
  F11 toggles fullscreen. Esc exits fullscreen. Quit closes the app.
- **Explore** uses physical WASD and mouse look. Approach a lamp, screen,
  clock, window or placed item, aim centrally and press **E** on the hint.
  Esc or losing focus releases the mouse and returns to the selected view.
- **Creator** or C in Explore opens the window console. Choose a type or
  select an item. Click the tabletop to position the preview. Q/E rotates.
  Pick a tint and enable or disable the compatible action. Apply commits.
  Up to six objects, no overlapping footprints. Delete asks for confirmation.
  Esc discards uncommitted changes.
- **Atmosphere** offers Dawn (06:00), Blue Hour (19:00), Night (23:00) or
  manual time. The slider shows the target. Local time samples the OS clock
  once per second. Pause freezes transitions and drops. Rain off means Clear.
  Reduce motion suppresses camera drift and falling drops. Interior lights
  is a master switch, individual lamps retain their settings.
- **Settings** includes mouse sensitivity, drift and Ambient 15/30 FPS.
  Low uses 400 streaks without shadows, Medium 1000 with shadows, High
  1800 with shadows and 2× MSAA. Explore targets 60. Unfocused windows
  request 5 FPS and stop weather updates.
- **Test signal** enables synthetic bass/mid/treble features. Adjust lit-window
  response up to 18%. Starts off. No microphone, recording or music.

## Data

Settings and the last applied layout save to user://first_light.json,
schema 1, with a last-good .bak. A damaged or unrecognized file falls
back to the backup or defaults. Reset world asks before replacing state.
Restart always opens Ambient. No save files belong in the repository.

## Verification and exports

Checks require Python 3.9+ (standard library). Set GODOT to a full path
if necessary, using the console executable on Windows. The Python runner
imports, starts, tests and checks restart in separate processes. The last
two commands below require a graphical session. Captures go to user://.
The performance script runs five 60-second cases after warm-up.

```sh
python3 tools/check.py
godot --resolution 1920x1080 --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
godot --resolution 1920x1080 --audio-driver Dummy --script res://tests/performance.gd
```

Install matching Standard export templates using Editor → Manage Export
Templates. Create the build directory, then run:

```sh
godot --headless --path . --export-release "Linux" build/NOEIRA.x86_64
godot --headless --path . --export-release "Windows Desktop" build/NOEIRA.exe
```

Both presets embed the PCK. Keep executables out of Git. Include the
[Godot license](https://github.com/godotengine/godot/blob/4.7.2-stable/LICENSE.txt)
and [third-party notices](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt)
with local builds. Project redistribution rights remain undecided.
