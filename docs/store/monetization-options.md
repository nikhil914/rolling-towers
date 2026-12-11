# Ads and purchases: options

v1.0 ships with no ads, no purchases and no SDKs. `shared/ads.gd` is a stub, so nothing in the build talks to a network. The feasibility study recommends rewarded ads plus one "unlock all" purchase. These are the options to choose from before any SDK goes in.

| Option | What it adds | Store and privacy impact | Fit |
| --- | --- | --- | --- |
| Stay free with no ads | Nothing | Simplest Data safety form, no consent dialog | Good for launch and the closed test |
| One "unlock all games" purchase via Google Play Billing (Godot Play Billing plugin) | Plugin, billing permission, purchase restore | Declare purchases; no personal data collected by you | Good, low effort |
| Rewarded ads via AdMob (Godot AdMob plugin) | Ads SDK, internet permission, UMP consent dialog in the EEA/UK | Data safety must declare device IDs and ad data; target audience 13+ matters | Fits the genre; most work |
| Premium price (US$2-4) | Nothing in code | Simplest privacy story | Few installs without marketing |

Each SDK option needs a plugin, which CLAUDE.md says to ask about first. The privacy policy at https://nikhil914.github.io/rolling-towers/privacy/ must be updated before any of them ships.
