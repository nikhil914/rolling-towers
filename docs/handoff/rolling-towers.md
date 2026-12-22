# Rolling Towers (anthology): handoff

Everything needed to pick up the Rolling Towers app as its own project. This is the main app at the repository root: one Android app that holds five small strategy-puzzle games.

## At a glance

| | |
|---|---|
| App | Rolling Towers |
| Type | Android app, landscape, five games behind one menu |
| Package | `com.redbrickdev.rollingtower` |
| Version in code | 1.9.0 (`config/version` in `project.godot`) |
| Engine | Godot 4.6.3 stable, GDScript with static typing, Compatibility renderer |
| Tests | GUT 9.6.1 in `addons/gut` (GUT 9.7 needs Godot 4.7, so stay on 9.6.1) |
| Code | Repository root of [nikhil914/rolling-towers](https://github.com/nikhil914/rolling-towers) (everything except `apps/`) |
| Latest release | [V1.1.0](https://github.com/nikhil914/rolling-towers/releases/tag/V1.1.0), 2026-12-15, APK [rolling-towers-V1.1.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/V1.1.0/rolling-towers-V1.1.0.apk). Built from commit 2de9553, whose code says 1.8.0 |
| Earlier release | [v1.0.2](https://github.com/nikhil914/rolling-towers/releases/tag/v1.0.2), 2026-12-12 (code 1.7.0) |
| All releases | https://github.com/nikhil914/rolling-towers/releases |
| Privacy policy | https://nikhil914.github.io/rolling-towers/privacy/ |
| Open work | None. [PR 22](https://github.com/nikhil914/rolling-towers/pull/22) (100 levels in ten chapters) merged on 2026-12-17; release 1.9.0 not built yet |

The release tag and the in-code version have drifted (tag V1.1.0, code 1.9.2). Pick one scheme before the next release; the release notes in `docs/store/release-notes/` follow the code version (`v1.7.0.md`, `v1.9.0.md`, `v1.9.2.md`).

## What the app is

A home screen lists five games. Each has a level map with stars, a play screen, and win and loss sheets. Light and dark themes, text size, reduce motion, colour-blind options, screen-reader labels, haptics and synthesised sound. Offline, no ads, no purchases, no tracking.

| Game | Folder | State |
|---|---|---|
| Rolling Towers | [`games/rolling_towers/`](https://github.com/nikhil914/rolling-towers/tree/main/games/rolling_towers) | Playable. Tower defense where towers slide along rails and can be dragged mid-wave. 100 levels in ten chapters, opened in order with a star gate per chapter. Four towers (Bolt, Frost, Mortar, Lance) and eight enemy types arrive gradually. The three original maps are levels 6, 12 and 20 and keep their old save keys. Tap a tower then the board to place it, or drag |
| Friendly Fire Defense | [`games/friendly_fire/`](https://github.com/nikhil914/rolling-towers/tree/main/games/friendly_fire) | Playable. Missed shots keep flying and can hit your own base. Three maps |
| Tiny Island Builder | [`games/island/`](https://github.com/nikhil914/rolling-towers/tree/main/games/island) | Playable. One building per turn; the two outer rings flood every five turns. Free play and a daily island. Run saved after every move, Continue on Home |
| Bridge on a Budget | [`games/bridge/`](https://github.com/nikhil914/rolling-towers/tree/main/games/bridge) | Coming soon placeholder (`main.tscn` only). Planned for a later update |
| Ant Colony Commander | [`games/ants/`](https://github.com/nikhil914/rolling-towers/tree/main/games/ants) | Coming soon placeholder (`main.tscn` only). Planned for a later update |

Rolling Towers and Friendly Fire share a tower-defense core in `shared/td/`.

## Where everything is

| Path | What |
|---|---|
| `project.godot` | 1920x1080 landscape, `canvas_items` stretch, `expand` aspect, main scene `res://shell/main_menu.tscn`. Autoloads `Save`, `Economy`, `Audio`, `Ads` (stub, does nothing), `Router` |
| `export_presets.cfg` | Android preset: package `com.redbrickdev.rollingtower`, Gradle build, AAB, target SDK 36, no passwords |
| [`shell/`](https://github.com/nikhil914/rolling-towers/tree/main/shell) | Main menu, level select, settings, credits, placeholder game screen |
| [`shared/`](https://github.com/nikhil914/rolling-towers/tree/main/shared) | Autoloads and helpers: `save.gd` + `save_store.gd` (temp file and backup), `economy.gd`, `audio.gd`, `sfx_synth.gd`, `router.gd`, `game_catalog.tres`, `level_progress.gd`, `feel.tres` |
| [`shared/td/`](https://github.com/nikhil914/rolling-towers/tree/main/shared/td) | Tower-defense core: `td_sim.gd` (fixed-step sim), towers, enemies (armor, healing, splitting), waves, maps, level lists with chapters, targeting, stars, loss report, views, keyboard and screen-reader layer |
| [`shared/ui/`](https://github.com/nikhil914/rolling-towers/tree/main/shared/ui) | UI tokens, theme, fonts (Fredoka, Nunito, OFL) |
| `games/<game>/` | One folder per game, rules classes, views and `data/*.tres` |
| [`tests/unit/`](https://github.com/nikhil914/rolling-towers/tree/main/tests/unit) | GUT tests, one file per rules class (19 files, 158 tests on main) |
| [`tests/balance/`](https://github.com/nikhil914/rolling-towers/tree/main/tests/balance) | Slow check (about two minutes) that a bot wins every Rolling Towers level. Not part of the default run |
| [`tools/`](https://github.com/nikhil914/rolling-towers/tree/main/tools) | Data makers (`make_*_data.gd`, `make_catalog.gd`, `make_ui_tokens.gd`, `make_audio.gd`, `make_store_art.gd`), Rolling Towers level tools (`rt_level_maker.gd`, `rt_bot.gd`, `rt_calibrate.gd`, `rt_level_report.gd`), balance bots, `screenshots.gd`, `build_release.sh` |
| `art/`, `audio/` | Launcher icons, music and sound |
| [`third_party/LICENSES.md`](https://github.com/nikhil914/rolling-towers/blob/main/third_party/LICENSES.md) | Licence of every external asset |
| [`docs/`](https://github.com/nikhil914/rolling-towers/tree/main/docs) | `plan.md` (phases), `feasibility-study.md`, `ai-build-prompts.md`, `ui-redesign.md`, `ui/screens/` (screenshots), `store/` (listing, release checklist, monetisation options, screenshots, feature graphic, release notes) |
| `.github/workflows/` | `tests.yml` (GUT on push to main and PRs), `release.yml` (APK for `v*` tags), `release-apps.yml` (the five standalone apps) |
| `apps/` | Five separate games, not part of this app (`apps/.gdignore` hides them). See the [index](README.md) |

## Build, test, release

```sh
godot --headless --path . --import
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit   # must pass
godot --headless --path . --quit-after 600                                  # no errors or warnings
godot -s res://tools/balance_bot.gd --headless --path . -- 1               # balance check for map 1
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/balance -gexit # slow: every Rolling Towers level is winnable
```

Rolling Towers levels are generated. Change balance in `tools/rt_level_maker.gd`, rerun `godot --headless --path . -s res://tools/make_rolling_towers_data.gd`, and rerun `tools/rt_calibrate.gd` after changing maps, enemies or towers. `tools/rt_level_report.gd` prints stars per level for a range.

GUT prints leak errors at exit even with no tests. They are harmless.

Screenshots: `xvfb-run godot --path . --rendering-driver opengl3 --resolution 1920x1080 -s res://tools/screenshots.gd -- <out_dir> <light|dark> [scene ...]`.

**Sideload APK on GitHub.** Push a `v*` tag, or run **Release** by hand ([Actions](https://github.com/nikhil914/rolling-towers/actions/workflows/release.yml)) with a tag and `build` (`release` or `debug`). It turns the preset into a non-Gradle APK export, signs with the secrets `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`, and publishes with notes from `docs/store/release-notes/<tag>.md`. Debug builds install as `com.redbrickdev.rollingtower.debug` next to the release app.

**Play Store AAB.** Run the same workflow with `build` set to `store`. It tests, builds, signs and checks the AAB and keeps it as the `play-bundle` artifact, with no tag or GitHub release. `tools/build_release.sh` does the same on your own machine. The version code comes from `config/version` (1.2.3 becomes 10203). The Play Console steps are in [`docs/store/README.md`](https://github.com/nikhil914/rolling-towers/blob/main/docs/store/README.md). Play closed testing has not started.

Actions billing may be on hold. If a workflow does not start, check billing in the GitHub account settings first.

## Project rules

The full brief is [`CLAUDE.md`](https://github.com/nikhil914/rolling-towers/blob/main/CLAUDE.md) at the root. In short:

- Rules in `RefCounted` or `Resource` classes with no Nodes; views are thin. All balance numbers in `.tres`. Fixed timestep and seeded RNG.
- Touch first, 48 dp targets, screen touch and drag events, mouse emulation on. UI from Containers.
- Placeholder art until an art pass is asked for. Never use names, art, levels or audio of existing games.
- Definition of done: unit suite passes, 600-frame boot clean, and a list of what to check by hand on a phone.
- Git author `Nik <nikhilranjan914@gmail.com>`, small Conventional Commits, no tool or assistant attribution anywhere. One branch and PR per piece of work (`feature/...`, `fix/...`); the owner lets the working session merge its own PRs once tests pass.
- Ask the owner before changing the engine version or adding any plugin or SDK (ads, analytics, network). Never create or read keystores or passwords.

## Open ideas

- Build and publish release 1.9.0 (100 levels).
- Friendly Fire Defense could reuse the chapter level system from Rolling Towers.
- Bridge on a Budget and Ant Colony Commander (see `docs/plan.md`, "Later updates").
- Play Store submission from `docs/store/README.md`.
- Art pass when the owner asks.

## Starter brief for a new project

> You are working on **Rolling Towers**, an Android strategy-puzzle anthology in Godot 4.6.3 (GDScript, static typing, Compatibility renderer, landscape 1920x1080), package `com.redbrickdev.rollingtower`, code version 1.9.0. Repository: https://github.com/nikhil914/rolling-towers (root folder; ignore `apps/`, which holds separate games). Read `CLAUDE.md` and `docs/handoff/rolling-towers.md` first. Rolling Towers (100 levels in ten chapters), Friendly Fire Defense and Tiny Island Builder are playable; Bridge on a Budget and Ant Colony Commander are placeholders. Run the GUT suite and the 600-frame boot before every commit.
