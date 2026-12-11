You are building an Android game: a strategy-puzzle anthology of five small games in one app.
Games: Rolling Towers, Friendly Fire Defense, Tiny Island Builder, Bridge on a Budget, Ant Colony Commander.

STACK
- Godot 4.6 or newer stable, GDScript with static typing everywhere.
- Renderer: Compatibility. Landscape, base size 1920x1080, stretch mode canvas_items, aspect expand.
- Android only. Target SDK 36. Keep Godot's default min SDK. No iOS work.
- Tests: GUT 9.x in addons/gut. No other plugins without asking me.

STRUCTURE
- res://shell/            menu, game picker, settings, results screens
- res://shared/           autoloads: Save, Economy, Audio, Ads (stub)
- res://shared/td/        tower defense core shared by Rolling Towers and Friendly Fire
- res://games/<game>/     one folder per game, self-contained, loaded on demand
- res://tests/unit/       GUT tests, one file per rules class
- res://third_party/LICENSES.md  licence for every external asset

CODE RULES
- Game rules live in RefCounted or Resource classes with no Node dependencies, so GUT can test them headless.
- Nodes are thin views: they read rules state and forward input.
- All balance numbers live in .tres Resources (waves, towers, buildings, beams, levels). No magic numbers in scripts.
- Simulations use a fixed timestep and a seeded RandomNumberGenerator, so runs are reproducible.
- Touch first: hit targets at least 48 dp; handle InputEventScreenTouch and InputEventScreenDrag; keep mouse emulation on for desktop testing.
- Placeholder art only (Polygon2D, ColorRect, Label) until I ask for an art pass.
- Build UI from Containers in code or simple scenes. No pixel-positioned layouts.
- Never use the names, art, levels or audio of existing games (for example Poly Bridge, Kingdom Rush, Islanders).

DEFINITION OF DONE FOR EVERY TASK
1. godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit passes.
2. godot --headless --path . --quit-after 600 runs with no errors or warnings in the output.
3. You list what I must check by hand on a phone.

GIT
- Author: Nik <nikhilranjan914@gmail.com>. Set it in the repo config before the first commit.
- Small commits with Conventional Commit messages.
- No AI attribution anywhere: no Co-Authored-By lines, no session links, no tool names, no AI-mentioning comments in code, commits or PRs.

CI (only if I ask for it)
- GitHub Actions on ubuntu-latest only. Never macOS runners. Trigger on push to main and pull requests only.
- Cache the Godot binary. Run the headless GUT suite only. No export in CI.

SECRETS
- Never create, read, print or commit keystores, passwords or API keys.
- export_presets.cfg holds no passwords; signing uses GODOT_ANDROID_KEYSTORE_RELEASE_PATH, _USER and _PASSWORD set by me.

ASK ME BEFORE
- Changing the engine version, adding any plugin or SDK (ads, analytics, network), or deleting files outside the task.
