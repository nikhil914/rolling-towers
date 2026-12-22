# Rolling Towers

Android strategy-puzzle anthology built in Godot 4. Five small games in one app:

1. **Rolling Towers** - tower defense where towers slide along rails and can be dragged mid-wave
2. **Friendly Fire Defense** - missed shots keep flying and can hit your own base
3. **Tiny Island Builder** - place one building per turn; the outer ring floods every five turns
4. **Bridge on a Budget** - design a bridge under budget and test it with heavier and heavier trucks
5. **Ant Colony Commander** - steer a colony with scent trails instead of commanding single ants

## Status

Shared shell in place: menu, settings, save data and coins. Rolling Towers is playable with 100 levels in ten chapters, Friendly Fire Defense with three maps, and Tiny Island Builder has free play and a daily island. All use placeholder shapes. Other games follow the [build plan](docs/plan.md).

## Docs

- [Feasibility study](docs/feasibility-study.md) - market, competition, design and technical feasibility, risks, timeline
- [Build plan](docs/plan.md) - phases and what each one delivers
- [Build prompts](docs/ai-build-prompts.md) - milestone-by-milestone prompts for a coding agent
- [Google Play checklist](docs/store/README.md) - building the AAB and the Play Console steps
- [Privacy policy](https://nikhil914.github.io/rolling-towers/privacy/)
- [Game handoff reports](docs/handoff/README.md) - one self-contained report per game
- [CLAUDE.md](CLAUDE.md) - project brief and coding rules for the agent

## Stack

Godot 4.6+, GDScript, Compatibility renderer, Android only (target SDK 36), GUT for headless tests.

## Development

Open the folder in Godot 4.6.3 or run from the command line:

```sh
godot --headless --path . --import
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit
godot --headless --path . --quit-after 600
```

## Release build

Run the [Release workflow](.github/workflows/release.yml) with build `store` to get the signed AAB for Play Console. The steps are in the [Google Play checklist](docs/store/README.md).
