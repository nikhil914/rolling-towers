# Handoff: one report per game

Each report below stands on its own: what the game is, where its code, data, tests and build files are, the package name, how to build, test and release it, the current version and its APKs, and GitHub links. Each ends with a short starter brief for a new project. Written 2026-12-17 from `main` at commit 4bb1759.

Repository: https://github.com/nikhil914/rolling-towers (public). Releases: https://github.com/nikhil914/rolling-towers/releases.

| Game | Report | Code | Package | Version | Latest APK |
|---|---|---|---|---|---|
| Rolling Towers (anthology of five games) | [rolling-towers.md](rolling-towers.md) | [repo root](https://github.com/nikhil914/rolling-towers) | `com.redbrickdev.rollingtower` | 1.8.0 in code, release tag V1.1.0 | [rolling-towers-V1.1.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/V1.1.0/rolling-towers-V1.1.0.apk) |
| Hue Loop | [hue-loop.md](hue-loop.md) | [apps/hue_loop](https://github.com/nikhil914/rolling-towers/tree/main/apps/hue_loop) | `com.redbrickdev.hueloop` | 1.0.0 | [hue-loop-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/hue-loop-1.0.0.apk) |
| Slip Out | [slip-out.md](slip-out.md) | [apps/slip_out](https://github.com/nikhil914/rolling-towers/tree/main/apps/slip_out) | `com.redbrickdev.slipout` | 1.0.0 | [slip-out-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/slip-out-1.0.0.apk) |
| Pantry Merge | [pantry-merge.md](pantry-merge.md) | [apps/pantry_merge](https://github.com/nikhil914/rolling-towers/tree/main/apps/pantry_merge) | `com.redbrickdev.pantrymerge` | 1.0.0 | [pantry-merge-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/pantry-merge-1.0.0.apk) |
| Lucky Rolls | [lucky-rolls.md](lucky-rolls.md) | [apps/lucky_rolls](https://github.com/nikhil914/rolling-towers/tree/main/apps/lucky_rolls) | `com.redbrickdev.luckyrolls` | 1.0.0 | [lucky-rolls-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/lucky-rolls-1.0.0.apk) |
| Bannerfall | [bannerfall.md](bannerfall.md) | [apps/bannerfall](https://github.com/nikhil914/rolling-towers/tree/main/apps/bannerfall) | `com.redbrickdev.bannerfall` | 1.0.0 | [bannerfall-1.0.0.apk](https://github.com/nikhil914/rolling-towers/releases/download/apps-v1.0.0/bannerfall-1.0.0.apk) |

All six use Godot 4.6.3 stable, GDScript with static typing, the Compatibility renderer, and GUT 9.6.1. All are offline with no ads or data collection, and all are signed with the same release key through GitHub Actions secrets.

## Should each game get its own repository?

Yes for the five apps, once someone wants to work on them separately. Each is already a complete Godot project with its own `project.godot`, export preset, package and tests. Only four things tie them to this repository:

1. `apps/tools/` scripts (test, build, screenshot).
2. `addons/gut`, which `test.sh` links in from the root.
3. `.github/workflows/release-apps.yml`, which builds all five together.
4. `apps/_kit/`, the master copy of the shared shell (each app already has its own `kit/` copy).

Splitting one app out:

1. Create an empty repository, for example `nikhil914/hue-loop`.
2. Copy history for the folder: `git subtree split --prefix=apps/hue_loop -b split/hue-loop`, then push that branch as `main` of the new repository.
3. In the new repository, vendor GUT 9.6.1 into `addons/gut` (copy from this repository), copy `apps/tools/test.sh` and `build_apk.sh` and point them at the project root, and add a single-app release workflow based on `release-apps.yml` with `APPS` set to the one app.
4. Add the same four signing secrets to the new repository. Keep the package name and key, or installed copies will not update.
5. Copy this game's handoff report into the new repository's `docs/`, and add a short project brief (rules file) from its project rules section.
6. Once the new repository builds, delete the folder here (and its entry in `release-apps.yml` and `apps/README.md`).

Old release APKs stay on this repository's releases page; link to them from the new one.

Rolling Towers stays here: it is the root project, and the open PR 22 targets it.

The lighter option is to keep one repository and give each separate project a brief that limits it to one folder (the starter brief in each report does that). It avoids any migration, but every project still clones the whole repository and shares one Actions history and one release list.
