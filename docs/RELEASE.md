# C.O CALCULATOR — Release Guide

## Important: APK vs AAB

- **APK** is for installing on a phone.
- **AAB** is only for uploading to Google Play Console. Android cannot install an `.aab` file.

## Current release artifacts

| File | Purpose |
|---|---|
| `C.O-CALCULATOR-2.7.aab` | Signed Android App Bundle for Google Play |
| `C.O-CALCULATOR.apk` | Universal APK generated from the AAB (for direct install/testing) |
| `release/cocalculator-upload.jks` | Upload keystore — **private, never commit** |
| `release/KEYSTORE-PASSWORD.txt` | Keystore password — **private, never commit** |

Version: `2.7` (`versionCode 18`), package `com.cokalku.sc100`, minSdk 23, targetSdk 35.

## Back up the signing key first

The upload key is required for every future update of the Play Store listing. Back up both
files **outside this repository** (encrypted drive/password manager):

- `release/cocalculator-upload.jks`
- `release/KEYSTORE-PASSWORD.txt`

If both are lost, the app cannot be updated under the same Play listing. Do not email or
paste the password into a public issue.

## Build the AAB again

```powershell
pwsh -NoProfile -File app\build-aab.ps1
```

Outputs:

- `C.O-CALCULATOR-2.7.aab`
- `app/build/proto.apk`, module files and temporary build output

The script uses `release/cocalculator-upload.jks` and signs with SHA-256. `release/` and
`*.aab` are excluded by `.gitignore`.

The APK build also uses the same upload key:

```powershell
pwsh -NoProfile -File app\build.ps1
```

## Upload to Google Play

1. Create the app in Play Console:
   - App name: **C.O CALCULATOR**
   - Default language: English or Indonesian
   - App/Game: App
   - Free
2. Upload **`C.O-CALCULATOR-2.7.aab`** under **Production → Create new release**.
3. Enable **Play App Signing**. Google keeps the app-signing key; the local
   `cocalculator-upload.jks` is the upload key.
4. Complete:
   - Store listing: icon 512×512, feature graphic 1024×500, screenshots (phone and tablet),
     short description, full description.
   - Privacy policy URL: https://chandraokta.github.io/C.O-CALCULATOR/privacy.html
   - Data safety: **no data collected, no data shared** (the app has no INTERNET permission).
   - Content rating: Everyone.
   - Ads: No ads.
   - Target audience and news/financial declarations as applicable.
5. If the developer account is a new personal account, complete the closed-testing
   requirement shown in Play Console before production. Requirements can change, so follow
   the current Console checklist.
6. Roll out to production after review.

## Signature change

The v2.5 and later releases use a new upload key. A device with an older APK signed by the old local
key must uninstall it before installing the new universal APK:

```powershell
adb uninstall com.cokalku.sc100
adb install C.O-CALCULATOR.apk
```

Play Store installs are unaffected because Play App Signing handles the signing key.

## Worldwide availability\n\nSee [GLOBAL.md](GLOBAL.md). In Play Console select **all countries/regions**, add English as the\nglobal listing language and Indonesian as an additional listing. The app is offline and has no\n`INTERNET` permission, so it works without Google Play Services or a regional network.\n\n## Pre-release checklist

- [ ] Test on at least three physical phones and one tablet
- [ ] Test Android 8, 10, 12, 14 and 15 if possible
- [ ] Test vibration on a real device
- [ ] Test portrait, landscape, split-screen and rotation
- [ ] Test decimal comma and dot
- [ ] Test fractions, grouping, history, converter and radix
- [ ] Check TalkBack/accessibility
- [ ] Back up the keystore and password
- [ ] Add privacy policy and support contact
- [ ] Upload AAB, screenshots, icon, feature graphic and descriptions






