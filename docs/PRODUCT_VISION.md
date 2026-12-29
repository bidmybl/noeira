# Product vision (29 Dec 2026)

## Approved by Denis
- NOEIRA (formerly also called NEXUS) is first and foremost a **living desktop environment**, simultaneously an interactive virtual world; not a conventional productivity app.
- 70% of the long-term visual identity: fully interactive 3D worlds. 15% abstract generative art; 15% atmospheric artistic scenes. This is a direction, not a requirement to fill the first release with multiple types of content.
- User influences atmosphere and objects; the world should feel alive, not just play a movie.
- Initially a private personal project. Long-term open-source or commercialization is undecided. Current repository metadata says public, so treat all committed assets/data as potentially visible.
- Future separate aesthetically coherent workspace for notes and tools. ALSO support user-created interactive objects within worlds. Do not make notes accessible only by walking to an object.
- Vision: the environment is the primary experience; utility modules are secondary. Work should remain practical with a normal OS.

## Product pillars
1. Immersion: strong visual composition, real 3D camera/parallax, lighting and spatial coherence.
2. Interaction: environment changes as a result of user actions; readable object affordances without an MMO HUD.
3. Personalization: modify objects and atmosphere; saved state persists between sessions.
4. Utility: desktop doesn't become unusable; practical functions in future Workspace and optional world objects.
5. Continuity: the same world is there on the next launch. Local, offline-first, user-controlled.

## Working hypotheses for First Light (not yet user-approved)
- Godot 4.x; GDScript; one original apartment at a blue-hour city skyline (Horizon Apartment); stylized realism rather than photorealism. Chosen to make a bounded, rich world with fewer assets and clear everyday interactions. Design should remain extensible to unrelated environments and visual styles.
- Camera presets plus optional first-person exploration; no avatar/character creation. Independent world package now; hub/portals not selected.
- Initial intended OS target: Windows desktop integration experimental; Fedora standalone. Actual Linux desktop compositor and Windows version still unknown. Don't require both native wallpaper systems for prototype.
- The first world initially English UI; Russian localization later if desired. Scene title, room layout, palette, naming and technology are provisional.
- Future modules: World Engine (3D, generative art, artistic scenes, objects, editor), Workspace (notes, tasks, knowledge), Intelligence (AI, semantic search, automation). No placeholder AI/chat or CRUD dashboard in First Light.

## User journey
Open NOEIRA → behold Horizon Apartment, initially a quiet desktop-adjacent view → select a time/atmosphere preset → enter immersive mode, explore, toggle light/open curtain/change object color → add a useful predefined object in a lightweight editor → return to calm view → close/reopen and state is restored.
Eventually enable live desktop host (only if proven), ordinary windows/icons still usable, and freely enter Immersive. Future Workspace is a separate mode with shared context, not a requirement of v0.1.
