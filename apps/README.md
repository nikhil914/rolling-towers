# Standalone apps

Five small games, each its own Godot 4.6.3 project and Android app. Research and design: [docs/new-games](../docs/new-games/).

| Folder | Game | Package |
|---|---|---|
| hue_loop | Hue Loop | com.redbrickdev.hueloop |
| slip_out | Slip Out | com.redbrickdev.slipout |
| pantry_merge | Pantry Merge | com.redbrickdev.pantrymerge |
| lucky_rolls | Lucky Rolls | com.redbrickdev.luckyrolls |
| bannerfall | Bannerfall | com.redbrickdev.bannerfall |

Each app has the same layout: `rules/` (RefCounted and Resource classes, no nodes), `view/` (thin Control views), `data/` (balance `.tres`, written by `tools/make_*.gd`), `tests/unit/` (GUT), `kit/` (shared shell, save, sound, UI helpers copied from `_kit/`), and `icon/`.

`apps/.gdignore` keeps these folders out of the anthology project at the repository root.

## Commands

```sh
apps/tools/test.sh [app ...]          # GUT suite plus a 600-frame headless boot for each app
apps/tools/build_apk.sh <app>         # unsigned release APK in apps/<app>/build/
apps/tools/shot.sh <app> out.png <level> [x,y|waitN ...]   # screenshot under xvfb
python3 apps/tools/new_app.py <app> "<Name>" <package> "#rrggbb"   # project files, kit copy and icons
```

`test.sh` links the repository's `addons/gut` into each app before running.

## Releases

`.github/workflows/release-apps.yml` builds, signs (same release keystore secrets as the main game) and attaches all five APKs to a release whose tag starts with `apps-v`. Publish a release with such a tag, or run the workflow by hand with the tag.
