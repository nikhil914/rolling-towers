# Release checklist (v1.0)

## Before the first build

- [ ] Choose the package name and set `package/unique_name` in `export_presets.cfg`. It cannot change after the first upload.
- [ ] Replace the placeholder icons in `art/icon/` (192x192 main, 432x432 adaptive foreground and background).
- [ ] In Godot: Editor > Manage Export Templates > download 4.6.3. Then Project > Install Android Build Template.
- [ ] Create an upload keystore (keep it and its password outside the repo), then set `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD`. Do not set the debug keystore variables in the same shell.
- [ ] Bump `application/config/version` in `project.godot` for every upload. The version code follows from it.
- [ ] Run `tools/build_release.sh`. It runs the tests, then writes `build/app.aab`.

## What the build declares

- Target SDK 36 (Android 16), the Play requirement for new apps from 31 August 2026.
- Permissions: vibration only. No internet permission.
- Android backup of app data is off.
- No ads, analytics, crash reporting or other SDKs.

## Play Console

- [ ] Create the app: name Rolling Towers, game, free.
- [ ] Store listing from `docs/store/listing.md`; screenshots and the 1024x500 feature graphic.
- [ ] Privacy policy URL: https://nikhil914.github.io/rolling-towers/privacy/
- [ ] Data safety form: the app collects no data and shares no data. No data is sent off the device, so encryption in transit and deletion requests do not apply.
- [ ] Ads declaration: no ads.
- [ ] Target audience: 13 and over. The cartoon look can read as aimed at children; 13+ keeps the app out of the Families policy.
- [ ] Content rating questionnaire (IARC): cartoon violence against non-human shapes, no blood, no user interaction, no purchases. Expect a low rating (for example PEGI 3 or 7, ESRB Everyone).
- [ ] App access: no login needed.

## Closed test (personal accounts made after 13 November 2023)

- [ ] Recruit at least 15 testers early so 12 stay opted in.
- [ ] Upload the AAB to the closed testing track. Use the best build on day 1 and leave it alone.
- [ ] Keep at least 12 testers opted in for 14 days in a row. Internal testing does not count.
- [ ] Ask testers to actually play; reviewers check engagement.
- [ ] After 14 days, apply for production access and answer the questions about the test.

## After launch

- v1.1 Bridge on a Budget, v1.2 Ant Colony Commander, as in `docs/plan.md`.
