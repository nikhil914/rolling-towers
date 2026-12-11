# Build plan

Derived from the [feasibility study](feasibility-study.md) and the [build prompts](ai-build-prompts.md). Each phase lands as one pull request. Phases follow the v1.0 release plan: the shared shell plus Rolling Towers, Friendly Fire Defense and Tiny Island Builder. Bridge on a Budget and Ant Colony Commander follow as v1.1 and v1.2.

Every phase must meet the definition of done in CLAUDE.md: the GUT suite passes headless, the project boots headless for 600 frames with no errors or warnings, and the PR lists what to check on a phone.

Engine: Godot 4.6.3 stable. Tests: GUT 9.6.1 in `addons/gut`.

## Phase 1: project scaffold and shared shell

Build prompt 1.

- `project.godot`: Compatibility renderer, landscape, 1920x1080, `canvas_items` stretch, `expand` aspect, touch-from-mouse emulation.
- Autoloads in `res://shared/`: Save (versioned `user://save.json` with `migrate()`), Economy (shared coins, never negative), Audio (Music and SFX buses), Ads (stub that rewards at once in debug), plus a Router for fades and back handling.
- Main menu with five game cards (title, best stars, lock state), a settings screen, and a placeholder scene per game.
- 0.25 s fade between scenes. Android back returns to the menu, and asks to quit from the menu.
- Tests: save round trip, migrate 0 to 1, spend fails when short, unlock persists.

Phone check: menu, back gesture, settings and coins survive an app restart.

## Phase 2: Rolling Towers grey-box prototype

Build prompt 2. Reusable path, wave, enemy, targeting and economy code goes in `res://shared/td/`.

- One map, one enemy path, three rails. Lose at 20 leaks, win after wave 10.
- Drag towers along rails at a capped speed, drawn above the finger. Towers fire while moving at a reduced rate, keep spacing on a shared rail, and slow motion runs while a finger is down.
- Bolt, Mortar and Frost towers bought by dragging from a bottom bar onto a rail.
- Waves and towers in `.tres` files; entry arrows 2.5 s before each group; stars saved through Save.
- Debug overlay and keys in debug builds. Pooled enemies and projectiles.
- Tests: closest-offset clamping, capped movement per tick, rail spacing, wave parsing, leak and lose logic, targeting order, star thresholds.

**Fun gate (human).** After this phase, play three runs yourself, then hand it to five testers. Continue only if three of five want another run. Phases 3 onward are built straight after this one, so tuning notes from the gate feed into a follow-up PR instead of blocking the work.

## Phase 3: Rolling Towers vertical slice

Build prompt 3, minus play-test tuning until notes exist.

- Two upgrade tiers per tower plus a rail motor upgrade; selling refunds 70% of total spent.
- Pause, 1x/2x speed, a results screen with stars written through Save, retry.
- First-run hints on wave 1. Hit flash, screen shake on leaks, haptic tick on placement (respects settings).
- Two more maps with their own waves, unlocked by stars.
- `third_party/LICENSES.md` for any external file.
- Tests: upgrades, selling, map unlock rules.

## Phase 4: Friendly Fire Defense

Build prompt 4, on top of `shared/td/`.

- Build spots instead of rails, a base with HP, missed shots keep flying and hit the base, towers (2 s stun) and walls.
- Line-of-fire preview while placing. Walls as a cheap buildable with HP.
- Three maps of ten waves from `.tres` files.
- Tests: a miss travels past its target, stray shots damage the base, walls absorb shots, stunned towers hold fire.

## Phase 5: Tiny Island Builder

Build prompt 5.

- 9x9 island in water, three building offers per turn, six building types with adjacency scores in `buildings.tres`.
- Score preview with highlighted neighbours. The outer ring floods every five turns.
- Game ends when no empty land is left. Daily island seeded from the date.
- Tests: table-driven scoring, ring maths, flooding, end condition, seeded offers.

## Phase 6: release prep for v1.0

Build prompt 8. Needs answers from you before it can finish:

- **Package name.** Not invented; you choose it.
- **Icons** in `res://art/icon/`.
- **Ads or analytics.** None are added. Options are listed for you to choose.

Work that does not need you: the export preset (AAB, Gradle build, target SDK 36, one place for version code and name), `tools/build_release.sh`, store text drafts, a video shot list, the privacy policy for nikhil914.github.io, and the release checklist in `docs/store/release.md`.

You do: create the signing keystore, set the `GODOT_ANDROID_KEYSTORE_RELEASE_*` variables, install the Android build template, build the AAB, and run the 14-day closed test with at least 12 testers.

## Later updates

- v1.1 Bridge on a Budget (build prompt 6): custom Verlet truss solver, ten levels.
- v1.2 Ant Colony Commander (build prompt 7): scent-field swarm, eight levels, bench scene.

These start once v1.0 is in closed test.
