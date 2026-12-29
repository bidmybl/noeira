# First Light 0.1.0 development gate

**Standalone prototype.** This assessment covers the local build of
Horizon Apartment. No release tag, native wallpaper beta or publication.
Use [manual checks](MANUAL_TEST_RU.md) and [platform checks](DESKTOP.md).

| Requirement | Outcome | Evidence / open gate |
|---|---|---|
| FL-01 | PASS | Clean import, default main scene and documented standalone launch |
| FL-02 | PASS local | Reviewed both rendered cameras, parallax, aisle, blue hour, night, dawn, rain. User art approval remains open |
| FL-03 | PASS automated | One camera, bounded walk, input clearing, focus notifications, mouse capture and Esc. Physical desktop switches NOT RUN |
| FL-04 | PASS | Clock injection, cyclic interpolation, presets, local/manual selection, pause and rendered lighting |
| FL-05 | PASS | Exterior instanced streaks, rain haze, off/reduced modes and rendered rain |
| FL-06 | PASS automated | Aim and E on lamp, blind and display state, clock time. Physical aiming on each object NOT RUN |
| FL-07 | PASS automated | Three prefab types, ray/plane movement, rotation, tint, binding, invalid placements, delete dialog |
| FL-08 | PASS | Separate processes, backup, malformed schema and action paths, confirmed reset and safe camera restart |
| FL-09 | PASS automated | H, F1, Enter, Esc, menu and inspector captures, 1080p to 720p resize. Full physical keyboard pass NOT RUN |
| FL-10 | PASS synthetic | Deterministic opt-in signal, clamp, smoothing, disconnect, off. System loopback NOT RUN, no physical source |
| FL-11 | NOT RUN | Standalone fallback and mock lifecycle only, no Windows shell on this machine |
| FL-12 | PASS controls / NOT RUN GPU | Quality, caps, reduced motion and focus slowdown tested. Software frame rates below interactive targets |
| FL-13 | PASS local | Version pin, manifest, check runner, export presets and instructions. Hosted CI NOT RUN here |
| FL-14 | PASS architecture | WorldDescriptor and validated action registry. Workspace DEFERRED per scope |

## Visual and platform limits

The desk light, warm and cool contrast, layered skyline and occluding furniture
are visible from the two viewpoints. The art is more angular than the supplied
concept. Soft furnishings, vegetation and building silhouettes have less
variation. No concept pixels enter the runtime. No claims of visual sign-off
on the user's machine. The editor supports the window console only.

Before promotion, run the manual workflow on a physical target at both
resolutions, including focus changes, E on all four objects, Creator edits,
restart and exit. Capture default and desk views and review at full size.
Repeat the timed command from README on the intended GPU, record driver,
compositor, CPU/GPU utilization, window visibility and frame pacing.
Keep native and audio gates independent. Do not enable a native adapter
without explicit opt-in and the Windows recovery checks.

## Reproduction

Use the pinned editor and matching templates. Run from the repository root.
See README for CLI commands. Test saves use separate randomized names. The
runner deliberately submits malformed and future-schema data, producing
expected invalid-save warnings. A Godot error or missing success marker
fails the runner. GUI input is injected through Godot in a virtual display.

## Rendering samples

Debian 13 x86_64, AMD EPYC 9V74 guest with four CPU quota, Xvfb :92,
OpenGL 4.5 Compatibility, Mesa 25.0.7 llvmpipe LLVM 19.1.7 software driver,
Godot 4.7.2 standard editor runtime at 1920×1080, VSync unavailable.
No hardware graphics device. Same fixed Room view at 19:00, no drift.
Ran the README performance command. Times use monotonic wall time between
post-draw events. Each case followed four warm-up frames. Headless checks
and export work overlapped parts of the later samples. Treat these numbers
as diagnostics of this VM only, not hardware predictions.

| Case | Weather | Cap | Frames | Seconds | Mean FPS | p95 frame ms |
|---|---|---:|---:|---:|---:|---:|
| Ambient Low | Clear | 15 | 270 | 60.00 | 4.50 | 402.32 |
| Ambient Medium | Rain | 30 | 127 | 60.35 | 2.10 | 788.86 |
| Ambient High | Rain | 30 | 56 | 61.97 | 0.90 | 2006.21 |
| Explore Medium, stationary | Clear | 60 | 142 | 60.12 | 2.36 | 796.66 |
| Inactive Medium before idle fix | Rain paused | 5 | 139 | 60.26 | 2.31 | 774.82 |

FAIL interactive performance on this software renderer. No crash across
five consecutive samples (302.7 seconds). Engine static memory started at
44,301,212 bytes and ended at 44,616,088. After the first quality change
it stayed near 44.61 MB at sample boundaries. This does not measure total
driver memory or establish long-term leak freedom. Process CPU spot checks
were around 300–330% on the software renderer. Physical GPU usage and
real window occlusion NOT RUN.

The initial inactive cap was above achievable software throughput. Enabled
Godot low processor usage mode while inactive. Repeated the performance
command with `-- --inactive-only` on the same display. Exactly one redraw
in 60.08 seconds, followed by a rendered frame on reactivation. This used
the application's inactive path, not physical minimization. Active rendering
settings did not change. The final script counts inactive redraws separately
so sleeping between renders cannot block the timer.

## Export and asset audit

Verified Godot_v4.7.2-stable_export_templates.tpz against upstream 4.7.2
SHA512-SUMS.txt. Used the matching standard Linux and Windows x86_64
templates and the README export commands with absolute output paths
outside Git. Both embedded exports completed. Linux ELF ran on Debian
with `--headless --quit-after 4 -- --no-save` and also with
`--audio-driver Dummy --write-movie /tmp/release.png --quit-after 3 -- --no-save`.
Reviewed frame 2 at 1280×720. Windows GUI PE32+ was generated unsigned.
Windows execution and Fedora execution NOT RUN.

Checked ZIP CRC, compared archived programs byte-for-byte against exports
and generated SHA-256 sums. Both packages contain the manual and Godot
license and third-party notices from the pinned upstream tag. No installer
or executable committed. Checked pack logs for exclusion of tests, docs
and references. Runtime code uses local meshes, shaders and Godot defaults.
No static credential, executable download, audio input, network dependency
or user state was included in the repository. See the asset manifest.
