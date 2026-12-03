# PocketPantry

GIN528 Mobile Programming – Final Exam Part 1 (take-home), Fall 2026/2027.

- **Name:** Lea Saleh
- **Student ID:** 202400343

PocketPantry lets you record the food you have at home and shows what expires soon, so you use it in time.

## My rules (from my student ID 202400343)

| Rule | How I got it from my ID | My value |
|---|---|---|
| A. Soon threshold | The last digit is **3**. In the table, "3 or 8" → 5 days | **5 days** |
| B. Sort order | The second-to-last digit is **4**, which is even → By expiry date | **By expiry date**: fewest days left first; items with the same days left in A–Z name order |
| C. Extra field | 2+0+2+4+0+0+3+4+3 = **18**; 18 ÷ 3 = 6 remainder **0** → Price | **Price**: a number ≥ 0, shown with two decimals and the currency, e.g. `3.50 USD` |

So the status rule is: `daysLeft < 0` → **Expired** (red), `0 ≤ daysLeft ≤ 5` → **Soon** (orange), `daysLeft > 5` → **OK** (green).

The rules are defined once in [`lib/rules.dart`](lib/rules.dart) and used everywhere in the app and the tests.

## Framework: Flutter

I chose **Flutter** (Dart) because:
- one code base runs on Android and iOS, and it builds an Android APK directly;
- the Material widgets give everything the app needs (forms with validators, date picker, dialogs, lists) without extra libraries;
- `flutter test` runs unit and widget tests without an emulator.

Packages used: `shared_preferences` (save the items on the phone) and `http` (barcode lookup).

## Project structure

```
lib/
  main.dart               app entry point (MaterialApp)
  item.dart               PantryItem model + JSON conversion
  rules.dart              my rules: status, days text, sort, price format, validation
  storage.dart            save/load items with shared_preferences
  api.dart                Open Food Facts barcode lookup
  status_label.dart       coloured Expired / Soon / OK label
  screens/
    list_screen.dart      sorted list, count in title, empty message, Add button
    form_screen.dart      add / edit form, date picker, Look up button
    detail_screen.dart    all fields, Edit, Delete with confirmation dialog
test/
  rules_test.dart         status rule (-1, 0, 5, 6) and sort rule (with tie-break)
  widget_test.dart        empty list + saved items are loaded
```

## Features

1. **Status rule** – `daysLeft` = expiry date minus today in calendar days → Expired / Soon / OK.
2. **List screen** – name, coloured status label, days text ("in 3 days", "today", "2 days ago") and price. Sorted by expiry date (ties A–Z). Title `PocketPantry (n)`. Empty list shows *Your pantry is empty*. The **Add** button opens the form.
3. **Add / Edit form** – name required (max 40 characters); expiry date from a date picker and not in the past when adding; price must be a number ≥ 0. Each invalid field shows its message and nothing is saved until the form is valid.
4. **Barcode lookup** – optional barcode + **Look up** button calling `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name`. A progress indicator is shown and the button is disabled while waiting. Shows *Product not found* or *No connection, try again*. Test barcode: `3017624010701`.
5. **Detail screen** – all fields, **Edit** and **Delete**. Delete opens *Delete &lt;name&gt;?* with Cancel and Delete.
6. **Persistence** – items are stored with `shared_preferences` and are still there after restarting the app.
7. **Automated tests** – see below.

## How to run the app

Requirements: Flutter SDK (stable) and an Android emulator or phone.

```bash
git clone <this repository>
cd pocket_pantry
flutter create . --platforms android --project-name pocket_pantry   # only if the android/ folder is incomplete
flutter pub get
flutter run
```

Build the APK:

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

## How to run the tests

```bash
flutter test
```

Tests in `test/rules_test.dart`:
- status for −1 (Expired), 0 (Soon), 5 = my threshold (Soon), 6 = threshold + 1 (OK);
- `daysLeft` counts calendar days;
- sort by fewest days left, and the A–Z tie-break for the same days left;
- days text, price format, price and name validation.

Tests in `test/widget_test.dart`: the empty list message and title count, and saved items being loaded with their labels.

## Screenshots

| List | Add / Edit form | Detail | Delete dialog |
|---|---|---|---|
| ![List](screenshots/list.jpg) | ![Form](screenshots/form.jpg) | ![Detail](screenshots/detail.jpg) | ![Delete](screenshots/delete.jpg) |

## Links

- Screen recording: https://drive.google.com/file/d/1rqpX6mnR-uJ8dG0FueNiS2GVugVvxVI3/view?usp=sharing
- APK: https://drive.google.com/file/d/1Yyb2qnlxg0ushjEvOGAUas1t5Ggb3gTu/view?usp=sharing

## One thing I would improve

Add **expiry reminders**: a local notification the morning an item becomes *Soon*, so the user does not have to open the app to see what to eat first. I would also add a camera barcode scanner instead of typing the barcode.

Last checked: 3 December 2026