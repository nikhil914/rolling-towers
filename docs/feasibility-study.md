# Rolling Towers feasibility study

December 2026

## Verdict

Go, as a small solo project with a 2-week kill gate. Rolling Towers is easy to build: it is a 2D tower defense with a few hundred sprites at most, well within any engine on a budget phone. The real questions are whether dragging towers mid-wave is fun on a 6-inch screen, and whether a crowded genre will notice it. Prove the first with a cheap prototype before you spend on art or content.

| Dimension | Rating | Why |
| --- | --- | --- |
| Technical feasibility | High | 2D, low entity count; rails map directly onto engine path/curve nodes |
| Design risk | Medium | Mid-wave dragging can turn into frantic juggling; needs tuning |
| Novelty | Medium | Movable towers exist on Steam and itch.io; no mobile hit owns "towers on rails" |
| Market | Medium-low | Big genre, but crowded, with high install costs and weak retention |
| Solo effort to Play Store | About 4–5 months part-time | Prototype, vertical slice, content, 14-day closed test |
| Upfront cost | Low | Free engine, CC0 or cheap art packs, US$25 Play account |

## All five games in one app (ideas 26–30)

One app with all five is feasible, but it is roughly 2.5 times the work of Rolling Towers alone: about 40 part-time weeks instead of 17. Two games carry most of the risk. Bridge on a Budget needs a custom physics solver, and Ant Colony Commander needs a fast swarm simulation. Launch with the three cheaper games and add the other two as updates.

| # | Game | Build difficulty | Core tech | Reuse | Main risk | MVP effort (part-time) |
| --- | --- | --- | --- | --- | --- | --- |
| 26 | Rolling Towers | Medium | Path2D rails, waves, targeting | Base for 27 | Mid-wave dragging feels frantic | 10–12 weeks |
| 27 | Friendly Fire Defense | Medium | Projectiles keep flying and can hit your own base | About 80% of 26: path, waves, towers, economy | Hard to read; needs a line-of-fire preview when placing | 3–4 weeks |
| 28 | Tiny Island Builder | Low–medium | Turn-based grid, adjacency scoring, flood ring every 5 turns | Shared shell only | Scoring balance | 4–5 weeks |
| 29 | Bridge on a Budget | High | Spring-mass truss physics, stress and breaking, truck convoy | Shared shell only | Stable, predictable physics; level design | 8–10 weeks |
| 30 | Ant Colony Commander | High | Pheromone grid that spreads and fades; hundreds of ants | Shared shell only | Performance; indirect control can feel unfair | 8–10 weeks |

Efforts assume roughly 10–12 hours a week and placeholder or bought art. The shared shell adds 2–3 weeks once: game picker, save data, settings, audio, ads and purchases.

### Notes per game

- **Friendly Fire Defense** is nearly free once Rolling Towers exists. The new code is projectiles that keep travelling after a miss, plus collision with the base and other towers.
- **Tiny Island Builder** has proven demand. A paid mobile version of Islanders, with the same build-and-score-by-neighbours loop, launched at US$4.99 ([App Store](https://apps.apple.com/app/id6745312000)). Players of the jam game Tiny Islands keep asking for a mobile version ([itch.io](https://dr-d-king.itch.io/tiny-islands/comments?before=178)).
- **Bridge on a Budget** should not use Godot's built-in rigid-body joints. Truss bridges need a small custom solver (Verlet integration with distance constraints) so results are stable and the same every run. The Poly Bridge team built a custom engine for exactly this reason ([App Store](https://apps.apple.com/app/id1524371466)). Use "in the style of" only as inspiration: no Poly Bridge name, art or levels.
- **Ant Colony Commander** works if ants read a coarse pheromone grid, for example 64×128 cells, instead of checking each other. Draw ants in one batch (MultiMeshInstance2D) and cap the count around 300–500 on mobile. AntWorld on iOS shows this kind of simulation is shipping on phones ([App Store](https://apps.apple.com/app/antworld/id6755539650)).

### How to package it

The generic "mini games collection" category is crowded and poorly rated. AppGoblin counts roughly 50,000–98,000 competing apps on the "collection" keyword, with average ratings of about 2.4–2.9 ([AppGoblin](https://appgoblin.info/apps/com.jsj.mini.games/keywords), [AppGoblin](https://appgoblin.info/apps/com.minigame.collection.rsw/keywords)). Position it as a strategy-puzzle anthology with one art style, not as "mini games".

- One Godot project. Each game is a self-contained scene under `games/<name>/`, loaded on demand. Shared autoloads handle save, audio, economy and ads.
- A shared coin and unlock track across games, plus a daily challenge that rotates between them. A Product Hunt user reviewing a collection app asked for exactly this kind of daily streak ([Product Hunt](https://www.producthunt.com/products/miniplay-hub-multiple-games)).
- Free download with Rolling Towers fully open. Other games unlock with coins or one "unlock all" purchase.
- The store page leads with one hook (the rail-dragging clip), then shows the other games as extras.

### Release plan

1. v1.0: shared shell plus Rolling Towers, Friendly Fire Defense and Tiny Island Builder. About 22 weeks, then the 14-day closed test.
2. v1.1: Bridge on a Budget, about 10 weeks after launch.
3. v1.2: Ant Colony Commander, about 10 weeks after that.

The 2-week fun gate on Rolling Towers still comes first. If it fails, the anthology can open with Tiny Island Builder instead, because it shares no code with the tower defense games.

Step-by-step prompts for a coding agent to build all five games: AI build prompts

## The concept

The player defends one winding path across 10 waves. Towers are bought with coins from kills. Each tower sits on a rail and can be dragged along it during a wave. The game is lost when 20 enemies reach the exit.

The rail is the whole idea. In a standard tower defense, placement is a one-time decision. Here it becomes a live, ongoing choice: a tower can cover two bends of the path, but not both at once. That turns the passive watching phase of the genre into active play, which suits touch input.

The starter brief is a sound MVP scope:

- 1 map, 1 path, 10 waves, 3 tower types, a 20-leak lose condition
- Colorful cartoon art and upbeat music, which can come from CC0 or low-cost asset packs at the prototype stage

What the brief leaves open, and what the prototype must decide:

1. Does a tower move instantly to your finger, or at a capped rail speed? A speed cap makes position a real decision.
2. Does a tower fire while moving? Firing at reduced accuracy keeps dragging from feeling like a penalty.
3. Can two towers share a rail and block each other?
4. How long are rails, and how many bends of the path can one rail cover?

## Market

Mobile tower defense is a multi-billion-dollar genre, and Android takes the larger share. The catch is that a new indie title rarely holds on to players for long. Report estimates disagree widely, so read the market size only as "large".

| Signal | Figure | Source |
| --- | --- | --- |
| Global mobile TD market, 2025 | US$3.08B (one report); US$4.75B (another) | [MarketResearch.com](https://www.marketresearch.com/Diligence-Insights-v4290/Mobile-Tower-Defense-Games-Size-41621882), [SNS Insider](https://www.snsinsider.com/reports/mobile-tower-defense-games-market-8567/segmentation) |
| Android share of genre revenue, 2025 | 62.4% | [SNS Insider](https://www.snsinsider.com/blogs/mobile-tower-defense-games-industry) |
| Revenue model | Freemium dominates; hybrid IAP plus rewarded ads is the 2025 trend | [SNS Insider](https://www.snsinsider.com/press-release/global-mobile-tower-defense-games-market), [P&S Market Research](https://pmarketresearch.com/it/?p=10386) |
| Named challenges | Saturation, high install costs, short retention cycles | [SNS Insider](https://www.snsinsider.com/blogs/mobile-tower-defense-games-industry) |
| Median D1 / D7 retention, all mobile games | \~22% / \~4% | [GameAnalytics 2026 summary](https://investgame.net/wp-content/uploads/2026/01/2026-01-20-Mobile_retention_benchmarks_2026.pdf) |
| Top 10% D1 / D7 retention | \~40% / \~12% | same |

For this project, the useful reading is that the audience exists and plays on Android. The hard part is getting found, not demand. A strong hook that shows in a 5-second store video matters more than content volume, and "drag your towers along rails" is that kind of hook.

## Competition and prior art

Movable towers are an established twist, mostly on PC and in game jams. Towers that slide along fixed rails have only shown up in jam games. None of these is a polished mobile release, so the slot is open but not unexplored.

| Game | Platform | How towers move | Relevance |
| --- | --- | --- | --- |
| [RotatrixTD](https://itch.io/jam/kenney-jam-2021/rate/1168686) | itch.io (Kenney Jam 2021) | Towers move on rails | Closest match; jam scope only |
| [Rat Trail](https://jbroook.itch.io/rattrail) | itch.io | Turrets loop around a train track | Rail TD praised for art and tension |
| [The Great Train Defence](https://dandoesathing.itch.io/the-great-train-defence) | itch.io | Carriages carry towers along a track | The "can't be everywhere at once" tension, shown |
| [Train Towers](https://store.steampowered.com/app/4441020) | Steam | Towers built onto a moving train | Commercial roguelike take on rails |
| [Porta-Tower](https://store.steampowered.com/app/2180950) | Steam | Pick up and move towers freely | Free movement; moving to upgrade costs coverage |
| [Movefort](https://store.steampowered.com/app/3232250) | Steam | Towers on one moving platform | Pausable repositioning |
| [Elemental Defenders](https://store.steampowered.com/app/1270780) | Steam | Towers move around enemies | 200+ towers; markets "towers on the move" |
| [One Tower Challenge](https://imagecampus.itch.io/onetowerchallenge) | Mobile / itch.io | Drag a single tower between spots | Mobile drag-to-move on one tower |
| [Kingdom Rush](https://www.Wikipedia.org/wiki/Kingdom_Rush) | Mobile, PC, console | Fixed towers; one movable hero | Quality bar of the genre on mobile |

What jam players said about rail TDs is useful design input. One player liked that towers kept shooting while held, and asked for clearer warning before towers fell off the rails ([comment](https://itch.io/post/8446184)). Another suggested upgrades for longer or shorter rails and towers that follow enemies ([comment](https://itch.io/post/4330462)). On a train-based rail TD, one player found it frustrating to route through long twists of track ([comments](https://dwdraws.itch.io/infernalenginedefender/comments?after=0)). That points to keeping rails short and readable.

## Design feasibility

The mechanic works on touch if each drag is a deliberate choice, not a reflex. The failure mode is a game that turns into frantic swiping between towers. Most of the fixes below are tuning values, not systems.

What makes it work:

- **Capped rail speed.** A tower slides toward the finger at a set speed instead of teleporting, so the player commits to a position.
- **Firing while moving**, at reduced fire rate or accuracy, so dragging never feels like turning a tower off.
- **Short, readable rails.** One rail should cover two or three bends of the path at most, and be visible at a glance.
- **Generous touch targets.** Grab radius around 48dp, well beyond the sprite. A drag anywhere along a rail can also grab the nearest tower on it.
- **Optional slow-motion while a finger is down**, at 0.5x for example. This is the classic mobile fix for real-time micromanagement, and it can scale with difficulty.
- **Wave telegraphing.** Show which side the next group comes from 2–3 seconds ahead, so moves are planned, not reactive.

Upgrades that deepen the mechanic later: faster rail motors, longer rails, rail junctions that let a tower switch lines, auto-tracking that follows the lead enemy, and enemies that jam or cut rails.

Play-test question for the prototype: after 3 waves, do testers move towers because they want to, or because they have to? If they only drag in panic, add slow-motion and telegraphing before anything else.

## Technical feasibility

Use Godot 4 with GDScript. Its path nodes model both the enemy path and the tower rails directly, it is free, and it exports Play-ready App Bundles. libGDX with Kotlin is a fair second choice if you would rather stay in Android Studio and in your own language.

| Option | Cost | Fit for Rolling Towers | Main drawback |
| --- | --- | --- | --- |
| Godot 4 (GDScript) | Free, MIT | Path2D/PathFollow2D for enemies and rails; scene editor for maps; [exports APK and AAB](https://developer.android.com/games/engines/godot/godot-export?hl=en) | New language; some forum reports of 2D frame drops on Android ([example](https://forum.godotengine.org/t/godot-4-mobile-performance/142637)) |
| libGDX (Kotlin) | Free, open source | Full control, Gradle and Android Studio you already know | No visual editor; you build map tooling and UI yourself |
| Unity 6 | Free under US$200K revenue and funding ([Unity](https://unity.com/runtime-fee)) | Mature 2D tools and asset store | Heavier editor and builds; more overhead for a small 2D game |
| Jetpack Compose Canvas | Free | Possible for a prototype | Game loop, collision and audio all hand-rolled; not worth it |

How the rail mechanic maps to code in Godot:

1. Each rail is a `Path2D` with a `Curve2D`; each tower is a child of a `PathFollow2D` on it.
2. On drag, project the touch point onto the curve with `Curve2D.get_closest_offset()`, then move the tower's offset toward it at a capped speed each frame.
3. Enemies follow the main `Path2D` the same way; their progress value doubles as the "first enemy" targeting key.
4. Waves, towers and enemies are data files (Godot `Resource`s or JSON), so balancing never touches code.

Performance is not a real risk. Ten waves of enemies plus projectiles is a few hundred sprites. Use the Compatibility renderer for the widest device range, pack sprites into atlases, and profile on a cheap Android phone, not in the editor ([guide](https://gtstu.com/godot-4-optimize-android-ios/)). Godot 4.6 added mirroring a connected Android device in the editor, which speeds up touch testing ([Godot](https://godotengine.org/article/godot-mobile-update-apr-2026/)).

## Scope and timeline

A Play Store release of the starter brief takes about 17 weeks at roughly 10–12 hours a week. Only the first 2 weeks are at risk if the mechanic is not fun.

| Phase | Weeks | Work | Gate |
| --- | --- | --- | --- |
| Prototype | 1–2 | Grey-box map, drag on 3 rails, 5-player play-test | Fun gate: 3 of 5 want another run |
| Vertical slice | 3–6 | 1 polished map, 10 waves, 3 towers, art and music pass | |
| Content, polish | 7–14 | 3–5 maps, upgrades, ads and one IAP, store page and video | |
| Closed test | 15–16 | 12+ testers, 14-day frozen build, apply for production | Launch after production access |

The closed test cannot be shortened, so recruit testers during content work. Your Android and Gradle experience mainly saves time on export, signing and store setup, not on game code.

## Play Store requirements

The 14-day closed test is the one gate that adds calendar time, so recruit testers before the build is done. Everything else is a checklist.

- **Target API 36.** New apps must target Android 16 (API level 36) from 31 August 2026 ([Google Play](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)). Set this in the Godot export preset or Gradle file.
- **Closed test: 12 testers for 14 days**, if the Play account is a personal one created after 13 November 2023 ([Google Play](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)). Internal testing does not count toward it ([Indie Hackers](https://www.indiehackers.com/post/google-play-internal-vs-closed-vs-open-testing-guide-ffe63a3057)). Reviewers also look at whether testers actually played, so ship your best build on day 1 and leave it alone ([DEV](https://dev.to/testerscommunity/google-play-rejected-my-app-after-14-days-of-testing-here-is-what-i-did-wrong-3c21)). Organization accounts are exempt.
- **Android App Bundle (AAB)**, which needs Godot's Gradle (custom) build ([Android Developers](https://developer.android.com/games/engines/godot/godot-export?hl=en)).
- **Privacy policy and Data safety form.** Host the policy on your nikhil914.github.io site. Ads or analytics SDKs must be declared.
- **Target audience.** The cartoon style can read as aimed at children. Choose 13+ unless you want to meet the Families policy and use only certified ad networks.

## Monetization

Launch free, with rewarded ads plus a single "remove ads and unlock all maps" purchase. That follows the genre's hybrid trend without building a live-ops economy that one person cannot run.

| Model | Pros | Cons | Fit |
| --- | --- | --- | --- |
| Free + rewarded ads + one unlock IAP | Low barrier; ads opt-in (e.g. double coins after a wave); one simple purchase | Needs an ads SDK, consent flow and Data safety entries | Best |
| Premium (US$2–4) | No SDKs, simplest privacy story | Very few installs without marketing | Good if it is a portfolio piece |
| Free + gacha towers or energy | Highest revenue ceiling in the genre | Needs constant content and live ops; players complain about end-game grind | Poor for solo |

On the last row: players of a successful roguelike TD on iOS say the end game turns into grinding tower levels ([App Store reviews](https://apps.apple.com/us/app/id6449416723?l=en-us)). A small game should not compete on that.

## Risks and mitigations

The two risks that could sink the project are the core loop not being fun and nobody finding the game. Both can be tested cheaply before most of the effort is spent.

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Mid-wave dragging feels frantic, not tactical | Medium | High | Speed cap, fire-while-moving, slow-mo on touch, telegraphed waves; kill gate at week 2 |
| Low discovery in a crowded genre | High | High | Hook visible in the first 5 seconds of the store video; post short clips of the mechanic; no paid install campaigns until D1 is above 30% |
| Weak retention after 10 waves | High | Medium | Add maps and star ratings before launch; endless mode is cheap once waves are data-driven |
| Fingers cover the action on small phones | Medium | Medium | Pull the tower offset above the finger while dragging; large grab radius; test on a 6-inch phone |
| Closed-test delay or rejection | Medium | Medium | Recruit 15+ testers early; freeze the build for 14 days |
| Godot performance on low-end Android | Low | Medium | Compatibility renderer, atlases, profile on a budget device in week 1 |
| Art and audio quality bar | Medium | Medium | CC0 or paid packs for the prototype; commission a consistent style only after the gate |
| Scope creep (roguelike, PvP, meta-progression) | High | Medium | Ship the brief as written first; treat everything else as an update |

## Recommendation and next steps

Build a grey-box prototype in Godot over the next 2 weeks and let 5 players decide whether to continue. Spend no money on art until the gate is passed.

- [ ] Set up a Godot 4 project with a Compatibility renderer and an Android export preset targeting API 36
- [ ] Grey-box 1 map: one path, 3 rails, 3 tower types as coloured shapes, 10 data-driven waves
- [ ] Implement drag along the rail with a speed cap and fire-while-moving; add a slow-mo toggle
- [ ] Play-test with 5 people on real phones; note whether they move towers by choice or in panic
- [ ] Gate decision: continue only if at least 3 of 5 want another run without being asked
- [ ] If continuing, start recruiting 15+ closed testers and pick an art direction

## Sources

Links are given beside each table above. Market and retention figures are third-party estimates and vary between reports.
