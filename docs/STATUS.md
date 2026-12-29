# First Light execution status
Stage 00 complete locally. Prototype only. Later stages require approval.

| Stage | Status | Last evidence |
|---|---|---|
| 00 Bootstrap | PASS | Local FL-01 and FL-13 foundation, see below |
| 01 Runtime | TODO | — |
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
