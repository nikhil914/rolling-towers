# UI redesign

The app's UI was redesigned in seven phases, one pull request each, then given a second pass on what those phases left open. This file records the design choices, the audit and what each phase fixed.

## Choices

| Slot | Choice | Why |
| --- | --- | --- |
| Game name and one line | Rolling Towers: a strategy-puzzle anthology of small games (Rolling Towers, Friendly Fire Defense, Tiny Island Builder; Bridge on a Budget and Ant Colony Commander later) | From `docs/plan.md` and the store listing |
| Stack | Godot 4.6.3, GDScript with static types, Compatibility renderer, Android only, landscape 1920x1080 canvas | `CLAUDE.md` |
| Monetization | None. No ads, purchases, energy, lives or timers in any mode | `docs/store/monetization-options.md`: v1.0 ships with no ads or SDKs |
| Levels per world | One world per game. Each game is a chapter with its own accent colour and background motif (rails, targets, waves). The two TD games have three maps each | Level data is not changed by the redesign |
| Hint rule | Tiny Island Builder gets a "best spot" hint: the first one in a run is free, later ones cost coins (amount in data). The two TD games teach with pointing hints only, since a real-time defence has no single right move | Coins are earned only by playing, so hints never need money |
| Theme | A wooden toy set on a play mat. Towers are toy pieces that roll on toy tracks; the island is a board-game tile set. Warm paper colours by day, a dark felt table by night | Rolling on rails is the core rule, and toy track pieces read as "this slides along here" without text |
| Mood | Calm and tactile: soft paper backgrounds, rounded shapes, low-saturation boards with bright pieces, one celebration at the end of a level | `CLAUDE.md` forbids naming or copying existing games, so mood references are described in words rather than by app name |

### Design tokens

Tokens live in `shared/ui/tokens.tres` (built by `tools/make_ui_tokens.gd`). The theme is built from them in `shell/ui.gd`.

- Units: tokens are in dp. The canvas is 1080 px tall, and most phones are 360 dp or more tall in landscape, so 1 dp = 3 canvas px. A 48 dp target is 144 px.
- Colour roles, light and dark: bg, surface, surface_alt, outline, primary, on_primary, accent, on_accent, success, danger, text, text_muted, scrim. Contrast is checked by `tests/unit/test_ui_tokens.gd` (text 4.5:1 or more, status colours 3:1 or more).
- Spacing 4, 8, 12, 16, 24 dp. Radii 8, 14, 24 dp. One elevation (4 dp shadow).
- Type scale in sp: Caption 12, Body 14, Button 15, Hud 15, Title 18, Headline 22, Display 32. A Text size setting scales it by 1, 1.15 or 1.3, since Godot cannot read Android's font scale.
- Motion: 150, 250 and 300 ms. Reduce motion halves distances and durations; it is on when the player turns it on or the system asks for less animation.
- Fonts: Fredoka (display) and Nunito (body), both SIL OFL, bundled in `shared/ui/fonts/`.
- Per-game accent and motif in `shared/game_catalog.tres`.
- Icons are drawn in code (`shared/ui/ui_icons.gd`), never emoji.
- Every player-facing string of the screens is in `shared/strings.gd`.

## Audit

Found before any change. Status is updated by each phase.

| Id | Where | Problem | Fix | Phase |
| --- | --- | --- | --- | --- |
| A1 | All screens | Touch targets were 96 px, about 32 to 37 dp on common phones. Below 48 dp | 48 dp minimum from tokens (144 px) | 1 |
| A2 | `shell/ui.gd`, game scripts | Hard-coded colours, font sizes and margins in every screen; 28 colour literals in game views | Design tokens and a theme built from them; board colours move to tokens in phase 3 | 1, 3 |
| A3 | All screens | Engine fallback font only | Bundled display and body fonts | 1 |
| A4 | All screens | No dark mode; no text size option | Light and dark palettes, System/Light/Dark setting, Text size setting | 1 |
| A5 | Muted text | `#95a5a6` on `#2c3e50` is about 3.9:1, below 4.5:1 | New palettes, contrast tested | 1 |
| A6 | Game scripts | Strings scattered through scripts | `shared/strings.gd` | 1 |
| A7 | Shake on leaks and base hits | Always on; no reduce-motion option | Reduce motion setting and system flag halve shake | 1 |
| A8 | Play HUDs | Text buttons for pause; stats drawn straight on the map with a black outline | Icon buttons and a stats chip | 1, 3 |
| A9 | Main menu | Bridge on a Budget and Ant Colony Commander can be bought for 1000 coins and open a "Coming soon" screen | Show them as coming soon with no purchase | 2 |
| A10 | Main menu | No Continue; no splash | Home with Continue to the last played level | 2 |
| A11 | Level select | Flat row of cards; locked maps show a disabled "Locked" button (dead button); no current-level marker | Node path map with stars, dimmed locks and a gently pulsing current node | 2 |
| A12 | Tiny Island menu and play screen, TD bottom bars | Always-on rules paragraphs and instruction lines | Teach by doing with one pointing hint at a time on first play | 2 |
| A13 | Rolling Towers hints | Text banner instead of pointing at the target | Pointing hand hint | 2 |
| A14 | Tiny Island board | 88 px cells (about 29 dp) and the board ran off screen on 16:9 | Board fits the screen; drag to aim with a lifted cursor and confirm, so small cells are forgiving | 1, 3 |
| A15 | Towers | No pick-up, landing or invalid-drop feedback beyond a ring | Piece poses: idle, lift, move lean, land squash, invalid bonk, win hop | 3 |
| A16 | Results | Centred text panel; loss does not show why | Win sheet with star beat and next-level call to action; loss sheet names and highlights the cause | 4 |
| A17 | Quit prompt | System dialog with small buttons | Themed sheet | 4 |
| A18 | Tiny Island | No hint | Best-spot hint with a free first use | 4 |
| A19 | Audio | `Audio.play_sfx` is called but no sound files exist, so the game is silent | Original synthesized SFX, credited | 5 |
| A20 | Haptics | One 20 ms buzz on place and upgrade only | Tick on move, double tick on invalid, pattern on win | 5 |
| A21 | Effects | No particles or celebration | Pooled particle layer, 40 max, 1.2 s max | 5 |
| A22 | Accessibility | No screen-reader names; island board is a custom drawing with no semantics; island buildings told apart by colour and two letters | Names on every control, a focusable button per island cell, shape and pattern cues | 6 |
| A23 | Settings | No colour-blind option, tutorial reset, privacy policy link or credits | Added | 6 |
| A24 | Settings | Volume sliders write the save file on every drag step | Write on release | 6 |
| A25 | Keyboard | No focus path through menus | Focus order and visible focus rings | 1, 6 |
| A26 | Island | A run in progress is lost if the app is killed | Run saved after every move and picked up again (second pass, B4) | 8 |
| A27 | TD games | No undo | Not a defect: selling refunds 70% and acts as undo; real-time play has no single step to undo | n/a |
| A28 | Debug overlay | FPS line on screen in every debug build | Release builds never show it; debug builds show it only with `-- --debug-hud` | 7 |

## Phase log

### Phase 1: audit, tokens, theme and fonts

Version 1.1.0. Fixed A1 to A8 for the shell and the HUD chrome, and A14 in part (the board now fits on screen).

### Phase 2: level map, persistence and onboarding

Version 1.2.0. Fixed A9 to A13.

- Home: a Continue card that starts the next map of the last played game (or the first map on a fresh install), the game list, and a one-line "Coming soon" note. Bridge on a Budget and Ant Colony Commander can no longer be bought.
- Level map: maps sit on a toy track. Done maps show stars, locked maps show a lock and how many more stars they need, the current map is filled and pulses gently (no pulse with reduce motion). Tap a map to see it, tap again or press Play to start.
- Persistence: the save keeps the last played game and level. New keys are filled in by the existing migration, so the save version stays 1 and old saves load unchanged. First-run hint flags keep the version 1 `hints_done` key.
- Onboarding: one pointing marker and one short line at a time. Rolling Towers: drag a tower onto a track, slide it, upgrade. Friendly Fire: drag a tower onto a spot, then a line about missed shots while placing. Tiny Island: pick a building, tap the best safe tile, build; and one warning before the first flood. The always-on rule paragraphs and bar hints are gone.
- Settings: "First-run hints: Show again".
- Splash: the boot splash uses the light background colour with no image, so start-up blends into Home.

### Phase 3: boards, input and piece animation

Version 1.3.0. Fixed A2 for the boards, A14 and A15.

- Board colours moved to tokens (`UiBoardPalette`, light and dark). No colour literals are left in the game views.
- TD maps are a felt play mat with stitched edges, raised paths and toy track with wooden ties under the rails.
- Towers are toy pieces driven by `PieceMotion` (pure maths, tested): idle breathing, lift and stretch on pick-up, lean while sliding, squash on landing, a pop when placed, a hop on upgrade, three hops each on a win, and a shake with a fading ghost when dropped where they cannot go. Reduce motion halves distances and drops squash and breathing. Tuning lives in the tokens.
- Enemies are round toy pieces with a shadow and highlight.
- Tiny Island: tiles have a bevel; the ring that floods next is orange with a hatch mark. Buildings have a shape cue as well as a colour (roof, field rows, mill sails, tree, awning, dock planks). Placing pops the building; a flood shrinks the lost tiles into the sea. Dragging over the board moves a cursor one cell above the finger and only previews, so small cells are easy to aim and nothing is built by accident. The board reads touch events directly.
- `tools/screenshots.gd` can stage a mid-game state (`play.tscn@mid`).

Character states from the template that do not apply: towers have no face, so there is no blink or mood; "near win" and "fail" poses are left to the result sheets in phase 4.

### Phase 4: result sheets, quit sheet and island hints

Version 1.4.0. Fixed A16, A17 and A18.

- Every overlay is now a bottom sheet (`UiSheet`) that slides up over a dimmed screen; with reduce motion it fades instead.
- Win: green title, stars that pop in one by one, the run's numbers, coins earned, and Next map as the main button when the next map is open.
- Loss: the sheet says why and the board shows it. `TdLossReport` (pure, tested) tracks where damage came from. Rolling Towers flashes the path most enemies used. Friendly Fire flashes the base and gives the share of damage from your own missed shots when that was the main cause, else flashes the worst path. Retry is the main button.
- Tiny Island end: stars pop in and every building pops in a wave from the centre.
- The quit prompt is a sheet with large buttons; Back closes it.
- Hint economy (Tiny Island): a Hint button picks the best offer and safe tile and points at it. The first hint of a run is free; later hints cost coins (`games/island/data/hints.tres`, 10 coins). Coins come only from play. The TD games keep pointing hints only, since a real-time defence has no single right move.

### Phase 5: sound, haptics and particles

Version 1.5.0. Fixed A19, A20 and A21.

- Sound: 18 short effects and a calm 16-second music loop, all synthesized by `tools/make_audio.gd` (layered tones and filtered noise from `SfxSynth`), so they are original and reproducible. Buttons tick; pick-up, land, place, upgrade, sell, kill, leak, base hit, stun, invalid, build, flood, hint, unlock, each result star (rising pitch), win and loss all have a sound. The same sound never restarts within 50 ms and repeats vary pitch slightly. Music and effects follow the two volume sliders.
- Haptics: named patterns in `shared/feel.tres`: a light tick on pick-up, place and upgrade, a double tick on an invalid drop, a thud on a leak, base hit or flood, and a success pattern on a win. The Vibration setting turns them all off.
- Particles: one pooled `ParticlePool` per layer, at most 40 particles living at most 1.2 s: puffs on placing, sparks on kills, splashes on a flood, confetti on a win. Reduce motion halves counts and distances.
- Deferred: following the phone's silent switch. Godot cannot read the ringer mode without a plugin, and plugins need your approval. Media volume still applies.

### Phase 6: accessibility, settings and credits

Version 1.6.0. Fixed A22, A23, A24 and A25.

- Screen readers: every control has a name; icon buttons, level nodes, stars, coins and the Continue card were named in earlier phases, and the tower buttons now say how to place a tower. The island board has one invisible, focusable button per cell that reads "Row 2, column 3, Farm, floods soon" (`IslandBoard.describe`, tested). Moving focus onto a cell previews it; activating it twice builds, as with taps.
- Keyboard and switch access: each screen and each result sheet focuses its first or main button without showing a ring, so touch users see nothing; the ring appears once focus moves. The island board can be played fully from a keyboard.
- Colour-blind aid (Settings): swaps the damage lines, warnings, invalid ghost, health bars and the flooding ring for colours that stay apart for the common kinds of colour blindness (`board_aid` in the tokens; the damage lines are tested to differ in lightness, not only hue). A blocked tower ghost now always draws a cross, so placement never relies on tint alone. Island buildings and towers already had shapes.
- Settings: volume sliders apply at once while dragged and write the save on release. New About row with the privacy policy link (opens the browser) and a Credits screen, plus the version.
- Credits: Godot Engine (MIT, with its licence text and the list of parts it includes), Fredoka and Nunito (OFL, with their copyright lines), and the sounds, music and art made for this game. `Credits` is tested against the font folder and `third_party/LICENSES.md`. The OFL text files are now included in the Android export.
- Not done: the tower defence games still need a drag to place a tower, so they cannot be played with a screen reader alone. A tap-to-place mode would be a gameplay change and is left for you to decide.

### Phase 7: polish, performance and store assets

Version 1.7.0. Fixed A28.

- Performance: the enemy layer and the particle layer now redraw only while something is on them, plus one frame to clear. Before, both redrew every frame for the whole game. The island board already redrew only while animating.
- The debug line (frame rate and counts) shows only in debug builds started with `-- --debug-hud`, so test builds on a phone and screenshots stay clean.
- New launcher icon and store art in the game's style, drawn by `tools/make_store_art.gd`: a toy piece on a wooden track on the felt mat (adaptive icon layers kept inside the safe zone), a 512 px store icon and a 1024x500 feature graphic. This replaces the old placeholder icon script.
- Store screenshots at 1920x1080 in `docs/store/screenshots/`, and final review screenshots of every screen in light and dark in `docs/ui/screens/`.

## Second pass

A fresh audit against the same template after phase 7, looking for what the seven phases left open.

| Id | Where | Problem | Fix |
| --- | --- | --- | --- |
| B1 | TD tower bars | A tap on a tower button did nothing; a tower could only be placed by dragging it from the bar | Tap a tower button to pick it (the button fills in and one line says what to do), then tap the board to place it. A second tap on the button, or Back, puts it down. Dragging still works |
| B2 | TD boards | No screen reader or keyboard way to place, pick or slide a tower (left open in phase 6) | `TdAccessLayer`: invisible, focusable buttons over the board. While a tower is picked they are its free spots ("Place Bolt on track 2, spot 3"); otherwise they are the towers ("Bolt, level 2, on track 1"). Activating a tower selects it for Upgrade and Sell; left and right slide a Rolling Towers tower along its track. Touch passes straight through them |
| B3 | TD tower bars | A tower button pressed from a keyboard started a drag that never ended, so the next tap on the board did nothing | The key press now picks the tower like a tap |
| B4 | Tiny Island | A run in progress was lost if the app was closed (A26) | The run is saved after every move and hint. Home's Continue card and a new Continue card on the island menu pick it up; an older day's daily run is dropped. Saved as a game value, so the save stays version 1 |
| B5 | Tiny Island menu | Nothing showed that a run was waiting | Continue card with the turn and score, and Home's Continue line shows them too. One line under the cards says that starting a new island replaces it |
| B6 | Silent switch | Still not followed | Deferred: needs an Android plugin, which needs approval |
| B7 | Towers | No faces, so no blink or mood | Not a defect for toy pieces; left as is |

Walls in Friendly Fire can be tapped into place but still have no keyboard spot list, since a wall can go anywhere off the path.

### Phase 8: second pass

Version 1.8.0. Fixed B1 to B5 and A26.

- `RtGame.place_spots` and `RtGame.nudge`, `FfGame.free_spots`, `IslandGame.to_dict` and `from_dict`, and `IslandRunSave` are pure and tested. `tests/unit/test_tap_place.gd` drives both play screens through a tap-to-place and a keyboard placement.
- New screenshots in `docs/ui/screens/`: a picked tower in both defence games, and the island menu and Home with a run in progress, in light and dark. `tools/screenshots.gd` has `@armed` and `@resume` stages for them.

## Summary of deferred items

- Following the phone's silent switch needs an Android plugin, which needs approval.
- Friendly Fire walls have no keyboard spot list.
- Towers have no faces, so there are no blink or mood states.
