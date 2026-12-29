# Visual direction — Horizon Apartment

## Non-negotiable experience
Quiet, modern, understated, melancholy, lived-in. A personal digital home, not a neon gaming UI, browser landing page, dashboard or stock primitive demo. Artistic target: stylized realism, tangible materials, intentional framing. Use reference art in assets/references when supplied, as inspiration for composition, not as a flat background or geometry extraction. No requirement to pixel-match a concept reference; preserve character and drawability with actual 3D meshes.

## World layout
Working first world: small elevated apartment studio, approx 8 m × 6 m × 3.2 m (adjust after walking test).
- Origin/coordinate convention documented; plan in room-local coordinates; walking path at least ~1 m between furnishings. Camera at ~1.55–1.70 m, FOV around 60–75 degrees; actual framing validate.
- Primary window at far/right side, floor-to-ceiling panels and thin dark frames. Through it: skyline with distinct building silhouettes, believable distant scale, offset depths and sparse lit windows. Horizon haze, subtly warm late-sunset band; reflection limited to plausible surfaces.
- Foreground/left: walnut desk with monitor, lamp, notebook/book stack, small decor. Lamp is the warm visual anchor; monitor not a gigantic interface billboard.
- Midground: sofa/low seating, soft textile, small table or books, plant; clear walking space. Keep uncluttered negative space; distribute small detail in clusters.
- Curtain/blind physically at window, not a screen overlay. Interactive clock readable from appropriate distance. Windows should be visually transparent or provide a plausible open view, not an inaccessible plane-only painting.
- Default camera near entrance/side, at human eye level looking diagonally through room toward wide city view; desk/human-scale objects on left, window/city in upper-right, floor leading lines. Secondary camera close to desk/windows; avoid fisheye. Camera motion subtle, opt-out.
- Interior warm pools from low-intensity lamps; cool exterior, readable unlit surfaces, no crushed blacks. Emission only on logical sources; use shadows, ambient fill, reflection approximations, atmospheric depth, subtle glow where renderer supports it. Keep scene navigable in every preset.

## Palette targets (not hard constraints)
| role | hex |
|---|---|
| midnight exterior | #151B2F |
| cool slate | #333E55 |
| violet haze | #69627E |
| dusty rose horizon | #C28F9A |
| warm practical light | #F1BD7C |
| deep walnut | #4B3832 |
| warm fabric / paper | #C1B5A5 |
| optional accent | #936978 |
Lighting/material colors are scene-level choices, not a mandatory always-purple identity. Dawn cooler/brighter, Blue Hour richly mixed, Night dark but readable. Use real materials (wood grain/procedural pattern, fabric roughness, metal frames, glass), bevel hard edges, choose proportions, shadows and deliberate object clustering. Avoid everything being boxy, glossy plastic, or material-less gray.

## UI
Let the world breathe. Default Ambient has absolutely minimal controls; in standalone one clear compact access to menu; in native host menu via separate safe control path, no desktop takeover. Immersive has a small contextual interaction indicator only while aiming at interactable; subtle crosshair optional. Creator may have a compact side inspector surfaced only in Creator. Environment panel: time slider + time mode, preset controls, weather, lighting and motion/audio toggles; controls must actually work. No filler copy, dashboard cards, arbitrary numbers, large titles/branding, permanently visible sidebars, fake Spotify/player. Neutral dark low-opacity panels, subtle lines, warm-white type, muted violet/amber accent, restrained animation. Typography legible, generous padding, keyboard focus, accessible labels.

## Quality review (perform, not merely describe)
Capture an actual game render at 1920×1080 (or report available resolution) of default Blue Hour, Night, Rain, and second camera, plus UI in interaction and Creator modes. Do not present concept art as screenshot. Inspect each for spatial depth, geometry collisions/holes, clipping, over/under exposure, visual coherence, empty cube test, readable interaction labels, texture scale, horizon. Compare with reference qualities rather than exact pixel comparison. Iterate materials, lighting and camera until scene feels intentionally designed. If Codex renderer unavailable use documented manual review on Denis's machine; mark visual gate NOT RUN.
