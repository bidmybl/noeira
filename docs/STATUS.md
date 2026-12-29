# First Light execution status
Stage 01 implemented. Prototype only. Later stages require approval.

| Stage | Status | Last evidence |
|---|---|---|
| 00 Bootstrap | PASS | Local FL-01 and FL-13 foundation, see below |
| 01 Runtime | PASS automated | Physical input pending |
| 02 First World | TODO | — |
| 03 Environment | TODO | — |
| 04 Objects | TODO | — |
| 05 Shell | TODO | — |
| 06 Audio | TODO | — |
| 07 Desktop | TODO | — |
| 08 Release | TODO | — |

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
