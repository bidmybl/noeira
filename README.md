# NOEIRA · First Light
0.1.0-dev · Stage 00 · Offline standalone 3D blockout.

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
using the OS close control. The view is fixed. No interaction or host integration yet.

Compatibility renderer (OpenGL). Room origin at floor center, +Y up, -Z toward
the skyline, one unit per meter. See [status](docs/STATUS.md) for evidence
and platform limits. Export presets belong to stage 08.
