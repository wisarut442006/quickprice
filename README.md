# ตาชั่งคิดเงิน: Market Scale & Quick Price Calculator

This is an offline calculator for market merchants. It works out the price from a weight, keeps a multi-item bill and calculates change.
It's built with Flutter for Android, targets API 36 and builds as an App Bundle (.aab).

## Features

| Feature | Where |
|---|---|
| Live total (weight × price per kg), with no "=" key | `lib/ui/widgets/result_display.dart`, `lib/logic/price_calculator.dart` |
| Weight units: กก. / กรัม / ขีด (1 ขีด = 100 g). Switching units converts the weight already typed | `lib/models/weight_unit.dart` |
| Buy by amount mode ("ตามงบ"): amount ÷ price = weight. A price of 0 is blocked so it can't divide by zero | `PriceCalculator.weightForBudget` |
| Built-in numpad (the phone keyboard never opens), +N preset keys, haptics. Long-press ⌫ or C to clear | `lib/ui/widgets/numpad.dart` |
| Quick preset goods (สินค้าด่วน): tap to use, long-press to edit or delete, "+ เพิ่ม" to add | `lib/ui/widgets/preset_bar.dart`, `preset_editor_dialog.dart` |
| Bill (เพิ่มลงบิล): stacks items, shows the grand total, swipe to delete, kept on the device if the app closes | `lib/ui/widgets/cart_sheet.dart` |
| Change (รับเงิน): 20/50/100/500/1000 cash buttons that add up, an "พอดี" button, and the change due in a bold amber card | `lib/ui/widgets/payment_sheet.dart` |
| About & Privacy Policy dialog, plus "ล้างข้อมูลทั้งหมด" to erase all data | `lib/ui/widgets/about_privacy_dialog.dart` |

## Project structure

```
lib/
  main.dart                     entry: loads local data, locks portrait
  app.dart                      MaterialApp, Thai locale, text-scale clamp
  core/
    constants/app_info.dart     name, version, policy date
    theme/                      colors (#10B981 / #F59E0B / #F8FAFC / #0F172A), theme
    utils/                      formatters (satang→baht), haptics, decimal input formatter
  models/                       WeightUnit, PresetItem, CartItem (with JSON that never throws)
  logic/                        pure code with no Flutter: NumericInput, PriceCalculator, Formula
  data/local_store.dart         shared_preferences storage (offline only)
  state/calculator_controller.dart  a ChangeNotifier that holds all screen state
  ui/screens/calculator_screen.dart  layout: about 35% display / presets / about 50% numpad
  ui/widgets/                   display, numpad, preset bar, bill, payment, dialogs
test/                           unit, controller and widget tests
android/                        Gradle (Kotlin DSL), manifest, R8 rules, signing template
scripts/build_release.{ps1,sh}  analyze → test → signed, obfuscated .aab
```

Design notes:
- **Money is stored as whole satang (`int`).** Totals are rounded half-up to 2 decimals once per line, so adding lines up never picks up floating-point error.
- **Number input is a string buffer.** It can never hold a minus sign, a second decimal point, too many decimals or more than 6 digits before the decimal point.
- **No state-management package.** The app uses a `ChangeNotifier` with `ListenableBuilder`. Its only runtime dependency is `shared_preferences`.

## First-time setup

You need Flutter 3.32 or newer (stable). Recent versions also cover Play's 16 KB page-size requirement.

```powershell
# 1. Generate the platform files that aren't in this repo (launcher icons, styles,
#    Gradle wrapper scripts). Files that already exist are NOT overwritten.
flutter create --platforms=android --org com.marketscale --project-name quickprice .

# 2. Fetch packages and run the checks
flutter pub get
flutter analyze
flutter test

# 3. Run on a device
flutter run
```

> If `flutter create` adds a `test/widget_test.dart` counter test, it means the file was missing. Restore the one from this repo.

## Release build (Google Play)

1. **App ID.** It's `th.ac.up.cpe.quickprice` (`namespace` and `applicationId` in `android/app/build.gradle.kts`, Kotlin package folder `android/app/src/main/kotlin/th/ac/up/cpe/quickprice`). You can't change the ID after the first upload.
2. **Create an upload key** (once), then copy `android/key.properties.example` to `android/key.properties` and fill it in:
   ```powershell
   keytool -genkey -v -keystore $env:USERPROFILE\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. **Bump the version** in `pubspec.yaml` (`1.0.1+2`, where the `+N` build number must go up for every upload) and in `AppInfo.version`.
4. **Build:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/build_release.ps1
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`. Keep `build/symbols/` so you can de-obfuscate crash reports.

## Play Console checklist

- [x] App icon: a scale with a ฿ coin. `scripts/generate_icon.ps1` draws the source images into `assets/icon/`, and `dart run flutter_launcher_icons` generates the Android icons (normal, adaptive and Android 13+ monochrome). For the Play Console listing, upload `assets/icon/play_store_512.png`.
- [ ] Privacy policy URL: host the text from the in-app dialog on a public page (GitHub Pages works) and enter the URL in **App content → Privacy policy**.
- [ ] Data safety form: **No data collected, no data shared.** The release build requests no permissions and has no INTERNET permission.
- [ ] Content rating questionnaire (utility app, no user-generated content).
- [ ] Target audience: adults or general audience, and not designed for children.
- [ ] Store listing: screenshots (phone), short description and full description in Thai and English.
- [ ] Enroll in Play App Signing (the default for new apps). Your `key.properties` key is the **upload** key.

## Edge cases covered

| Case | Handling |
|---|---|
| Divide by zero | Buy-by-amount mode returns `null` and asks for a price when the price is 0. Unit conversions only use fixed, non-zero factors. |
| Negative numbers | The numpad can't type a minus sign. Calculations treat a value ≤ 0, NaN or ∞ as 0. Preset validation rejects a price ≤ 0. |
| Long decimals | Input is capped per unit (kg 3, g 1, ขีด 2, baht 2). Totals are rounded half-up to 2 decimals using satang. Results shrink to fit the screen. |
| Very large values | At most 6 digits before the decimal point. +N and cash buttons can't overflow. |
| Corrupt storage | Bad JSON entries are skipped and the app still starts. |
| Large system font | Text scaling is capped at 1.3×. Keys and results scale down to fit. Short screens scroll instead of overflowing. |
