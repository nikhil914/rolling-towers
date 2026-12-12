# Mobile game trend research, December 2026

Research for the next five standalone games from Red Brick Dev. Sources are listed at the end. Figures are as reported by each source.

## Market picture

- Global mobile IAP revenue was about $40B in H1 2026, down 2% year on year, and downloads kept falling (H1 downloads down about 12%). Growth now comes from better retention and monetisation per player, not from more installs.
- Strategy earns the most ($9.3B in H1 2026) and was the only genre that grew in revenue, downloads and time spent in 2025. Puzzle is second ($8.1B) and, with Lifestyle, makes up 74% of installs.
- Scaling titles had about 2x the D30 ARPU of shrinking titles at the same install cost. Depth and a meta loop matter more than ad spend.
- Arcade and Simulation downloads fell about 17% and 11% in Q3 2026. Classic match-3 is saturated: none of 120 new releases reached $100K a month.

## What is rising

1. **Sort, block and screw puzzles (hybridcasual).** Nearly $600M IAP in H1 2026. Sort revenue more than tripled year on year and passed Blast. Conveyor and "flow" sorting, where colour pieces ride a loop around a board and clear matching cells, started a wave of "pixel", "flow" and "loop" games. The top 10 hybridcasual puzzles in November 2026 needed about $5.2M a month, nearly triple the bar a year earlier. Analysts say Sort still has the most open design space.
2. **Path-clearing arrow puzzles.** Tap a piece and it slides out the way its arrow points, if the path is clear. Pure hypercasual versions hit a low revenue ceiling; versions with lives, boosters and an economy do much better (about $8M this year for the leader).
3. **Merge-2 with orders.** About $1.2B in H1 2026, roughly double the year before, with downloads up 20%. Merge boards are also being added to other genres as events.
4. **Roguelite score-attack and deckbuilders.** A "deck builder renaissance" continues on mobile after the breakout of poker-style scoring roguelites: short runs, rising score targets, and a shop of modifiers that break the scoring rules. Dice and card variants top premium and indie charts.
5. **Simplified auto-battlers.** Large publishers are soft launching auto-battlers that strip the genre to drafting, placement and merging three copies into a stronger unit. They sit in Strategy, the top revenue genre.

Also noted: life sims (+76% revenue), farming (+15%), eat-and-grow, creature collecting, and web shops for direct purchases. These need servers, large art budgets or live ops, so they are out of scope for small offline games.

## What this means for us

- Small, offline, readable games with a strong core loop and a light meta (stars, levels, unlocks) fit the trend toward hybridcasual depth.
- Portrait, one-thumb play is the norm for every rising puzzle subgenre.
- Each game should add one twist of its own rather than copy a hit. Mechanics are shared across the genre; names, art and levels must be our own.
- No ads or analytics SDK until Nikhil decides on monetisation. Keep progression fair without them.

## The five picks

| Game | Trend | Package |
|---|---|---|
| Hue Loop | Conveyor colour sort | com.redbrickdev.hueloop |
| Slip Out | Path-clearing arrow puzzle | com.redbrickdev.slipout |
| Pantry Merge | Merge-2 with orders | com.redbrickdev.pantrymerge |
| Lucky Rolls | Roguelite dice scoring | com.redbrickdev.luckyrolls |
| Bannerfall | Simplified auto-battler | com.redbrickdev.bannerfall |

The build prompt for all five is in [build-prompt.md](build-prompt.md).

## Sources

- [AppMagic, Casual Games Report H1 2026](https://appmagic.rocks/research/casual-report-H12026/?hl=en)
- [AppMagic, New Puzzle Order: The Rise of Sort, Block, and Screw](https://appmagic.rocks/blog/new-puzzle-order-sort-block-screw)
- [Gamigion, Top 10 Grossing Hybridcasual Puzzles in November 2026](https://www.gamigion.com/top-10-grossing-hybridcasual-puzzles-in-november-2026/)
- [GameRefinery, Mobile game market review September 2026](https://www.gamerefinery.com/mobile-game-market-review-september-2026/)
- [AppFollow, Most Popular Mobile Game Genres 2026](https://appfollow.io/blog/popular-mobile-game-genres-2026)
- [State of Mobile Gaming 2026](https://melanyalaz.substack.com/p/state-of-mobile-gaming-2026)
- [Deck builder renaissance 2026](https://www.switchbladegaming.com/strategy-games/deck-builder-renaissance-2026/)
