# Handoff: one report per game

Each report below stands on its own: what the game is, where its code, data, tests and build files are, the package name, how to build, test and release it, the current version and its APKs, and GitHub links. Each ends with a short starter brief for a new project. Written 2026-12-17 from `main` at commit 4bb1759.

Repository: https://github.com/nikhil914/rolling-towers (public). Releases: https://github.com/nikhil914/rolling-towers/releases.

| Game | Report | Repository | Package | Version | Latest APK |
|---|---|---|---|---|---|
| Rolling Towers (anthology of five games) | [rolling-towers.md](rolling-towers.md) | [repo root](https://github.com/nikhil914/rolling-towers) | `com.redbrickdev.rollingtower` | 1.8.0 in code, release tag V1.1.0 | [rolling-towers-V1.1.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/V1.1.0/rolling-towers-V1.1.0.apk) |
| Hue Loop | [hue-loop.md](hue-loop.md) | [nikhil914/hue-loop](https://github.com/nikhil914/hue-loop) | `com.redbrickdev.hueloop` | 1.1.0 in code, released 1.0.0 | [hue-loop-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/hue-loop-1.0.0.apk) |
| Slip Out | [slip-out.md](slip-out.md) | [nikhil914/slip-out](https://github.com/nikhil914/slip-out) | `com.redbrickdev.slipout` | 1.0.0 | [slip-out-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/slip-out-1.0.0.apk) |
| Pantry Merge | [pantry-merge.md](pantry-merge.md) | [nikhil914/pantry-merge](https://github.com/nikhil914/pantry-merge) | `com.redbrickdev.pantrymerge` | 1.0.0 | [pantry-merge-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/pantry-merge-1.0.0.apk) |
| Lucky Rolls | [lucky-rolls.md](lucky-rolls.md) | [nikhil914/lucky-rolls](https://github.com/nikhil914/lucky-rolls) | `com.redbrickdev.luckyrolls` | 1.0.0 | [lucky-rolls-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/lucky-rolls-1.0.0.apk) |
| Bannerfall | [bannerfall.md](bannerfall.md) | [nikhil914/bannerfall](https://github.com/nikhil914/bannerfall) | `com.redbrickdev.bannerfall` | 1.0.0 | [bannerfall-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/bannerfall-1.0.0.apk) |

All six use Godot 4.6.3 stable, GDScript with static typing, the Compatibility renderer, and GUT 9.6.1. All are offline with no ads or data collection, and all are signed with the same release key through GitHub Actions secrets.

## Own repositories

On 2026-12-17 each of the five apps was split into its own repository, with its commit history, GUT 9.6.1 in `addons/gut`, single-app `tools/test.sh`, `build_apk.sh` and `shot.sh`, a release workflow for `v*` tags, a README and its handoff report in `docs/handoff.md`:

| Game | Repository | Handoff report there |
|---|---|---|
| Hue Loop | [nikhil914/hue-loop](https://github.com/nikhil914/hue-loop) | [docs/handoff.md](https://github.com/nikhil914/hue-loop/blob/main/docs/handoff.md) |
| Slip Out | [nikhil914/slip-out](https://github.com/nikhil914/slip-out) | [docs/handoff.md](https://github.com/nikhil914/slip-out/blob/main/docs/handoff.md) |
| Pantry Merge | [nikhil914/pantry-merge](https://github.com/nikhil914/pantry-merge) | [docs/handoff.md](https://github.com/nikhil914/pantry-merge/blob/main/docs/handoff.md) |
| Lucky Rolls | [nikhil914/lucky-rolls](https://github.com/nikhil914/lucky-rolls) | [docs/handoff.md](https://github.com/nikhil914/lucky-rolls/blob/main/docs/handoff.md) |
| Bannerfall | [nikhil914/bannerfall](https://github.com/nikhil914/bannerfall) | [docs/handoff.md](https://github.com/nikhil914/bannerfall/blob/main/docs/handoff.md) |

New work on these games goes to their own repositories. The copies under `apps/` here stay until the owner decides to remove them, together with `release-apps.yml` and `apps/README.md`. Releases 1.0.0 (tag `apps-v1.0.0`) stay on this repository's releases page.

Each new repository needs the four signing secrets (`RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`) with the same key as here before its release workflow can sign a release build.

Rolling Towers stays here: it is the root project.
