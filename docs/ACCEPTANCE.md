# Acceptance and quality gates

Mark each PASS / FAIL / NOT RUN (reason) / DEFERRED (authorized scope). Include evidence, not just checkboxes. A future task or simulator is not proof of real functionality. FL IDs in V0.1_SPEC.

## Automated
- FL-01/13: verified Godot version and commands, clean headless project import/start, test runner exits nonzero on failure, documented reproducible steps. Test scripts fail when assertions intentionally fail (verify once, remove intentional failure afterward). CI config is not CI execution; record actual run if available.
- FL-03/09: test valid mode transitions, input state release on mode changes/focus loss, safe control recovery; no duplicate active camera. Actual keyboard/mouse manual test separate.
- FL-04/05: time boundary (0 / 23.99 / wrap), real/manual selection with injected clock, preset values, rain toggle, reduce motion toggle, clamping, state transitions.
- FL-06/07: action registry valid/invalid action and object type; duplicate ID rejection, out-of-bounds transform rejection, add/move/rotate/remove, compatible property changes, state dispatch. Test corrupted/unknown data.
- FL-08: restart roundtrip via temp sandbox, distinct IDs, defaults, unknown/corrupt schema recovery, safe write and reset confirmation behavior.
- FL-10: zero input, synthetic band envelope, clamp, disable/disconnect/decay, no capture if disabled. Real source requires physical test.
- FL-11: platform host capability, unsupported fallback, attach error path and teardown in fake test adapter ONLY for lifecycle; never label this physical integration.

## Manual visible checks (actual application running)
1. Start clean → render room at Blue Hour; screenshots without menu, with menu, alternate camera. Actual geometry has parallax; walk around furniture, no obvious holes, ability to see desk/window details. Compare visual qualities in VISUAL_DIRECTION. If render environment unavailable mark visual checks NOT RUN.
2. Ambient → enter Immersive → WASD/look/E → operate lamp, blind, monitor, check clock → Esc. No stuck pointer, no inaccessible controls; focus loss releases capture.
3. Change Dawn/Blue Hour/Night and Clear/Rain; time changes physically affect lights/sky/city; rain outside, low motion works; screenshot each relevant view.
4. Creator: place lamp/decor/clock, move/rotate, change allowed property and bind compatible action, remove one; no invalid placement/surface clipping; close/reopen, retained state. Reset requires confirmation.
5. UI at 1280×720 and 1920×1080, read labels, keyboard navigation, resize, no clipped controls, no irrelevant panels; ambient overlay hidden when requested; no nonfunctional buttons.
6. Audio: deterministic visual envelope clearly marked test; real system source if supported opt in, observe visual change without recording, disconnect and verify decay; opt-out disables capture. Otherwise NOT RUN/DEFERRED for real source.
7. Performance: for each tested quality at 1080p record hardware/OS/renderer, 60s sample, FPS avg/min or frame-time percentiles if instrumentation supports, CPU/GPU usage if available, defined view/weather, FPS cap and actual result. Target (not measured facts): Ambient at most ~30 FPS and low 15; Immersive target 60 on capable hardware. Record pause/hidden behavior, no repeated memory growth during 5-minute run; subjective responsiveness. If no GPU, mark NOT RUN; do not promise arbitrary hardware performance.
8. Native Windows gate (FL-11 only on actual supported Windows): opt-in host → desktop icons/taskbar/windows remain usable, no stolen keyboard, no overlay always-on-top, correct screen sizing; detach/exit and fallback → verify ordinary desktop restored; restart shell/session and ensure renderer is safely detached or recovered, no stuck OS state; sleep/resume check if safe; if any destructive/unreliable outcome stop and mark experimental/FAIL. Record Windows version, monitor/resolution and test steps. No system settings altered silently. Fedora standalone check in real session; note DE/compositor and session type, test resize and fullscreen; native Linux not part of v0.1. If unsupported environment, don't simulate with mock and pass.
9. Export when templates available: run actual Windows/Linux binary on relevant host; otherwise note artifact not built/not run. No executable releases in repository.

## Release decision
P0 implemented and observed (including visual gate) → standalone First Light candidate. If P0 missing: prototype only, not a finished release. P1 desktop integration physically verified → native desktop beta may be advertised for the tested configuration; otherwise clearly standalone prototype/candidate, desktop-host milestone blocked. No remote tag/publish/push unless Denis asks.
