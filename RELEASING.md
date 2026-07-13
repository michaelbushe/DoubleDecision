# Releasing Double Decision to the app stores

This guide takes the app from source to submitted on every store. The repo is
already configured (icons, splash, identifiers, privacy manifests, store copy,
packaging, and CI); what remains needs **your developer accounts and signing
credentials**, which are never committed here.

- **App name:** Double Decision
- **Bundle / application ID:** `com.mindfulsoftware.double_decision`
  (Apple bundle id `com.mindfulsoftware.doubleDecision`)
- **Version:** set in `pubspec.yaml` as `version: 1.0.0+1`
  (`<marketing version>+<build number>`)

Store listing text, keywords, and categories: [`store/listing.md`](store/listing.md).
Privacy answers: [`store/data-safety-and-privacy.md`](store/data-safety-and-privacy.md).
Privacy policy to host: [`store/privacy-policy.md`](store/privacy-policy.md).

---

## 0. One-time prerequisites

- Flutter 3.44+ / Dart 3.12+.
- Accounts: **Google Play Console** ($25 one-time), **Apple Developer Program**
  ($99/yr, needed for App Store + macOS notarization), **Microsoft Partner
  Center** (one-time fee), **Snapcraft/Ubuntu One** (free).
- **Host the privacy policy** at a public URL (e.g. enable GitHub Pages and
  publish `store/privacy-policy.md`). Every store requires the URL.
- Capture screenshots — see [`store/screenshots/README.md`](store/screenshots/README.md).

## 1. Bump the version

Edit `pubspec.yaml` → `version:`. Increase the build number (`+N`) for every
upload; increase the marketing version for user-facing releases.

## 2. Regenerate icons / splash (only if the source art changed)

```bash
dart run tool/generate_icons.dart      # regenerate assets/icon/*.png
dart run flutter_launcher_icons        # all platforms
dart run flutter_native_splash:create  # all platforms
```

---

## 3. Google Play (Android)

1. Create an **upload keystore** (once) and never commit it:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copy `android/key.properties.example` → `android/key.properties` and fill in
   the passwords, alias, and absolute `storeFile` path. (Both files are
   gitignored.)
3. Build the App Bundle:
   ```bash
   flutter build appbundle --release
   # -> build/app/outputs/bundle/release/app-release.aab
   ```
4. In Play Console: create the app, complete **Data safety** (all "no", see
   `store/data-safety-and-privacy.md`), content rating, target audience, and the
   store listing (`store/listing.md` + feature graphic + screenshots), then
   upload the `.aab` to a testing track and roll out.
5. Recommended: keep **Play App Signing** enabled (Google holds the app signing
   key; your keystore is only the upload key).

Automating uploads later: `fastlane/metadata/android/en-US/` already holds the
listing text for `fastlane supply`.

## 4. Apple App Store (iOS) and macOS

Requires a Mac with Xcode.

1. Open `ios/Runner.xcworkspace` in Xcode. Select the Runner target → Signing &
   Capabilities → set your **Team** (bundle id `com.mindfulsoftware.doubleDecision`).
2. **Add the privacy manifest to the target:** drag
   `ios/Runner/PrivacyInfo.xcprivacy` into the Runner group in Xcode and tick
   the **Runner** target membership. (Do the same for
   `macos/Runner/PrivacyInfo.xcprivacy` in the macOS project.)
3. Archive and upload:
   ```bash
   flutter build ipa --release      # then open build/ios/archive in Xcode/Transporter
   flutter build macos --release    # then notarize + upload the .app / .pkg
   ```
4. In App Store Connect: create the app record, fill **App Privacy** ("Data Not
   Collected"), the listing (`store/listing.md`), screenshots for each required
   device size, age rating (4+), and submit for review.
5. Consider setting `ITSAppUsesNonExemptEncryption = NO` in `ios/Runner/Info.plist`
   to skip the export-compliance question (the app uses no non-exempt crypto).

## 5. Microsoft Store (Windows)

1. Reserve the app name in **Partner Center** and copy the **Package/Identity
   Name** and **Publisher** it gives you.
2. Put those values into `pubspec.yaml` under `msix_config` (`identity_name`,
   `publisher` — add `publisher: CN=...` from Partner Center).
3. Build the Store package:
   ```bash
   flutter build windows --release
   dart run msix:create --store        # -> build/windows/x64/runner/Release/*.msix
   ```
4. Upload the `.msix` in Partner Center, complete the listing and age rating,
   and submit. (For sideloading/testing outside the Store, use
   `dart run msix:create` to get a test-signed package.)

## 6. Snap Store (Linux)

`snap/snapcraft.yaml` and the AppStream metadata in `linux/packaging/` are ready.

```bash
snapcraft            # build the .snap (uses the flutter extension)
snapcraft login
snapcraft register double-decision   # once, if the name is available
snapcraft upload --release=stable double-decision_1.0.0_amd64.snap
```

Flathub is also possible using the same `.desktop` and `.metainfo.xml`; submit a
manifest to the Flathub repo.

## 7. Web / PWA

`flutter build web --release` produces an installable PWA (`web/manifest.json`
is configured). Host `build/web` on any static host (GitHub Pages, Netlify,
etc.). Not an "app store", but it is the no-install way to use the app.

---

## 8. Automated builds (CI)

Pushing a tag builds every platform and drafts a GitHub Release with the
artifacts attached:

```bash
git tag v1.0.0
git push origin v1.0.0
```

See `.github/workflows/release.yml`. To have CI produce a **signed** Android
build, add these repository secrets (Settings → Secrets → Actions):

| Secret | Value |
| ------ | ----- |
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` |
| `ANDROID_STORE_PASSWORD`  | keystore password |
| `ANDROID_KEY_PASSWORD`    | key password |
| `ANDROID_KEY_ALIAS`       | `upload` |

Apple and Microsoft store uploads still run from your machine / consoles because
they need your certificates and account sign-in; the CI macOS/iOS artifacts are
unsigned and meant for inspection.

---

## Compliance reminders

- Keep the medical framing accurate everywhere: describe the **study**, never
  claim the **app** treats or prevents disease. The "not a medical device /
  independent reimplementation" disclaimer is in the listing copy and the app's
  About screen — keep it in.
- Do not add the ACTIVE investigators' or BrainHQ / Posit Science's names,
  logos, or trademarks to store assets.
