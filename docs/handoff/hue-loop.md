# Hue Loop: handoff

> Hue Loop now lives in its own repository, [nikhil914/hue-loop](https://github.com/nikhil914/hue-loop). Its current handoff report is [docs/handoff.md](https://github.com/nikhil914/hue-loop/blob/main/docs/handoff.md) there. This copy describes `apps/hue_loop/` in this repository as it was before the split.

Everything needed to pick up Hue Loop as its own project, without reading the rest of the repository first.

## At a glance

| | |
|---|---|
| Game | Hue Loop |
| Type | Standalone Android app, portrait |
| Package | `com.redbrickdev.hueloop` |
| Version | 1.0.0 (version code 1) |
| Engine | Godot 4.6.3 stable, GDScript, Compatibility renderer |
| Tests | GUT 9.6.1 (linked in from the repository root) |
| Code | [`apps/hue_loop/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/hue_loop) in [nikhil914/rolling-towers](https://github.com/nikhil914/rolling-towers) |
| Latest release | [apps-v1.0.0](https://github.com/nikhil914/rolling-towers/releases/tag/apps-v1.0.0), APK: [hue-loop-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/hue-loop-1.0.0.apk) |
| All releases | https://github.com/nikhil914/rolling-towers/releases |
| Status | Released 2026-12-12 as a signed sideload APK. Not on Play yet. |

## What the game is

Conveyor colour-sort puzzle. A picture of coloured tiles sits in the middle of the screen with a conveyor loop around it. Tap a paint roller from the lanes below: it rides the loop, looks straight across the board at each stop, and wipes the first tile in its line when the colours match. Clear the picture to win.

### Rules as built

- Board W x H of colour ids (`-1` empty). Levels are ASCII pictures, one letter per colour, `.` empty, `#` pinned.
- The loop has `2W + 2H` stops. Bottom side faces up, right faces left, top faces down, left faces right. A roller enters at stop 0 and moves one stop per tick.
- At each stop the roller scans inward to the first non-empty tile. A colour match with charge left clears it and spends one charge.
- After one full lap a roller with charge left goes to the holding tray; an empty roller is gone. Tray rollers can be tapped to relaunch.
- Rollers wait in 2 to 4 lanes; only the front of each lane is tappable. At most `belt_capacity` rollers ride at once.
- Lose when a roller must go to a full tray. Win when the board is empty.
- Rollers are cut from the picture by colour in `charge`-sized pieces and shuffled into lanes with the level seed.
- Stars: 3 if the tray never held more than one roller, 2 if it never filled, 1 for any win.
- Twist: pinned tiles (`#`, grey) block line of sight until every neighbour is cleared, then vanish.

### Content

12 original pictures (heart, leaf, fish, mushroom, rocket, cup, sun, house, cat face, boat, flower, key). Boards grow from 8x8 to 12x12, tray shrinks from 5 to 4, lanes grow from 2 to 4. Pinned tiles from level 5.

Full design brief: [docs/new-games/build-prompt.md](https://github.com/nikhil914/rolling-towers/blob/main/docs/new-games/build-prompt.md) (section "Game 1"). Market reasoning: [docs/new-games/trend-research.md](https://github.com/nikhil914/rolling-towers/blob/main/docs/new-games/trend-research.md).

## Where everything is

All paths are relative to [`apps/hue_loop/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/hue_loop).

| Path | What |
|---|---|
| `project.godot` | Project settings: 1080x1920 portrait, `canvas_items` stretch, `expand` aspect, autoloads `Save` and `Sfx` |
| `export_presets.cfg` | One Android preset. Package `com.redbrickdev.hueloop`, arm64-v8a and armeabi-v7a, no Gradle build, app data backup off. Exports exclude `tests/*`, `tools/*`, `addons/*` |
| `main.tscn`, `main.gd` | Entry scene. `main.gd` extends `Shell` (`kit/shell.gd`) and plugs in the title, levels and game view |
| `rules/` | Game rules, no Node dependencies: `hue_board.gd` (HueBoard), `hue_game.gd` (HueGame), `hue_level.gd` (HueLevel), `hue_level_set.gd` (HueLevelSet) |
| `view/` | Thin views that draw rules state and forward input: `hue_view.gd` |
| `data/` | Balance: `levels.tres` (HueLevelSet, written by `tools/make_levels.gd`) |
| `tools/` | `make_levels.gd` regenerates the balance data. Run with `godot --headless --path apps/hue_loop -s res://tools/make_levels.gd`. The tuning tables live at the top of that script |
| `tests/unit/` | GUT tests: `test_hue_board.gd` (9 tests), `test_hue_game.gd` (11 tests) |
| `kit/` | Shared shell copied from `apps/_kit/`: `save.gd` (JSON save in `user://save.json`), `sfx.gd` (synthesised tones and haptics), `shell.gd` (title, level grid, settings, results, Android back), `ui.gd`, `star_row.gd`, Fredoka font and its OFL licence |
| `icon/` | `icon_192.png`, adaptive `foreground.png` and `background.png` (432x432) |

Shared pieces outside the folder that the app depends on:

| Path | Why |
|---|---|
| [`apps/_kit/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/_kit) | Master copy of `kit/`. Copy changes into each app |
| [`apps/tools/`](https://github.com/nikhil914/rolling-towers/tree/main/apps/tools) | `test.sh`, `build_apk.sh`, `shot.sh` (+ `shot.gd`), `new_app.py`, `draw_icon.py` |
| [`addons/gut/`](https://github.com/nikhil914/rolling-towers/tree/main/addons/gut) | GUT 9.6.1; `test.sh` symlinks it into `apps/hue_loop/addons/gut` |
| [`.github/workflows/release-apps.yml`](https://github.com/nikhil914/rolling-towers/blob/main/.github/workflows/release-apps.yml) | Builds, signs and publishes all five apps for an `apps-v*` tag |
| [`docs/store/release-notes/apps-v1.0.0.md`](https://github.com/nikhil914/rolling-towers/blob/main/docs/store/release-notes/apps-v1.0.0.md) | Release notes shared by the five apps |
| `apps/.gdignore` | Hides `apps/` from the anthology project at the root |

## Build, test, release

From the repository root, with `godot` 4.6.3 on `PATH` (or `GODOT=/path/to/godot`):

```sh
apps/tools/test.sh hue_loop              # GUT suite + 600-frame headless boot, fails on any ERROR or WARNING
apps/tools/build_apk.sh hue_loop         # unsigned release APK at apps/hue_loop/build/hue_loop-unsigned.apk
apps/tools/build_apk.sh hue_loop debug   # debug export (needs GODOT_ANDROID_KEYSTORE_DEBUG_* set)
apps/tools/shot.sh hue_loop out.png 1    # screenshot of level 1 under xvfb; taps are window coords (540x960)
```

`build_apk.sh` needs the Godot 4.6.3 Android export templates and `ANDROID_HOME` pointing at an SDK with build-tools (only `zipalign` and `apksigner` are used, for signing afterwards).

Release (signed APK on GitHub):

1. Bump `config/version` in `project.godot` and `version/code` in `export_presets.cfg`.
2. Add notes at `docs/store/release-notes/apps-vX.Y.Z.md`.
3. Publish a GitHub release with tag `apps-vX.Y.Z`, or run the **Release standalone apps** workflow by hand with that tag ([Actions](https://github.com/nikhil914/rolling-towers/actions/workflows/release-apps.yml)). `build: release` signs with the repository secrets `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`; `build: debug` makes `com.redbrickdev.hueloop.debug` that installs next to the release app.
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

- More picture packs or a daily picture from a date seed.
- A level editor that writes the ASCII picture format.
- Art pass for rollers and the belt (currently `_draw()` shapes).
- Play Store listing, screenshots, privacy policy page and data safety form (none exist yet for this app).

## Starter brief for a new project

Paste this as the first message or the project instructions of a new project for this game:

> You are working on **Hue Loop**, a small offline Android game in Godot 4.6.3 (GDScript, static typing, Compatibility renderer, portrait 1080x1920), package `com.redbrickdev.hueloop`, current version 1.0.0. The code is in `apps/hue_loop/` of https://github.com/nikhil914/rolling-towers (or its own repository if it has been split out). Read `docs/handoff/hue-loop.md` first. Rules live in `rules/` with no Node dependencies, views in `view/`, balance in `data/*.tres`, GUT tests in `tests/unit/`. Run `apps/tools/test.sh hue_loop` before every commit; it must pass with no errors or warnings. Follow the project rules in that file.
