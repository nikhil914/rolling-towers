# Google Play checklist

Do these in order. Each step names the file or text to use.

| | |
| --- | --- |
| Package | `com.redbrickdev.rollingtower` (it can never change after the first upload) |
| First Play build | 1.9.2, version code 10902 |
| Bundle | `rolling-towers-1.9.2.aab`, from the `play-bundle` artifact of the store build |

## 1. Get the bundle

- [ ] Merge the release changes to `main`, so the bundle matches the code you keep.
- [ ] Run the [Release workflow](https://github.com/nikhil914/rolling-towers/actions/workflows/release.yml) with tag `v1.9.2` and build `store`. It tests, builds, signs and checks the AAB. It creates no tag and no GitHub release.
- [ ] Download `play-bundle` from the bottom of the run page while signed in to GitHub, and unzip it. It is kept for 30 days.
- [ ] Check that you have your own copy of the release keystore and its passwords. GitHub secrets cannot be read back.

## 2. Create the app

- [ ] In [Play Console](https://play.google.com/console), create an app: name `Rolling Towers`, default language English, **Game**, **Free**. A free app cannot be made paid later.
- [ ] Accept Play App Signing with a Google-generated key. The release keystore then becomes the upload key.

## 3. Fill in the store listing

- [ ] Store settings: category, tags and contact details from [listing.md](listing.md). The contact email is public, and the privacy policy tells people to use it.
- [ ] Main store listing: name, short description and full description from [listing.md](listing.md).
- [ ] Icon: `graphics/icon_512.png`. Feature graphic: `graphics/feature_graphic.png`.
- [ ] Phone screenshots: all six files in `screenshots/`, in number order. Use the same files for the 7-inch and 10-inch tablet slots.
- [ ] Video: optional. [video-shot-list.md](video-shot-list.md) has a 30-second plan.

## 4. Answer the App content forms

- [ ] Copy each answer from [app-content.md](app-content.md). Read its target audience section before you choose the age groups.

## 5. Internal test

- [ ] Upload the AAB to the internal testing track, with the text from [release-notes/play-first-release.txt](release-notes/play-first-release.txt).
- [ ] Uninstall any APK you installed from GitHub. Play signs with a different key, so the two cannot replace each other.
- [ ] Install from the internal test link and play. Check:
  - one level of each game, and every build spot on the three Friendly Fire maps
  - progress and settings after closing and reopening the app
  - the back gesture, sound, vibration, and the privacy policy link in Settings
  - the launcher icon, also with themed icons turned on (Android 13 or newer)
- [ ] Read the pre-launch report in Play Console and send on anything it flags.

## 6. Closed test

Google asks for this only on personal accounts created after 13 November 2023 ([rules](https://support.google.com/googleplay/android-developer/answer/14151465)). On any other account, go to step 7.

- [ ] Find at least 15 testers, so that 12 stay.
- [ ] Promote the internal release to the closed testing track and send testers the opt-in link.
- [ ] Keep at least 12 testers opted in for 14 days in a row. Internal testers do not count, and a tester who leaves and comes back starts again.
- [ ] Ask testers to play and to send feedback. Note what they said and what you changed, because the next form asks.
- [ ] On the Dashboard, choose **Apply for production**. Google usually answers within seven days.

## 7. Production

- [ ] Choose countries, promote the tested release to production, and send it for review.

## Later updates

- Raise `application/config/version` in `project.godot` for every upload. The version code follows from it: 1.9.2 becomes 10902, and Play refuses a code it has already seen.
- Update the privacy policy and [app-content.md](app-content.md) before adding ads, purchases, analytics or any network use. [monetization-options.md](monetization-options.md) lists the choices.
- To build on your own machine, install the 4.6.3 export templates and the Android build template in Godot, set `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD`, and run `tools/build_release.sh`. Godot takes one password, so this works only when the keystore and the key share it.

## Play rules this build meets

Checked on 22 December 2026.

| Rule | This build | Source |
| --- | --- | --- |
| New apps target Android 16 (API 36) | Target SDK 36, minimum 24 (Android 7.0) | [Target API level](https://developer.android.com/google/play/requirements/target-sdk) |
| 64-bit libraries support 16 KB pages | The store build fails if one is not aligned | [16 KB pages](https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html) |
| New apps upload an AAB and use Play App Signing | Signed AAB | [App bundles](https://android-developers.googleblog.com/2021/06/the-future-of-android-app-bundles-is.html) |
| Icon 512x512, feature graphic 1024x500 without alpha, 2 to 8 screenshots per device type | Icon, graphic and six 1920x1080 screenshots | [Preview assets](https://support.google.com/googleplay/android-developer/answer/9866151) |
| Title up to 30 characters, no price or ranking claims in title or icon | 14 characters, none | [Metadata policy](https://support.google.com/googleplay/android-developer/answer/9898842) |
| Launcher icon keeps its mark in the middle 66 dp | Adaptive layers plus a one-colour layer for themed icons | [Adaptive icons](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive) |
| Package name registered to a verified developer | Play registers it when you create the app | [Developer verification](https://developer.android.com/developer-verification/guides/google-play-console) |
