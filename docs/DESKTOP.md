# Desktop host gate

This build runs standalone on every platform. F11 only changes window mode.
DesktopHost reports Godot OS and display driver, available Linux session and
desktop metadata, and native=false. No native handle changes are performed.
The application never requests attachment. No background helper, global
hook, system wallpaper change, autostart, elevation or polling is installed.

## Future Windows experiment, gated on a physical session and explicit opt-in

1. Record OS build, DPI scaling, single monitor resolution and refresh rate.
   Begin in a normal window. Keep a separate normal control window with
   Detach and Quit available before attempting any attachment.
2. In an isolated Windows adapter use the renderer's native window handle.
   Verify the shell process and behind-icons host for this exact build.
   An undocumented WorkerW layout is fragile. Decline attachment if host
   ownership, ordering, scaling or input transparency cannot be verified.
   IDesktopWallpaper only sets image files.
3. Save original parent, style and bounds. Do not steal focus or make
   the window topmost. Check every transition and roll back on error.
   Detach before immersive mode and destruction. On loss of the shell
   host stop rendering and recover standalone without automatic reattach.
4. Only after a safe dry run, measure attach/detach latency and verify
   icon selection, taskbar, typing in ordinary apps, resizing, DPI changes
   and safe exit. Check restart of Explorer only when safe, app crash,
   sleep/resume and process shutdown. Verify no remaining helper or changed
   settings. If stuck, stop the test process through Task Manager and
   disable the adapter. Any unrecovered state fails the gate.

## Fedora

Record Fedora version, GPU, desktop, compositor and XDG_SESSION_TYPE.
Run the Linux x86_64 build from a terminal in a graphical session. Check
resize, F11, Esc, Alt+Tab, mouse release and quit. Native hosting on Linux
is deferred. Wayland placement depends on compositor policy.
