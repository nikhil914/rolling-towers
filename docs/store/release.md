# Release checklist

## Build the bundle

- [x] Package name: `com.redbrickdev.rollingtower` (set in `export_presets.cfg`). It cannot change after the first upload.
- [x] Launcher icons in `art/icon/`.
- [x] Upload key: the release keystore in the repository secrets (`RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`). Keep a copy of the keystore and its passwords outside GitHub, since secrets cannot be read back.
- [ ] Bump `application/config/version` in `project.godot` for every upload. The version code follows from it: 1.9.1 becomes 10901.
- [ ] Run the [Release workflow](https://github.com/nikhil914/rolling-towers/actions/workflows/release.yml) with the tag `v<version>` and build `store`. It runs the tests, builds and signs the AAB, checks it, and keeps it for 30 days as the `play-bundle` artifact on the run page. It does not create a tag or a GitHub release.

To build on your own machine instead, install the 4.6.3 export templates (Editor > Manage Export Templates) and the build template (Project > Install Android Build Template), set `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD`, and run `tools/build_release.sh`. It writes `build/app.aab`. Godot takes one password, so this only works when the keystore and the key share it.

## What the build declares

- Target SDK 36 (Android 16), the Play requirement for new apps from 31 August 2026. Minimum Android 7.0.
- 32-bit and 64-bit ARM, with 16 KB aligned 64-bit libraries.
- Permissions: vibration only. No internet permission.
- Android backup of app data is off.
- No ads, analytics, crash reporting or other SDKs.

## Play Console

- [ ] Create the app: name Rolling Towers, game, free. Accept Play App Signing, so Google holds the app signing key and the release keystore is only the upload key.
- [ ] Store listing from `docs/store/listing.md`; screenshots and the 1024x500 feature graphic.
- [ ] Privacy policy URL: https://nikhil914.github.io/rolling-towers/privacy/
- [ ] Data safety form: the app collects no data and shares no data. No data is sent off the device, so encryption in transit and deletion requests do not apply.
- [ ] Ads declaration: no ads.
- [ ] Target audience: 13 and over. The cartoon look can read as aimed at children; 13+ keeps the app out of the Families policy.
- [ ] Content rating questionnaire (IARC): cartoon violence against non-human shapes, no blood, no user interaction, no purchases. Expect a low rating (for example PEGI 3 or 7, ESRB Everyone).
- [ ] App access: no login needed.
- [ ] Other App content forms: not a news, government, health or financial app, and no advertising ID.
- [ ] Store settings: category Strategy and a contact email. The email is shown publicly, and the privacy policy points to it.

## Closed test (personal accounts made after 13 November 2023)

- [ ] Recruit at least 15 testers early so 12 stay opted in.
- [ ] Upload the AAB to internal testing first and play it on a phone. Uninstall any APK from GitHub before that, because Play signs the app with a different key.
- [ ] Promote the same release to the closed testing track. Use the best build on day 1 and leave it alone.
- [ ] Keep at least 12 testers opted in for 14 days in a row. Internal testing does not count.
- [ ] Ask testers to actually play; reviewers check engagement.
- [ ] After 14 days, apply for production access and answer the questions about the test.

## After launch

- v1.1 Bridge on a Budget, v1.2 Ant Colony Commander, as in `docs/plan.md`.
