# NOEIRA · First Light
0.1.0-dev · Stage 05 · Horizon Apartment · Offline 3D prototype.

Use [Godot 4.7.2 stable](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)
(standard editor, official build ed1daf0bf). Verify the archive against the
release SHA512-SUMS.txt. Put the executable on PATH as godot. From the project root:

```sh
godot --version
python3 tools/check.py
godot --path .
```

Checks require Python 3.9+ (standard library). On Windows use the console
executable for checks and set GODOT to its full path if needed.
The check runs headless import, three startup iterations and a scene test.
Run the last check separately with
`godot --headless --path . --script res://tests/run_tests.gd`.
In the editor open project.godot and press F5. Close the standalone window
using the OS close control. No host integration yet.

Compatibility renderer (OpenGL). Room origin at floor center, +Y up, -Z toward
the skyline, one unit per meter. See [status](docs/STATUS.md) for evidence
and platform limits. Export presets belong to stage 08.

## Controls
Press F1 or click Controls. Choose Room or Desk, optionally toggle camera
drift and set mouse sensitivity. Tab navigates controls. Enter activates
the focused button (Explore on opening). In Explore use physical WASD and
mouse look. Esc or focus loss releases the pointer and returns to the
selected view. F1 also returns and opens controls. Quit closes the app.

## Stage 02 renders

[Room](docs/screenshots/room.jpg) · [Desk](docs/screenshots/desk.jpg) · [Window](docs/screenshots/window.jpg)

The clock follows world time. Use E while aiming in Explore.
With a graphical display, capture the test views to Godot's user:// directory:

```sh
godot --resolution 1920x1080 --path . --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
```

## Stage 05 · Environment

[Руководство по ручной проверке](docs/MANUAL_TEST_RU.md)

F1 opens the environment controls. Dawn (06:00), Blue Hour (19:00)
and Night (23:00) select manual time. The slider shows the target.
Local time samples the OS clock in the current time zone once per second.
Pause freezes atmospheric transitions and rain animation. Resume samples
the clock again. Rain off means Clear. Reduce motion removes streaks and
camera drift while retaining rain haze. Interior lights switches the lamp
and shelf light independently of daylight. Reset returns to manual Blue
Hour and Clear. Changes save automatically in user://first_light.json.

[Dawn](docs/screenshots/dawn.jpg) · [Blue Hour](docs/screenshots/blue-hour.jpg) · [Night](docs/screenshots/night.jpg) · [Rain](docs/screenshots/rain.jpg)

F1 → Creator (or C during Explore) opens the window console. Choose an item
type or select an existing item. Click the tabletop to move the preview,
use Q/E to rotate, choose tint and enable or disable its compatible action.
Apply commits the edit. Delete asks for confirmation. Esc discards a preview.
Aim at a lamp, screen, clock, window or placed item in Explore and press E.

Settings offers Ambient 15/30 FPS and Low (400 rain streaks, no shadows),
Medium (1000 with shadows), High (1800 with shadows and 2× MSAA). Explore
targets 60. F11 toggles fullscreen. Esc exits fullscreen. Unfocused windows
request 5 FPS and stop weather updates.

Settings → Test signal enables a deterministic, silent three-band envelope
for the city windows. The slider scales the response (up to 18% additional
lit-window emission). Reduce motion or disable the signal to fade it out.
It starts off every run. System audio is unavailable. No microphone,
audio capture, recording, playback or transmission is used.
