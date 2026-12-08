# <img src="assets/icon/app_icon.png" alt="" width="40" align="absmiddle"> TravelBalance (Built with AI)

**Split shared travel expenses — without paperwork or arguments.**

[🇩🇪 Deutsche Version: README.de.md](README.de.md)

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/Android-Target%3A%20Android%20%26%20iOS-3DDC84?logo=android&logoColor=white)

TravelBalance splits the cost of a trip among everyone travelling together. Record who paid and who benefited; the app calculates who owes whom and how much.

> 📖 For technical details about the code, see the **[code documentation](docs/DOKUMENTATION.md)**.

---

## Contents

1. [What can TravelBalance do?](#what-can-travelbalance-do)
2. [An example](#an-example)
3. [Back up data: JSON export and import](#back-up-data-json-export-and-import)
4. [Built with Flutter](#built-with-flutter)
5. [Set up a development environment](#set-up-a-development-environment)
6. [Run and build the app](#run-and-build-the-app)
7. [Project structure](#project-structure)
8. [Documentation](#documentation)

---

## What can TravelBalance do?

- 🗺️ **Create trips** — add a name, date range, and any number of travellers.
- 💶 **Record expenses** — enter a date, amount, category, and note. Multiple people can pay different amounts for the same expense.
- ⚖️ **Split expenses flexibly** — divide an expense equally among everyone or selected people, or enter custom amounts. The app immediately shows how much has been allocated and what remains.
- 💱 **Foreign currencies** — exchange rates are fetched automatically, and amounts are also converted to **euros**.
- 🏷️ **Categories** — accommodation, food and drinks, transport, activities, shopping, tolls, and other. Add custom categories for each trip.
- 📊 **Statistics** — see total expenses and amounts paid by person and category; filter by date range.
- 🤝 **Balances** — see **who should pay whom and how much** to settle up. Record payments already made as settlement entries.
- 📄 **Share a PDF** — share balances, statistics, and the expense list from the system share menu.
- 💾 **Automatic JSON backups** — see [below](#back-up-data-json-export-and-import).
- 🌐 **Four app languages** — use the device language by default or choose German, English, French, or Spanish in Settings.

---

## An example

Anna, Ben, and Clara are travelling together:

| Who pays? | What? | Amount |
|-----------|-------|-------:|
| Anna | Hotel | €300.00 |
| Ben | Dinner | €90.00 |
| Clara | Tolls | €60.00 |

The total is €450, so each person owes €150. TravelBalance calculates:

- **Clara pays Anna** €90.00
- **Ben pays Anna** €60.00

Everyone is settled with just two transfers.

---

## Back up data: JSON export and import

Your data belongs to you. TravelBalance stores a readable **JSON file** in a folder you choose.

**Export**

- Choose a backup folder once in **Settings**.
- Whenever a trip, expense, or settlement entry is saved or deleted, the app updates `travelbalance_export.json`.
- Before replacing the file, the previous version is saved as a dated copy (for example, `travelbalance_export_2026_10_06.json`). Up to **5 backups** are kept; the oldest is removed automatically.
- Use **Settings → Export now** to create a backup at any time.
- The app warns you if the backup folder is deleted or becomes unavailable.

**Import**

- Choose **Settings → Import JSON** and select a backup file.
- ⚠️ Import **replaces all existing trips** with the contents of the file. Export first if you want to keep the current data.

Use this to back up your data, move it to a new phone, or process it with other tools.

---

## Built with Flutter

The app is written in **[Flutter](https://flutter.dev)** using **[Dart](https://dart.dev)**. A single codebase builds the app for **Android and iOS**.

| Area | Technology |
|------|------------|
| Framework | [Flutter](https://flutter.dev) / [Dart](https://dart.dev) |
| State management | [provider](https://pub.dev/packages/provider) |
| Local storage | [shared_preferences](https://pub.dev/packages/shared_preferences) and JSON files |
| Exchange rates | [Frankfurter API](https://api.frankfurter.app) (free, no key required) |
| PDF export | [pdf](https://pub.dev/packages/pdf), [printing](https://pub.dev/packages/printing), [share_plus](https://pub.dev/packages/share_plus) |
| Backup folder (Android) | [saf_util](https://pub.dev/packages/saf_util), [saf_stream](https://pub.dev/packages/saf_stream) |

> ℹ️ **iOS note:** Folder selection currently uses Android's *Storage Access Framework (SAF)*. Android is the currently supported primary workflow; folder selection still needs adaptation for iOS.

---

## Set up a development environment

To run or develop the app, install the following tools.

### 1. Install Git

Download Git from <https://git-scm.com/downloads>.

### 2. Install the Flutter SDK

The official guide covers Windows, macOS, and Linux:

👉 **<https://docs.flutter.dev/get-started/install>**

The Flutter SDK includes Dart. This project requires a stable Flutter release with **Dart 3.13.4 or newer** (see `pubspec.yaml`).

Check the installation in a terminal:

```bash
flutter --version
flutter doctor
```

`flutter doctor` reports anything else you need, such as Android licences or Xcode.

### 3. Choose an editor or IDE

| Editor | Link | Additional setup |
|--------|------|------------------|
| **Visual Studio Code** | <https://code.visualstudio.com> | Install the [Flutter extension](https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter); it also installs the Dart extension. |
| **Android Studio** | <https://developer.android.com/studio> | Install the *Flutter* and *Dart* plugins. |

Editor setup guide: <https://docs.flutter.dev/get-started/editor>

### 4. Set up the Android SDK

1. Install **Android Studio** (<https://developer.android.com/studio>), which includes the Android SDK.
2. In Android Studio, open *Settings → Languages & Frameworks → Android SDK → SDK Tools* and install **Android SDK Command-line Tools**.
3. The Gradle build requires **JDK 17**. Android Studio's bundled JDK is sufficient; alternatively, install [Eclipse Temurin](https://adoptium.net).
4. On Windows, set `JAVA_HOME` to the Android Studio JBR or your JDK directory, then add `%JAVA_HOME%\bin` to `Path`. If Windows blocks Android SDK tools, allow them in Windows Security or Smart App Control.
5. Configure the SDK path:

   ```bash
   flutter config --android-sdk path\to\Android-SDK
   ```

6. Accept the Android licences:

   ```bash
   flutter doctor --android-licenses
   ```

Official guide: <https://docs.flutter.dev/platform-integration/android/setup>

### 5. Set up iOS (Mac only)

1. Install **Xcode** from the Mac App Store: <https://developer.apple.com/xcode/>
2. Install **CocoaPods**: <https://guides.cocoapods.org/using/getting-started.html>
3. Open Xcode once and accept its licence.

Official guide: <https://docs.flutter.dev/platform-integration/ios/setup>

### 6. Prepare a device

- **Android phone:** enable Developer options and USB debugging, then connect it by USB.
- **Emulator:** create one in Android Studio's *Device Manager* (<https://developer.android.com/studio/run/managing-avds>).
- **iOS Simulator:** install it with Xcode.

---

## Run and build the app

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/travelbalance.git
cd travelbalance

# 2. Fetch dependencies
flutter pub get

# 3. List available devices
flutter devices

# 4. Run the app in debug mode
flutter run
```

> 💡 In **VS Code**, you can also press `F5` and select a target device.

**Android release build (APK):**

>💡 **Keystore-Setup**
 Before installing the app on a device for the first time, a shared keystore must be created for GitHub and all development machines. This ensures that the app is always signed with the same key. Otherwise, there is a risk that the APK cannot be installed as an update over existing release builds.
**Guide:** [Keystore Setup](docs/Keystore-Setup.en.md)

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

**iOS release build (Mac only):**

```bash
flutter build ios --release
```

> ⚠️ **Notes**
> - `android/local.properties` contains machine-specific SDK paths. Flutter generates it automatically; it should not be committed.
> - The release build currently uses the debug signing key. For distribution (for example, through Google Play), configure your own signing key: <https://docs.flutter.dev/deployment/android>

More Flutter basics: <https://docs.flutter.dev/get-started/codelab>

---

## Project structure

```text
lib/
├── main.dart                 # Entry point, theme, localization
├── l10n/                     # JSON-backed app localizations
├── models/                   # Data models (trip, person, expense, ...)
├── providers/                # State management (AppProvider)
├── services/                 # Storage, exchange rates, PDF, logging
├── utils/                    # Calculations and formatting
├── screens/                  # App screens
└── widgets/                  # Reusable components (navigation drawer, ...)
assets/
└── locales/                  # German, English, French, and Spanish JSON files
```

See the **[code documentation](docs/DOKUMENTATION.md)** for a description of the source files and architecture.

---

## Documentation

| Page | Contents |
|------|----------|
| [docs/DOKUMENTATION.md](docs/DOKUMENTATION.md) | Detailed code documentation: data models, calculations, export format, screens, architecture, and dependencies |

---
