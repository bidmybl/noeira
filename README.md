# NOEIRA · First Light
0.1.0-dev · Stage 02 · Horizon Apartment · Offline 3D prototype.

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

Blue Hour is static. Clock hands and screen artwork are decorative at this stage.
With a graphical display, capture the test views to Godot's user:// directory:

```sh
godot --resolution 1920x1080 --path . --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
```
