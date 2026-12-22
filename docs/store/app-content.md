# App content answers

Answers for Play Console's App content page, with what in the game each one rests on. Google's overview is [Prepare your app for review](https://support.google.com/googleplay/android-developer/answer/9859455).

| Form | Answer | Why |
| --- | --- | --- |
| Privacy policy | https://nikhil914.github.io/rolling-towers/privacy/ | Also linked in the app under Settings > About (`shell/settings.gd`). |
| Ads | No, the app does not contain ads | `shared/ads.gd` is a stub with no SDK behind it, and nothing in the game calls it. |
| App access | All functionality is available without special access | No sign-in. Two of the games open with coins earned by playing, which any reviewer can do. |
| Advertising ID | No | No ad or analytics SDK. The bundle's only permission is `VIBRATE`, so it has no `AD_ID`. |
| Government app | No | It is a game by an independent developer. |
| Financial features | My app doesn't provide any financial features | No payments. Coins are earned in play and cannot be bought or cashed out. |
| Health | My app doesn't provide any health features | No health content, sensors or permissions. |
| News | Not a news or magazine app | Google asks for this form only from news and magazine apps. Answer no if it appears. |

The [financial](https://support.google.com/googleplay/android-developer/answer/13849271) and [health](https://support.google.com/googleplay/android-developer/answer/14738291) forms are required from every app, including those with nothing to declare, and already for a closed test.

## Data safety

- Does your app collect or share any of the required user data types? **No**

Google counts data as collected when it leaves the device ([definition](https://support.google.com/googleplay/android-developer/answer/10787469)). The game has no internet permission. Progress and settings go to `user://save.json` in the app's own storage, and Android backup is off. The daily island uses the device date without sending it. The form still has to be filled in when the answer is no.

## Content rating

Category: **Game**. Questions in the IARC form change, so match these facts to its wording.

| Topic | Answer | Why |
| --- | --- | --- |
| Violence | Mild, unrealistic | Shapes such as triangles and squares shoot at coloured balls, which burst and vanish. No people or animals are hurt. |
| Blood, gore, fear | None | |
| Sexual content, nudity, language, drugs | None | |
| Gambling, simulated gambling, random paid items | None | No purchases at all. |
| Users can interact or share content | No | Single player and offline. |
| Shares location or personal data | No | |
| Digital purchases | No | |

Expect a low rating, such as PEGI 3 or 7 and ESRB Everyone. The form decides, not this file.

## Target audience

Recommended: **13-15, 16-17 and 18 and over**. Leave the groups under 13 empty.

If the form asks whether the store listing could unintentionally appeal to children, the suggested answer is **No**:

- Pieces are plain geometric shapes. There are no characters, animals, faces or voices.
- The text talks about planning, upgrades and lines of fire. Nothing addresses children, parents or schools.

This one is a judgement, not a fact. The bright colours and the wooden toy-train look could still read as aimed at children, and Google may [reject a listing](https://support.google.com/googleplay/android-developer/answer/9867159) that looks that way while its audience is 13 and over. If that happens, there are two ways out:

1. Change the graphics Google names, and keep 13 and over.
2. Add the younger groups and follow the Families policy. The game has no ads, purchases, data collection or links other than the privacy policy, so this looks possible, but read the policy first. It limits which ad SDKs could be added later.

Do not pick a younger group only to reach more people. It is much easier to add one later than to remove it.
