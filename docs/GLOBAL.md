# C.O CALCULATOR — Global Availability

## What already works everywhere

- **Offline:** the APK/AAB has no `INTERNET` permission and does not use Google Play
  Services, ads, analytics or a login.
- **No region lock:** nothing in the code restricts a country, carrier or timezone.
- **Universal device support:** the AAB has no native libraries, so there is no ABI
  restriction. `minSdk 23` covers Android 6.0 and newer.
- **Responsive:** phone portrait, phone landscape, tablet and 1920 × 1200 landscape are
  supported.
- **Number formats:** decimal comma and decimal dot are both available.
- **Language:** the calculator UI is English; the Settings menu follows the device
  language by default (Indonesian for `id`/`in`, English otherwise) and can be switched
  manually.

## Make the Play Store listing available worldwide

These steps must be done by the Play Console account owner; they are not code changes.

1. Play Console → **Release → Countries/regions**.
2. Select **all countries/regions** where Google Play is available (or the intended
   markets).
3. Add an **English (United States)** store listing as the global default, plus an
   **Indonesian** listing for Indonesia.
4. Complete **Data safety** as:
   - no data collected
   - no data shared
   - no internet permission required
5. Complete **Content rating**, **Ads = No**, **Target audience**, and the export
   compliance declaration.
6. Add the privacy policy URL: https://chandraokta.github.io/C.O-CALCULATOR/privacy.html. The app stores settings and history locally only.
7. Upload the signed AAB and roll out.

## Language limits

- Fully supported interface language: **English**.
- Settings menu: **Indonesian / English**, default follows the system.
- The app is not an RTL layout and does not yet have Arabic, Japanese, Chinese or other
  translations. Users in those regions can still use the English interface.

## Distribution routes

| Route | Best for |
|---|---|
| Google Play | worldwide discoverability and updates |
| GitHub Releases | direct APK/AAB, open-source users |
| F-Droid / IzzyOnDroid | open-source Android users |
| APKPure/APKMirror | optional; lower trust than Play |

## Test matrix before worldwide rollout

- [ ] `en-US` device: Settings opens in English
- [ ] `id-ID` device: Settings opens in Indonesian
- [ ] decimal dot and decimal comma
- [ ] airplane mode / no SIM / no internet
- [ ] Android 8, 10, 12, 14 and 15
- [ ] small phone 480 × 800, 1080 × 2400, tablet 1600 × 2560
- [ ] portrait and landscape rotation
- [ ] fresh install and upgrade

