# First Light execution status
Stages 00–08 assessed. Standalone prototype. Physical desktop and GPU checks pending.

| Stage | Status | Last evidence |
|---|---|---|
| 00 Bootstrap | PASS | Local FL-01 and FL-13 foundation, see below |
| 01 Runtime | PASS automated | Physical input pending |
| 02 First World | Review | Automated PASS, see captures below |
| 03 Environment | PASS automated | FL-04 and FL-05, desktop feedback pending |
| 04 Objects | PASS automated | Creator, backup and restart |
| 05 Shell | PASS automated | Theme, resize, quality, power |
| 06 Audio | PASS test signal | Real loopback unavailable |
| 07 Desktop | Standalone only | Physical FL-11 NOT RUN |
| 08 Release | Prototype | See RELEASE.md for FL-01 through FL-14 |

## Assumptions/decision log
- A01: First world = Horizon Apartment, stylized realism; proposed, easy to revise.
- A02: Godot 4 stable/GDScript, 4.7.2.stable.official.ed1daf0bf pinned.
- A03: Windows-first native host spike, Fedora standalone; actual OS/compositor to establish.
- A04: notes/AI deferred; 70/15/15 is long-term direction.

## Stage report template (append per stage)
- Date/stage/status:
- Environment (OS/engine/renderer/GPU, if relevant):
- Changes / acceptance IDs:
- Exact commands + real outcomes:
- Manual checks/screenshots:
- Open issues/blockers/drift:
- Commit subject (hash in handoff or subsequent record; don't amend to insert hash):
- Next:

## 2026-12-29 · Stage 00 · PASS (bootstrap scope)

Debian 13 x86_64, preinstalled Godot 4.7.2.stable.official.ed1daf0bf.
Compatibility for software OpenGL testing and portability. Forward+ remains
unverified. Root project, static scene composition, no backend. Add script,
UI and native directories as their implementations arrive.

- PASS — godot --version and godot --help, checked flags against godot-docs
  4.7 tutorials/editor/command_line_tutorial.rst. Used writable temporary XDG
  cache, config and data directories in the sandbox.
- PASS — python3 tools/check.py (exit 0). Runs godot --headless --path .
  with --import, then --quit-after 3, then --script res://tests/run_tests.gd.
  One test checked initialization, active camera, light and visible floor mesh.
- PASS — same command in an isolated copy with Floor lookup changed to
  MissingFloor produced Missing floor geometry and exit 1. No fault in checkout.
- PASS — DISPLAY=:92 godot --path . --audio-driver Dummy --write-movie /tmp/light.png --quit-after 2
  on temporary Xvfb with Mesa llvmpipe. Inspected /tmp/light00000001.png
  (1280×720, ephemeral). Warm desk left, sofa right, layered skyline visible.
  Virtual display lacks VSync control. No hardware performance inference.
- PASS — workflow YAML parsed locally, git diff --cached --check on implementation.
  NOT RUN — GitHub Actions. SHA512 pinned from upstream release sums.
  Remote had no branches. Push trigger includes feat/first-light and main,
  PR target main. Local commits only.
- NOT RUN — release visual gate, exports, GPU performance, physical Windows
  and Fedora. FL-01/13 only cover setup here. FL-02 through FL-12 and FL-14
  remain outside stage 00. No native host. Windows shell embedding may break
  on Explorer restart or disturb focus/icons. Require opt-in, detach and
  physical recovery tests before any native claim. Fedora standalone needs
  resize/fullscreen checks with compositor and session recorded. Wayland
  placement varies by compositor, native Linux deferred.

Commits: docs: import First Light project kit and concept reference,
chore: bootstrap Godot project with Horizon Apartment blockout,
ci: validate Godot startup and scene initialization.
Next: codex/01_RUNTIME.md only after explicit authorization.

## 2026-12-29 · Stage 01 · Runtime

Stage 00 revalidated and pushed to feat/first-light at ec293fc.
FL-03 automated PASS, manual pending. FL-02/09 foundations only.
WorldDescriptor owns scene, presets and horizontal bounds. AppController
keeps one camera and one room. Creator state has no UI until stage 04.
Fixed-height walking at 1.6 m, 2.2 m/s, vertical FOV 62 degrees. Axis sweeps
with 28 cm clearance on each side block furniture and window crossings.
Desk to sofa horizontal gap 1.725 m leaves 1.165 m for the camera center.
Update footprints when changing furniture. No new runtime assets.

- PASS — python3 tools/check.py, Godot 4.7.2 Debian 13. Import, startup,
  scene initialization and 31 runtime checks including movement, transitions,
  drift, room identity, camera count, bounds, Esc and focus recovery.
- PASS — DISPLAY=:92 godot --path . --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
  (Xvfb, Mesa llvmpipe Compatibility, 1280×720, 34 checks). Injected viewport
  events and focus notification, checked captured/visible mouse modes.
  Inspected user://desk.png and user://panel.png in temporary XDG data.
  Corrected transposed preset bases after visual review and added a monitor
  frustum check. Confirmed desk framing and room menu on rerun.
- NOT RUN — physical keyboard, mouse, GPU, Windows/Fedora and remote CI.
  On desktop run godot --path . and follow README. Walk against walls,
  desk and sofa, Alt-Tab while holding W, release W outside and return.
  Verify free pointer, stationary reentry, then Esc and F1 recovery.

Commits: feat: implement world runtime and camera modes,
test: verify navigation and document runtime controls.
Next: codex/02_FIRST_WORLD.md pending approval.

## 2026-12-29 · Stage 02 · Visual review pending

FL-02 original Horizon Apartment geometry and static Blue Hour, FL-03 two
reframed views at 57° vertical FOV, updated furniture clearance. Added desk
and rail markers. Original sources recorded in assets/runtime/ASSET_MANIFEST.md.

- PASS — clean indexed checkout via git checkout-index --all --prefix="$temp/"
  in an empty temporary directory, then python3 tools/check.py there. Godot
  4.7.2 import, startup and 37 checks. 423 interior meshes (<500), 534 city
  instances in one MultiMesh (<900). Counts are regression limits only.
- PASS — DISPLAY=:92 godot --resolution 1920x1080 --path . --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
  on Debian 13 Xvfb Mesa llvmpipe Compatibility. 42 checks including capture,
  swept movement through the central aisle, furniture collisions and projected
  monitor versus rooftop displacement. Used a generated roof marker so the
  headless renderer needs no GPU instance buffer readback. Moved the wall
  test off the new table and tested chair and table separately.
- Inspected Godot renders before and after changes. Moved oversized near
  towers farther away, added wall shelves, reduced table glare, added clock
  ticks and monitor landscape. Final 1920×1080 JPEGs in docs/screenshots/
  (room.jpg, desk.jpg, window.jpg). Concept never loaded by the application.
- NOT RUN — GPU performance, physical walk test, Windows/Fedora and remote CI.
  On desktop use F1 then Explore, walk around the chair and sofa to the
  window, inspect skyline depth, turn back toward the desk and press Esc.
  Skyline and furnishings remain stylized. User visual acceptance pending.

Commits: feat: build Horizon Apartment world, docs: record stage 02 validation and renders.
Next: codex/03_ENVIRONMENT.md only after approval.

## 2026-12-29 · Stage 03 · Living environment

FL-04 and FL-05. Session state survives camera changes. Manual 19:00 and
Clear on restart. Optional OS local clock, shortest cyclic transitions,
pause and independent interior lighting. Fixed seeded pool of 1800 exterior
streaks, with motion disabled by Reduce motion and haze retained. No API.

- PASS — clean indexed copy from git checkout-index --all --prefix="$temp/"
  then python3 tools/check.py in that directory. Import, startup and 58 checks,
  including injected midnight wrap, bounds, pause/resume, weather and mode
  recovery. Fixed an initial shutdown leak by passing state as signal data
  instead of retaining it in its own callback.
- PASS — DISPLAY=:92 godot --resolution 1920x1080 --path . --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
  on Debian 13, Godot 4.7.2 Compatibility, Xvfb Mesa llvmpipe. 66 checks.
  Inspected Dawn, Blue Hour, Night, Rain and F1 panel. Reduced sun specular
  after spotting glare on the desk and reviewed the revised dawn frame.
  See docs/screenshots/{dawn,blue-hour,night,rain}.jpg.
- NOT RUN — Windows/Fedora physical input, hardware performance and hosted CI.
  See MANUAL_TEST_RU.md for desktop steps. User art review pending.
  The analog clock is decorative until object interactions.

Commits: feat: add dynamic time and weather, docs: add manual testing guide and atmosphere captures.
Next: codex/04_OBJECTS.md pending approval.

## 2026-12-29 · Stage 04 · FL-06/07/08

Godot 4.7.2 Debian 13. Added bounded ray/AABB interactions, a console editor
and user://first_light.json schema 1. Conservative circular footprints and
six-item limit. Fixed numeric JSON validation and replacement of old state.
PASS python3 tools/check.py (84 runtime checks, separate write/read processes,
including pending-save exit, safe reload and confirmed reset). Invalid save
warnings expected for corrupt and future schema fixtures. PASS DISPLAY=:92
godot --resolution 1920x1080 --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
(94 checks, Xvfb llvmpipe). Inspected user://creator.png and interact.png.
Physical desktop input NOT RUN. Next: shell and quality.

## Stage 05 · FL-09/12 controls

PASS python3 tools/check.py (90 checks and write/read/reset) plus Stage 04
capture command (103 checks). Compared /tmp/before5.png with user://panel.png,
small.png and settings.png at 1920×1080 and 1280×720. Tabs fit. Tested F1,
Enter, Esc, focus release, inactive 5 FPS setting and restoration, presets
and 15/30/60 limits. These are configuration checks, not measured FPS.
Desktop occlusion detection unavailable. Next: opt-in signal visualization.

## Stage 06 · FL-10 partial

Off by default. Synthetic bounded features drive lit windows only. PASS
godot --headless --script res://tests/run_tests.gd (98) and Stage 04 GUI
command (112). Compared user://room.png and reactive.png, changed illuminated
windows, 15373 different pixels (ImageMagick compare -metric AE). Debian
container has no /dev/snd, Pulse socket or PipeWire endpoint. No microphone
substitute. Physical system loopback NOT RUN. Next: host capabilities.

## Stage 07 · FL-11 NOT RUN

Debian Linux, virtual X11 session. PASS godot --headless --script
res://tests/run_tests.gd (104 checks). Unsupported provider and simulated
lifecycle only. No physical Windows session or explicit native opt-in.
See DESKTOP.md for adapter plan and physical gates. Fedora NOT RUN.
Next: release assessment.

## Stage 08 · First Light 0.1.0-dev · Standalone prototype

See [release checklist](RELEASE.md) for all FL gates, timings, open
platform checks and export results. Commits 05f2530 (objects), 202f1e8
(shell), 94d8b60 (audio), aa7551e (host). Stage 08 includes export presets,
the idle redraw fix and stricter validation. Opening a delete dialog used
to trigger window focus recovery and could crash Godot. Modal focus is
now distinct from application focus loss. Added a dialog regression test.

- PASS — git checkout-index --all --prefix="$temp/" into an empty directory
  then python3 tools/check.py. Clean import, start, 117 runtime checks,
  separate restart write/read and reset.
- PASS — DISPLAY=:92 godot --resolution 1920x1080 --audio-driver Dummy --script res://tests/run_tests.gd -- --capture
  (131 checks). Reviewed both views, light, weather, interactions, editor
  and resized UI. Current JPEG evidence in docs/screenshots/ including
  blue-hour.jpg, desk.jpg, creator.jpg, interact.jpg and settings.jpg.
- PASS sampling — DISPLAY=:92 godot --resolution 1920x1080 --audio-driver Dummy --script res://tests/performance.gd
  plus repeat with -- --inactive-only. Software interactive rates FAIL,
  physical GPU metrics NOT RUN. Idle redraws reduced from 139 to 1 in 60s.
- PASS both x86_64 exports, Linux graphical smoke and archive verification.
  Physical Windows, Fedora, native shell host and system loopback NOT RUN.
  Binaries supplied separately. Branch pushes authorized by user.
  No release published or tagged.
- Next: physical checks and visual feedback per MANUAL_TEST_RU.md.
