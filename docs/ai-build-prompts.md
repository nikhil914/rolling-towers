# AI build prompts

These prompts let a coding agent such as Claude Code build the anthology one milestone at a time, in order. Each prompt ends with a headless test command the agent must pass, followed by a check you do on a real phone. The agent cannot judge how a drag feels.

## How the agent works on this project

- **Scenes and scripts are text.** The agent can write `.gd` and `.tscn` files directly. Optional MCP servers let it drive the Godot editor too. [Coding-Solo/godot-mcp](https://mcpservers.org/servers/Coding-Solo/godot-mcp) installs with `claude mcp add godot -- npx @coding-solo/godot-mcp`.
- **Keep layouts simple.** One Godot MCP author says AI still struggles with complex UI layouts and composing scenes ([godot-mcp](https://github.com/tomyud1/godot-mcp)). The brief below asks for UI built from code with containers, and leaves visual tuning to you.
- **Tests run headless with GUT.** Use GUT 9.x for Godot 4 ([GUT](https://docsearch.algolia.com/mcp/docs/repo/bitwes/gut)), run with `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit`. gdUnit4's CI runner refuses headless mode by default because simulated input does not work headless ([notes](https://www.skillsdirectory.com/skills/affaan-m-godot-testing-ecc)). So game rules live in plain classes that need no input or scene to test.
- **Release builds export from the command line.** For example `godot --headless --path . --export-release "Android" build/app.aab` ([forum](https://forum.godotengine.org/t/godot-cli-and-ci-cd/146136)). An AAB needs a Gradle build and a release keystore ([Godot docs](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)). The keystore password is passed through environment variables that you set; the agent never sees it.
- **One known pitfall.** A release export fails if only some of the debug keystore environment variables are set ([Godot issue](https://github.com/godotengine/godot/issues/109551)).

## Human checkpoints

| After prompt | You check on a phone | Go on when |
| --- | --- | --- |
| 1 Shell | Menu, back button, save survives restart | Everything works |
| 2 Rolling Towers prototype | 3 runs yourself, then 5 testers | 3 of 5 want another run (the fun gate) |
| 3 Vertical slice | Feel of drag, slow-mo, difficulty curve | You would show it to a stranger |
| 4–7 Each new game | One full session of that game | No confusion in the first minute |
| 8 Release | Signed AAB installs from the closed-test track | 12+ testers opted in |

Paste your phone notes into the next prompt; the agent tunes from them.

## Prompt 0: project brief (save as CLAUDE.md in the repo root)

```text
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
```

## Prompt 1: shared shell

```text
Read CLAUDE.md first. Task: build the shared shell. No game logic yet.

1. Main menu with a grid of five game cards. Each card shows title, best stars and a lock state.
2. Each card opens res://games/<game>/main.tscn. For now each is a placeholder scene with a Back button.
3. Settings screen: music volume, SFX volume, haptics on/off, slow-motion-while-dragging on/off.
4. Autoloads:
   - Save: user://save.json with a schema version field and a migrate() step. Stores coins, unlocks, per-game best score and stars, settings.
   - Economy: shared coins. add(n), spend(n) -> bool. Coins never go negative.
   - Audio: Music and SFX buses, play_sfx(name), play_music(name).
   - Ads: stub with show_rewarded(on_done: Callable). In debug it calls on_done(true) at once.
5. Scene changes fade over 0.25 s. The Android back gesture (NOTIFICATION_WM_GO_BACK_REQUEST) returns to the menu, and from the menu asks to quit.
6. Tests: save round trip, migrate from version 0 to 1, spend fails when coins are short, unlock persists.

Stop when done and list what I should check on the phone.
```

## Prompt 2: Rolling Towers grey-box prototype (the fun gate)

```text
Read CLAUDE.md first. Task: a grey-box prototype of Rolling Towers in res://games/rolling_towers/. Put reusable path, wave, enemy, targeting and economy code in res://shared/td/.

RULES
- One map. Enemies follow a Path2D. Lose when 20 enemies reach the end. Win after wave 10.
- 3 rails, each a Path2D. Every tower is a child of a PathFollow2D on a rail.
- Drag: a touch within 48 dp of a tower grabs it. A touch within 32 dp of a rail grabs the nearest tower on that rail.
- Target offset = rail.curve.get_closest_offset(touch in rail local space), clamped to the rail.
- The tower moves toward the target at rail_speed px/s (default 220, from towers.tres). It never teleports.
- While dragged, draw the tower 40 dp above the finger so the finger does not hide it.
- Towers fire while moving at move_fire_mult x their fire rate (default 0.6).
- Two towers on one rail keep min_spacing px apart and block each other.
- Slow motion: Engine.time_scale = 0.5 while a finger is down, if enabled in settings.
- Three towers as coloured shapes: Bolt (fast, single target), Mortar (slow, splash), Frost (slows enemies). Buy by dragging from a bottom bar onto a rail.
- Coins come from kills. Prices, damage, range and fire rate come from towers.tres.
- Targeting: the enemy in range with the highest path progress.
- 10 waves in waves.tres. 2.5 s before each group spawns, show an arrow at its entry point.
- Stars: 0-2 leaks = 3 stars, 3-9 = 2, 10-19 = 1. Save best stars.
- Debug overlay (debug builds only): FPS, enemy count, projectile count, time_scale. Debug keys: N skips a wave, 1/2/3 sets game speed.
- Pool enemies and projectiles from the start.

TESTS
Closest-offset clamping, capped movement per tick, min spacing on a shared rail, wave parsing, leak and lose logic, targeting order, star thresholds.

Do not add art, music, upgrades or menus beyond Back. Stop when done.
```

After this prompt, run the fun gate before anything else. Paste what testers said into prompt 3.

## Prompt 3: Rolling Towers vertical slice

```text
Read CLAUDE.md first. Task: turn the Rolling Towers prototype into a polished slice.

Play-test notes from real phones:
<paste your notes here>

1. Tune values in towers.tres and waves.tres from the notes. Explain each change in one line.
2. Upgrades: two tiers per tower, plus a rail motor upgrade that raises rail_speed. Sell for 70% of total spent.
3. Pause, 1x/2x speed, a results screen with stars written through Save, a retry button.
4. First-run hints on wave 1 only: drag a tower, buy a tower, upgrade.
5. Feedback: hit flash, small screen shake on leaks, haptic tick on placing a tower (respect the haptics setting).
6. Art and audio: use files I put in res://art/rolling_towers/ and res://audio/ if present; otherwise keep shapes. Record every external file in third_party/LICENSES.md.
7. Add 2 more maps with their own waves, unlocked by stars.

Keep all existing tests passing and add tests for upgrades and selling. Stop when done.
```

## Prompt 4: Friendly Fire Defense

```text
Read CLAUDE.md first. Task: Friendly Fire Defense in res://games/friendly_fire/, built on res://shared/td/.

1. First confirm Rolling Towers still uses only shared/td for path, waves, enemies, targeting and economy. Refactor if not, with tests green before going on.
2. Towers are placed on build spots (no rails). The player's base sits on the map with base_hp (default 20).
3. Projectiles that miss keep flying in a straight line until they leave the screen or hit something.
4. Stray projectiles damage the base, other towers (stunned for 2 s) and walls. Enemies that reach the base also damage it.
5. Lose when base HP reaches 0. Win after the last wave.
6. Placement preview: while dragging a tower, draw its line of fire beyond its range, so the player sees what lies behind targets.
7. Walls: a cheap buildable that absorbs stray shots and has HP.
8. 3 maps, 10 waves each, from .tres files.

TESTS
A miss travels past the target, a stray shot damages the base, a wall absorbs a shot and loses HP, a stunned tower does not fire.
Stop when done.
```

## Prompt 5: Tiny Island Builder

```text
Read CLAUDE.md first. Task: Tiny Island Builder in res://games/island/. Turn-based, no real-time code.

1. Square grid island, 9x9 land tiles inside water. Rings are counted from the outside in.
2. Each turn the player is offered 3 buildings and places 1 on an empty land tile.
3. Six building types, each with adjacency scores defined in buildings.tres (for example a house next to a farm scores, two factories next to each other score less). Propose the table and keep it in data, not code.
4. Before confirming, show the score the placement would earn and highlight the neighbours that count.
5. Every 5 turns the outermost remaining land ring floods. Buildings on it are destroyed and their points removed.
6. The game ends when no empty land tile is left. Show final score and best score.
7. Daily island: the offer sequence comes from a seed made from today's date.

TESTS
Scoring is table-driven, ring computation, flooding removes buildings and points, end condition, the same seed gives the same offers.
Stop when done.
```

## Prompt 6: Bridge on a Budget

```text
Read CLAUDE.md first. Task: Bridge on a Budget in res://games/bridge/. Original look and levels; do not copy any existing bridge game.

PHYSICS (no RigidBody2D or joints)
- Write a small solver in a pure GDScript class: Verlet particles plus distance constraints.
- Fixed step of 1/120 s, 10 constraint iterations, seeded, no randomness inside a step.
- Materials in materials.tres: road, wood, steel. Each has stiffness, max strain, cost per metre, max length.
- A beam breaks when its strain passes max strain. Colour beams from green to red by strain while testing.
- Cap a level at 300 beams.

BUILD MODE
- Fixed anchors per level. Drag from a joint to make a beam, snapped to a grid, limited by max length.
- Show the remaining budget. Building over budget is blocked.
- Undo and clear.

TEST MODE
- A convoy of trucks crosses: weights 1.0, 1.5, 2.0 and 3.0.
- A truck is two wheel particles joined by a distance constraint, resting on road beams through segment collision.
- Pass when every truck reaches the far side. Stars for leftover budget.

LEVELS
10 levels in .tres files, getting wider and heavier.

TESTS
Same inputs give the same final positions (compare a hash), a known simple truss holds the lightest truck, an overloaded beam breaks, cost calculation, the beam cap is enforced.
Stop when done and report solver time per step on the debug overlay.
```

## Prompt 7: Ant Colony Commander

```text
Read CLAUDE.md first. Task: Ant Colony Commander in res://games/ants/. The player never controls single ants.

SIMULATION
- Three scent fields (food, home, danger), each a 64x128 PackedFloat32Array grid over the map.
- Each tick, fields evaporate and diffuse to neighbours. Rates come from ants.tres.
- Sim runs at a fixed 30 ticks per second, separate from rendering.
- Up to 400 ants. States: wander, follow food scent, carry food home along home scent, flee danger.
- Each ant samples three cells ahead (left, centre, right) and turns toward the strongest. Carrying ants drop home-to-food trail as they go.
- Spiders patrol danger zones and remove ants they touch.

PLAYER
- Paint food trail or danger repellent with a finger. Painting uses scent ink from a refilling budget.

LEVELS
- 8 levels: collect N food before the timer ends, or keep at least M ants alive.

RENDERING AND SPEED
- Draw all ants with one MultiMeshInstance2D. Show the scent fields as an optional overlay.
- Add a bench scene that runs 400 ants for 30 s and prints average ms per tick.

TESTS
Evaporation maths, diffusion keeps the total except for evaporation, steering picks the strongest cell, the same seed gives the same result.
Stop when done and report the bench number.
```

## Prompt 8: release build and store prep

```text
Read CLAUDE.md first. Task: prepare the first Play Store release.

1. Android export preset named "Android": Android App Bundle, Gradle build, target SDK 36, landscape, version code and name from a single place.
2. Package name: ask me. Do not invent one.
3. Icons from res://art/icon/ (adaptive foreground and background).
4. Signing only through GODOT_ANDROID_KEYSTORE_RELEASE_PATH, _USER and _PASSWORD, which I set. Do not set any debug keystore variables in the same shell.
5. A script tools/build_release.sh that runs the GUT suite, then: godot --headless --path . --export-release "Android" build/app.aab
6. Drafts in docs/store/: short and full store description, a 30-second video shot list that opens on the rail-drag mechanic, and a privacy policy for my nikhil914.github.io site that matches what the app actually collects.
7. A checklist in docs/store/release.md: closed test with at least 12 testers for 14 days, Data safety form, target audience 13+, content rating.
8. Ads or analytics: do not add any SDK. List options and ask me first.

Stop when done. Do not upload anything.
```
