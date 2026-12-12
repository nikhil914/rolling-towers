# Build prompt: five standalone games

Based on [trend-research.md](trend-research.md). Use this prompt as is to build or rebuild any of the five games.

## Shared brief (applies to every game)

You are building a small, original, offline Android game in Godot 4.6.3 with GDScript and static typing everywhere. Each game is its own Godot project in `apps/<slug>/` of this repository and ships as its own APK with its own package name.

**Stack and project settings**

- Godot 4.6.3 stable, Compatibility renderer.
- Portrait, base size 1080x1920, stretch mode `canvas_items`, aspect `expand`, handheld orientation portrait.
- Mouse-to-touch emulation on, so the game can be played on desktop.
- Tests: GUT 9.6.1. The repository keeps one copy in `addons/gut`; `apps/tools/test.sh` links it into each app before a run. Tests live in `apps/<slug>/tests/unit/`, one file per rules class.
- No plugins, ads, analytics or network code.

**Code rules**

- Rules live in `RefCounted` or `Resource` classes with no Node dependencies, so GUT can test them headless.
- Nodes are thin views: they read rules state, draw it, and forward input.
- Balance numbers live in `.tres` resources (levels, units, charms, chains). Scripts hold no tuning numbers.
- Any randomness uses a seeded `RandomNumberGenerator`, so a level or run can be replayed from its seed. Real-time simulations use a fixed step.
- Touch first: every hit target is at least 48 dp (about 120 px at base size). Use `InputEventScreenTouch` and `InputEventScreenDrag`, or Controls that receive emulated touch.
- Placeholder art only: `Polygon2D`, `ColorRect`, `_draw()` shapes and `Label`. Bright flat colours on a dark background, rounded panels, one accent colour per game.
- Build UI from Containers. No pixel-positioned layouts except the play field, which is laid out from the viewport size.
- Never use the names, art, levels or audio of existing games.

**Shared kit (`apps/<slug>/kit/`, copied per app so each app stays self-contained)**

- `Save` autoload: versioned JSON in `user://save.json`, typed getters, stars per level, settings (sound, haptics).
- `Sfx` autoload: short tones synthesised at start-up (tap, good, bad, win, lose) and a haptic pulse that respects settings.
- `Ui` static helpers: theme, big buttons, labels, panels, star strings.
- `Shell` base scene: title screen, level grid with stars and locks, settings, a results overlay, and Android back handling (back from a game returns to the menu; back on the title asks before quitting).

**Definition of done for each game**

1. `apps/tools/test.sh <slug>` passes (GUT, headless).
2. `godot --headless --path apps/<slug> --quit-after 600` prints no errors or warnings.
3. `apps/tools/build_apk.sh <slug>` produces an APK; the release workflow signs it.
4. The PR lists what to check by hand on a phone.

## Game 1: Hue Loop (conveyor colour sort)

**Pitch.** A picture made of coloured tiles sits in the middle of the screen. A conveyor loop runs around it. Tap a paint roller from the queue below: it rides the loop and, at each step, looks straight across the board and wipes the first tile in its line if the colours match. Each roller has a charge count. Clear the picture to win.

**Rules (`HueBoard`, `HueGame`).**

- Board W x H of colour ids, `-1` for empty. Levels are ASCII pictures in `levels.tres`, one letter per colour, `.` for empty.
- The loop has `2W + 2H` stops. Bottom side faces up, right side faces left, top side faces down, left side faces right. A roller enters at stop 0 and advances one stop per tick.
- At each stop the roller scans inward and finds the first non-empty tile. If that tile matches its colour and it has charge, the tile is cleared and charge drops by one.
- After one full lap a roller with charge left goes to a holding tray (tray size per level). A roller with no charge is gone.
- Rollers wait in 2 to 4 lanes; only the front of each lane can be tapped. Tray rollers can be tapped to relaunch.
- At most `belt_capacity` rollers ride at once.
- Lose when a roller must go to the tray and the tray is full. Win when the board is empty.
- Rollers are made from the picture: the tiles of each colour are split into rollers of `charge` size (last one takes the rest), shuffled into lanes with the level seed.
- Stars: 3 if the tray never held more than one roller, 2 if it never filled, 1 for any win.

**Twist.** "Pinned" tiles (`#` in the picture, grey) block line of sight until all tiles next to them are cleared, then vanish. This turns pure colour planning into order planning.

**Content.** 12 original pictures: heart, leaf, fish, mushroom, rocket, cup, sun, house, cat face, boat, flower, key. Board size grows from 8x8 to 12x12. Tray from 5 down to 4. Lanes from 2 to 4.

**Tests.** Stop-to-line mapping for all four sides; first-tile scan with gaps; charge decrement; lap ends in tray or vanishes; tray overflow loses; pinned tiles block then clear; roller generation covers every tile exactly; same seed gives same lanes.

## Game 2: Slip Out (arrow path clearing)

**Pitch.** A tight grid of arrow bars. Tap a bar and it slides off the board the way its arrow points, as long as nothing is in the way. Tap one that is blocked and it bumps and costs a heart.

**Rules (`SlipBoard`, `SlipGenerator`).**

- Grid W x H. A bar has a head cell, a direction (up, right, down, left) and a length of 1 to 3 cells that trail behind the head.
- A bar can leave when every cell from its head to the board edge, in its direction, is empty.
- Tapping a blocked bar costs one heart (3 per level). Zero hearts loses.
- Win when the board is empty. Stars: hearts left.
- Boosters per level from `levels.tres`: Hint (flashes one free bar) and Undo bump (returns one heart once).

**Generator.** Guaranteed solvable: add bars one at a time, each only where its exit path is already clear of every placed bar. Removing bars in reverse order of placement always works. Seeded per level, with a target fill ratio, size and length weights from `levels.tres`. 30 levels from 5x5 to 10x12.

**Twist.** "Spin" tiles (a few levels): a round bar that rotates 90 degrees clockwise when tapped instead of leaving, and leaves on the tap after it points at a clear path. The generator places them with a direction that is clear after one or more turns.

**Tests.** Clear-path checks in all directions, bars with length, bump costs a heart, win and lose, generated boards always solvable (solve greedily for 200 seeds), spin rotation.

## Game 3: Pantry Merge (merge-2 with orders)

**Pitch.** A cosy pantry board. Tap a crate to make basic ingredients, drag two identical items together to make the next one up the chain, and serve customer orders for coins and stars.

**Rules (`MergeBoard`, `MergeGame`, `OrderBook`).**

- Board 7 x 8 cells. Cells hold an item (chain id, tier) or the crate (generator).
- Chains in `chains.tres`, each with five to six tiers and names, for example Grain: wheat, flour, dough, bun, loaf, layer cake. Also Berry, Dairy, Leaf, Bean.
- Tapping a crate costs 1 energy and spawns a tier-1 item of one of the crate's chains (weighted, seeded) in the nearest empty cell. No empty cell means no spawn and no energy spent.
- Drag onto an identical item (same chain and tier, below max) merges into the next tier at the target cell. Drag onto an empty cell moves. Drag onto anything else swaps.
- Energy: max 30, +1 every 90 s of real time, also while the app is closed (from saved timestamps).
- Orders: three slots. Each order asks for one or two items with tiers based on player level. Serving removes the items and pays coins and XP. XP fills levels; levels unlock new chains in the crate and raise order tiers.
- Coins buy an energy refill (price in `balance.tres`).
- The whole state is saved after every action.

**Twist.** "Fresh" bonus: an order served within 3 minutes of appearing pays +50%. A small timer ring shows it.

**Tests.** Merge same, refuse different and max tier, swap, spawn placement nearest empty and none when full, energy regen across time jumps, order generation by level, serving removes exactly the items, save round trip.

## Game 4: Lucky Rolls (roguelite dice scoring)

**Pitch.** Roll five dice, keep some, reroll the rest, and score a hand. Beat a rising target each table with a few hands. Between tables, spend winnings on charms that bend the scoring rules.

**Rules (`DiceHand`, `Scorer`, `RunState`, `Shop`).**

- A run is 8 tables. Table targets come from `run.tres`.
- Per table: 4 hands, 2 rerolls per hand. Tap dice to hold them.
- Hands: high die, pair, two pair, three of a kind, small straight (4 in a row), full house, large straight (5), four of a kind, five of a kind. Each has base chips and mult in `hands.tres`.
- Score = (base chips + pips of the scoring dice + charm chips) x (base mult + charm mult) x charm multipliers.
- Beat the target: earn coins (base + 1 per unused hand). Miss it after the last hand: run over.
- Shop between tables: three random charms (seeded), reroll for 2 coins, hold up to 5 charms, sell for half.
- Charms in `charms.tres`, each with a trigger and an effect, for example: +4 mult on any pair or better; each 6 scores +12 chips; x1.5 mult on straights; even dice add +3 chips each; +1 reroll per hand; first hand of a table scores x2; +2 mult per held die.
- Seeded run: the seed shows on the results screen.

**Twist.** "Loaded die" upgrade in the shop: pick one face of one die and change it to a 7-pip star face that counts as any value for patterns.

**Tests.** Every hand pattern including wild faces, scoring formula, each charm effect, coins on win, run over on miss, shop prices and charm cap, same seed same rolls.

## Game 5: Bannerfall (simplified auto-battler)

**Pitch.** Draft a small warband, place it on a 2x4 field, and watch it fight. Three copies of a unit merge into a stronger one. Survive ten rounds.

**Rules (`Roster`, `Shop`, `Battle`).**

- Units in `units.tres`: Shieldbearer (tank), Archer (ranged), Ember Mage (splash), Mender (heals lowest ally), Shade (jumps to back row), Pikeman (hits two deep). Each has cost, HP, attack, range, speed.
- Per round: 10 gold plus up to 5 carried over, a shop of 4 random units from those unlocked by the round, reroll for 1, sell for what the unit cost (all copies).
- Field 2 rows x 4 columns plus a bench of 4. Three copies of the same unit and star merge into star 2 (x1.8 stats); three star 2 into star 3.
- Battle: fixed step, deterministic. Each unit picks the nearest enemy (front row first unless the unit says otherwise), moves its attack timer, and hits. Splash hits neighbours. Battle ends when a side is empty or after a time cap (draw counts as a loss).
- Enemy warbands are generated from a power budget per round in `rounds.tres` with the run seed.
- Lose a battle: lose one of 3 banners. Lose all: run over. Win round 10: victory and stars by banners left.

**Twist.** Banner choice: after rounds 3 and 6 pick one of two random banners that buff a role (for example tanks +20% HP, ranged +1 range). Shown as a flag on the field.

**Tests.** Buying, selling and gold, star merges from bench and field, targeting order, splash, heal, Shade jump, battle determinism from a seed, time cap draw, banner buffs, enemy budget.

## Release

- Package names: `com.redbrickdev.hueloop`, `com.redbrickdev.slipout`, `com.redbrickdev.pantrymerge`, `com.redbrickdev.luckyrolls`, `com.redbrickdev.bannerfall`.
- Version 1.0.0, version code 1 for each.
- `.github/workflows/release-apps.yml` builds all five, signs them with the release keystore secrets, and attaches them to the release for an `apps-v*` tag.
