# Pantry Merge: handoff

> Pantry Merge now lives in its own repository, [nikhil914/pantry-merge](https://github.com/nikhil914/pantry-merge). Its current handoff report is [docs/handoff.md](https://github.com/nikhil914/pantry-merge/blob/main/docs/handoff.md) there. This copy describes `apps/pantry_merge/` in this repository as it was before the split.

Everything needed to pick up Pantry Merge as its own project, without reading the rest of the repository first.

## At a glance

| | |
|---|---|
| Game | Pantry Merge |
| Type | Standalone Android app, portrait |
| Package | `com.redbrickdev.pantrymerge` |
| Version | 1.0.0 (version code 1) |
| Engine | Godot 4.6.3 stable, GDScript, Compatibility renderer |
| Tests | GUT 9.6.1 (linked in from the repository root) |
| Code | [`apps/pantry_merge/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/pantry_merge) in [nikhil914/rolling-towers](https://github.com/nikhil914/rolling-towers) |
| Latest release | [apps-v1.0.0](https://github.com/nikhil914/rolling-towers/releases/tag/apps-v1.0.0), APK: [pantry-merge-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/pantry-merge-1.0.0.apk) |
| All releases | https://github.com/nikhil914/rolling-towers/releases |
| Status | Released 2026-12-12 as a signed sideload APK. Not on Play yet. |

## What the game is

Merge-2 with orders. A cosy pantry board: tap the crate to make basic ingredients, drag two identical items together to make the next one up the chain, and serve customer orders for coins and XP.

### Rules as built

- Board 7 x 8 cells; cells hold an item (chain, tier) or the crate.
- Five chains with six tiers each, for example Grain: Wheat, Flour, Dough, Bun, Loaf, Layer cake. Also Berry, Dairy, Leaf and Bean.
- Crate tap costs 1 energy and spawns a tier-1 item (weighted, seeded) in the nearest empty cell; no empty cell means no spawn and no cost.
- Drag onto an identical item below max tier merges; onto an empty cell moves; onto anything else swaps.
- Energy: max 30, +1 every 90 s of real time, also while the app is closed (from saved timestamps). Coins buy a refill.
- Three order slots; orders ask for one or two items with tiers from player level. Serving pays coins and XP; levels unlock chains and raise tiers.
- Twist: an order served within 3 minutes of appearing pays +50% (timer ring on the order).
- Whole state saved after every action.

### Content

Endless board and order loop. Numbers (energy, prices, XP curve, chains) in `data/balance.tres`.

Full design brief: [docs/new-games/build-prompt.md](https://github.com/nikhil914/rolling-towers/blob/main/docs/new-games/build-prompt.md) (section "Game 3"). Market reasoning: [docs/new-games/trend-research.md](https://github.com/nikhil914/rolling-towers/blob/main/docs/new-games/trend-research.md).

## Where everything is

All paths are relative to [`apps/pantry_merge/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/pantry_merge).

| Path | What |
|---|---|
| `project.godot` | Project settings: 1080x1920 portrait, `canvas_items` stretch, `expand` aspect, autoloads `Save` and `Sfx` |
| `export_presets.cfg` | One Android preset. Package `com.redbrickdev.pantrymerge`, arm64-v8a and armeabi-v7a, no Gradle build, app data backup off. Exports exclude `tests/*`, `tools/*`, `addons/*` |
| `main.tscn`, `main.gd` | Entry scene. `main.gd` extends `Shell` (`kit/shell.gd`) and plugs in the title, levels and game view |
| `rules/` | Game rules, no Node dependencies: `merge_balance.gd` (MergeBalance), `merge_board.gd` (MergeBoard), `merge_chain.gd` (MergeChain), `merge_game.gd` (MergeGame) |
| `view/` | Thin views that draw rules state and forward input: `pantry_view.gd`, `board_canvas.gd`, `item_art.gd`, `item_icon.gd` |
| `data/` | Balance: `balance.tres` (MergeBalance with chains, written by `tools/make_data.gd`) |
| `tools/` | `make_data.gd` regenerates the balance data. Run with `godot --headless --path apps/pantry_merge -s res://tools/make_data.gd`. The tuning tables live at the top of that script |
| `tests/unit/` | GUT tests: `test_merge_board.gd` (8 tests), `test_merge_game.gd` (11 tests) |
| `kit/` | Shared shell copied from `apps/_kit/`: `save.gd` (JSON save in `user://save.json`), `sfx.gd` (synthesised tones and haptics), `shell.gd` (title, level grid, settings, results, Android back), `ui.gd`, `star_row.gd`, Fredoka font and its OFL licence |
| `icon/` | `icon_192.png`, adaptive `foreground.png` and `background.png` (432x432) |

Shared pieces outside the folder that the app depends on:

| Path | Why |
|---|---|
| [`apps/_kit/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/_kit) | Master copy of `kit/`. Copy changes into each app |
| [`apps/tools/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/tools) | `test.sh`, `build_apk.sh`, `shot.sh` (+ `shot.gd`), `new_app.py`, `draw_icon.py` |
| [`addons/gut/`](https://github.com/nikhil914/rolling-towers/tree/main/addons/gut) | GUT 9.6.1; `test.sh` symlinks it into `apps/pantry_merge/addons/gut` |
| [`.github/workflows/release-apps.yml`](https://github.com/nikhil914/rolling-towers/blob/main/.github/workflows/release-apps.yml) | Builds, signs and publishes all five apps for an `apps-v*` tag |
| [`docs/store/release-notes/apps-v1.0.0.md`](https://github.com/nikhil914/rolling-towers/blob/main/docs/store/release-notes/apps-v1.0.0.md) | Release notes shared by the five apps |
| `apps/.gdignore` | Hides `apps/` from the anthology project at the root |

## Build, test, release

From the repository root, with `godot` 4.6.3 on `PATH` (or `GODOT=/path/to/godot`):

```sh
apps/tools/test.sh pantry_merge              # GUT suite + 600-frame headless boot, fails on any ERROR or WARNING
apps/tools/build_apk.sh pantry_merge         # unsigned release APK at apps/pantry_merge/build/pantry_merge-unsigned.apk
apps/tools/build_apk.sh pantry_merge debug   # debug export (needs GODOT_ANDROID_KEYSTORE_DEBUG_* set)
apps/tools/shot.sh pantry_merge out.png 1    # screenshot of level 1 under xvfb; taps are window coords (540x960)
```

`build_apk.sh` needs the Godot 4.6.3 Android export templates and `ANDROID_HOME` pointing at an SDK with build-tools (only `zipalign` and `apksigner` are used, for signing afterwards).

Release (signed APK on GitHub):

1. Bump `config/version` in `project.godot` and `version/code` in `export_presets.cfg`.
2. Add notes at `docs/store/release-notes/apps-vX.Y.Z.md`.
3. Publish a GitHub release with tag `apps-vX.Y.Z`, or run the **Release standalone apps** workflow by hand with that tag ([Actions](https://github.com/nikhil914/rolling-towers/actions/workflows/release-apps.yml)). `build: release` signs with the repository secrets `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`; `build: debug` makes `com.redbrickdev.pantrymerge.debug` that installs next to the release app.
4. The workflow currently builds all five apps together. In a separate repository, trim `APPS` to this one.

Keep the package name and the signing key. Android only installs an update over an app signed with the same key, and Play never allows a package name change.

## Project rules carried over

- Rules in `RefCounted` or `Resource` classes, no Nodes, testable headless. Views stay thin.
- All tuning numbers in `.tres`; regenerate with the `tools/` script rather than hand-editing.
- Seeded `RandomNumberGenerator` and fixed steps, so a level or run replays from its seed.
- Touch first: hit targets at least 48 dp (about 120 px at 1080 wide); mouse emulation on for desktop.
- Placeholder art only (`_draw()` shapes, `Label`, `ColorRect`) until an art pass is asked for. UI from Containers.
- Offline. No ads, analytics, network or plugins without asking the owner.
- Never use names, art, levels or audio of existing games.
- Git author `Nik <nikhilranjan914@gmail.com>`, Conventional Commit messages, no tool or assistant attribution anywhere.
- Never create, read or commit keystores or passwords.

## Open ideas

- More chains and a second board or room.
- Daily order goal.
- Art pass for item icons (currently drawn shapes).
- Play Store listing, screenshots, privacy policy page and data safety form (none exist yet for this app).

## Starter brief for a new project

Paste this as the first message or the project instructions of a new project for this game:

> You are working on **Pantry Merge**, a small offline Android game in Godot 4.6.3 (GDScript, static typing, Compatibility renderer, portrait 1080x1920), package `com.redbrickdev.pantrymerge`, current version 1.0.0. The code is in `apps/pantry_merge/` of https://github.com/nikhil914/rolling-towers (or its own repository if it has been split out). Read `docs/handoff/pantry-merge.md` first. Rules live in `rules/` with no Node dependencies, views in `view/`, balance in `data/*.tres`, GUT tests in `tests/unit/`. Run `apps/tools/test.sh pantry_merge` before every commit; it must pass with no errors or warnings. Follow the project rules in that file.
