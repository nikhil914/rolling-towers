# Store listing

Every number here was checked against the game data. Check it again when levels, maps or towers change.

## App name (max 30 characters)

Rolling Towers

## Short description (max 80 characters)

Drag your towers along rails mid-wave. Three strategy games, no ads, offline.

## Full description (max 4000 characters)

Your towers aren't stuck where you put them.

In Rolling Towers, every tower sits on a rail. While a wave is coming, drag it along the rail to cover the next bend. One tower can guard two corners, but never both at once. Every wave turns into a string of small, quick decisions.

ROLLING TOWERS
- Slide towers along rails while the enemies move
- Four towers: fast Bolt, splashing Mortar, slowing Frost and long-range Lance
- Two upgrades per tower, plus a motor that makes it slide faster
- Optional slow motion while your finger is down
- 100 levels in ten chapters, with armored, healing and splitting enemies along the way

FRIENDLY FIRE DEFENSE
Every missed shot keeps flying. Place towers so their misses fly into empty ground, not into your base or your other towers. Build walls to catch strays. A preview shows the lines of fire before you build, with the ones that hit your base in red. Three maps of ten waves each.

TINY ISLAND BUILDER
A calm turn-based puzzle. Place one building per turn and score points for good neighbours. The sea takes the outer ring of land after five turns and the next ring after ten. Play a new island any time, or the daily island, which offers everyone the same buildings that day.

ALSO
- Plays fully offline
- No ads, no purchases, no account, no data collected
- Rolling Towers is open from the start. Coins you earn by playing open the other two games
- Light and dark themes, larger text, colour-blind aid and reduced motion

## Store settings

- App or game: Game
- Category: Strategy
- Tags (max 5): Tower defense, Strategy, Tactics, Puzzle, Casual

Google does not publish its tag list. These five come from [AppTweak's copy of it](https://www.apptweak.com/en/aso-blog/complete-list-of-available-google-play-store-tags), last updated in September 2024. If one is missing under **Manage tags**, leave it out.

## Contact details

- Email: required and shown publicly. Use an address you are happy to publish.
- Website: optional, https://nikhil914.github.io/
- Phone: optional, leave empty.

## Privacy policy

https://nikhil914.github.io/rolling-towers/privacy/

## Graphics

| Slot | File |
| --- | --- |
| App icon, 512x512 | `graphics/icon_512.png` |
| Feature graphic, 1024x500 | `graphics/feature_graphic.png` |
| Screenshots, 1920x1080 landscape | `screenshots/01` to `06` |

`tools/make_store_art.gd` draws the icon, the launcher icon layers in `art/icon/` and the feature graphic. `tools/store_screenshots.gd` plays the real game scenes to take the screenshots. Both save over the old files and need a display, for example `xvfb-run`.
