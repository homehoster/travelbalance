# TravelBalance — Code Documentation

> Split travel expenses with ease · Flutter app

[🇩🇪 Deutsche Dokumentation](DOKUMENTATION.de.md) · [Back to the README](../README.md)

---

## Contents

1. [Project structure](#1-project-structure)
2. [main.dart and localization](#2-maindart-and-localization)
3. [models/models.dart](#3-modelsmodelsdart)
4. [providers/app_provider.dart](#4-providersapp_providerdart)
5. [services/storage_service.dart](#5-servicesstorage_servicedart)
6. [services/currency_service.dart](#6-servicescurrency_servicedart)
7. [services/pdf_export_service.dart](#7-servicespdf_export_servicedart)
8. [services/log.dart](#8-serviceslogdart)
9. [services/formatjson.dart](#9-servicesformatjsondart)
10. [utils/calculations.dart](#10-utilscalculationsdart)
11. [utils/messenger.dart](#11-utilsmessengerdart)
12. [screens/home_screen.dart](#12-screenshome_screendart)
13. [screens/add_edit_event_screen.dart](#13-screensadd_edit_event_screendart)
14. [screens/add_edit_expense_screen.dart](#14-screensadd_edit_expense_screendart)
15. [screens/event_detail_screen.dart](#15-screensevent_detail_screendart)
16. [screens/settings_screen.dart](#16-screenssettings_screendart)
17. [widgets/app_drawer.dart](#17-widgetsapp_drawerdart)
18. [widgets/event_menu_button.dart](#18-widgetsevent_menu_buttondart)
19. [Data flow and architecture](#19-data-flow-and-architecture)
20. [JSON export format](#20-json-export-format)
21. [pubspec.yaml dependencies](#21-pubspecyaml-dependencies)
22. [Android build configuration](#22-android-build-configuration)

---

## 1. Project structure

```text
lib/
├── main.dart                          # App entry point, theme, localization
├── l10n/
│   └── app_localizations.dart         # JSON-backed translations and language options
├── models/
│   └── models.dart                    # Person, Expense, TravelEvent, and related models
├── providers/
│   └── app_provider.dart              # Central state management (ChangeNotifier)
├── services/
│   ├── storage_service.dart           # SAF JSON export and backup rotation
│   ├── currency_service.dart          # Exchange rates via Frankfurter API
│   ├── pdf_export_service.dart        # Localized PDF reports
│   ├── log.dart                       # Rotating file logger
│   └── formatjson.dart                # Pretty-print JSON
├── utils/
│   ├── calculations.dart              # Balances, settlements, number formatting
│   └── messenger.dart                 # Global ScaffoldMessenger key
├── screens/
│   ├── home_screen.dart               # Trip list
│   ├── add_edit_event_screen.dart     # Create or edit a trip
│   ├── add_edit_expense_screen.dart   # Create or edit an expense
│   ├── event_detail_screen.dart       # Expenses, statistics, and balances
│   └── settings_screen.dart           # Storage, backup, appearance, language, diagnostics
└── widgets/
    ├── app_drawer.dart                # Navigation drawer
    └── event_menu_button.dart         # Trip actions menu

assets/
├── icon/
└── locales/
    ├── de.json
    ├── en.json
    ├── fr.json
    └── es.json
```

---

## 2. main.dart and localization

**Purpose:** Initializes Flutter, date symbols, and the app provider, then creates the widget tree.

### `main()`

- Calls `WidgetsFlutterBinding.ensureInitialized()`.
- Initializes date symbols for German, English, French, and Spanish.
- Creates `AppProvider` and loads saved data and preferences.
- Starts the app with `ChangeNotifierProvider.value`.

### `TravelBalanceApp`

Configures `MaterialApp` with:

| Setting | Value |
|---------|-------|
| App translations | `AppLocalizations.delegate`, which loads `assets/locales/{language}.json` |
| Material and widget translations | `GlobalMaterialLocalizations.delegates` |
| Supported locales | German (`de_DE`), English (`en_US`), French (`fr_FR`), Spanish (`es_ES`) |
| Default language selection | `AppLanguage.system`; a null `MaterialApp.locale` lets Flutter follow the device language |
| Unsupported system locale | Flutter falls back to the first supported locale, German |
| Theme | Material 3, seed colour `#1565C0`, secondary colour `#F59E0B` |
| `scaffoldMessengerKey` | `messengerKey` from `utils/messenger.dart` |
| Home screen | `HomeScreen` |

### `AppLanguage`

The persisted language preference is one of `system`, `german`, `english`, `french`, or `spanish`. Each explicit option resolves to a locale; `system` resolves to `null` so the operating system determines the locale.

### `AppLocalizations`

Loads the locale JSON file using Flutter's asset bundle. The German source phrases are translation keys; missing entries fall back to the source phrase. `BuildContext.tr()` performs lookups and substitutes `{placeholder}` values. The supported JSON files share the same set of keys.

---

## 3. models/models.dart

**Purpose:** Defines the app's data classes. Models implement `fromJson` and `toJson` for local persistence and backups. IDs are UUIDs generated with the `uuid` package.

### `Person`

A traveller in a trip.

| Field | Type | Description |
|-------|------|-------------|
| `id` | `String` | Generated UUID; remains unchanged when the person is renamed |
| `name` | `String` | Display name |

Equality and `hashCode` are based on `id`.

### `PayerEntry`

A payer within an expense; an expense can have multiple payers.

| Field | Type | Description |
|-------|------|-------------|
| `personId` | `String` | Reference to `Person.id` |
| `amount` | `double` | Amount in the expense's original currency |

### `BeneficiaryEntry`

A person who benefits from an expense.

| Field | Type | Description |
|-------|------|-------------|
| `personId` | `String` | Reference to `Person.id` |
| `amount` | `double` | Allocated share in EUR |

### `ManualSettlement`

A manually recorded settlement, such as a cash payment between travellers.

| Field | Type | Description |
|-------|------|-------------|
| `id` | `String` | UUID |
| `fromPersonId` | `String` | Person who paid |
| `toPersonId` | `String` | Person who received the payment |
| `date` | `DateTime` | Settlement date |
| `amount` | `double` | Amount in EUR |

### `Expense`

One expense belonging to a trip.

| Field | Type | Description |
|-------|------|-------------|
| `id` | `String` | UUID |
| `date` | `DateTime` | Expense date |
| `description` | `String` | Short description; may be empty |
| `payers` | `List<PayerEntry>` | Who paid and how much |
| `currency` | `String` | Original currency, for example `USD` |
| `exchangeRateToEur` | `double` | EUR value of one unit of the original currency |
| `category` | `String` | Category name |
| `note` | `String` | Free-text note |
| `beneficiaries` | `List<BeneficiaryEntry>` | Beneficiary shares in EUR |
| `isEqualSplit` | `bool` | `true` for an equal split, `false` for manual amounts |

| Getter | Description |
|--------|-------------|
| `totalOriginal` | Sum of all payer amounts in the original currency |
| `totalEur` | `totalOriginal × exchangeRateToEur` |
| `totalBeneficiariesEur` | Sum of all beneficiary shares in EUR |

Categories are stored as text rather than IDs. Renaming or deleting a custom category updates affected expenses when the trip is saved.

### `TravelEvent`

A trip and its associated data.

| Field | Type | Description |
|-------|------|-------------|
| `id` | `String` | UUID |
| `name` | `String` | Trip name |
| `startDate`, `endDate` | `DateTime` | Trip date range |
| `participants` | `List<Person>` | Travellers |
| `expenses` | `List<Expense>` | Expenses |
| `customCategories` | `List<String>` | Trip-specific categories |
| `manualSettlements` | `List<ManualSettlement>` | Recorded settlements |

`defaultCategories` contains Accommodation, Food & drinks, Transport, Activities, Shopping, Tolls, and Other (stored in German as canonical values). `allCategories` combines these with custom categories without duplicates. Standard category names are translated for display; saved values remain stable.

---

## 4. providers/app_provider.dart

**Purpose:** Central state management. Holds trips in memory, persists changes, and notifies the UI through `ChangeNotifier`. It also observes app lifecycle events and rechecks the backup folder when the app resumes.

### `EventSortMode`

`dateAsc`, `dateDesc`, `nameAsc`, and `nameDesc` define trip-list sorting.

### `AppProvider`

| Field | Description |
|-------|-------------|
| `events` | In-memory list of trips |
| `exportDirectory` | Selected SAF `content://` folder URI |
| `exportError` | Most recent export error, used by the home-screen banner |
| `folderProblem` | Whether the selected folder was deleted or access was lost |
| `needsFolder` | `true` when no backup folder has been selected |
| `loading` | Data-loading state |
| `sortMode` | Current trip sort mode; defaults to `dateDesc` |
| `themeMode` | Light, dark, or system theme |
| `appLanguage` | System, German, English, French, or Spanish; defaults to system |

### Important methods

| Method | Description |
|--------|-------------|
| `loadData()` | Loads trips, folder, sorting, theme, language, and backup preferences from `SharedPreferences`. Discards legacy paths that are not SAF URIs. |
| `checkExportFolder()` | Calls `StorageService.ensureFolder()` and updates the folder error state. |
| `_persist({export})` | Stores all trips as JSON in `SharedPreferences`. When automatic export is enabled, also writes to the selected folder. |
| `exportNow()` | Forces an export; reports an error if no folder is selected or the export fails. |
| `setExportDirectory(dir)` | Stores the selected folder and clears its previous error state. |
| `chooseExportFolder()` | Opens the folder picker, saves the selection, and exports immediately when automatic export is enabled. |
| `addEvent` / `updateEvent` / `deleteEvent` | Manage trips and persist changes. |
| `addExpense` / `updateExpense` / `deleteExpense` | Manage expenses for a trip and persist changes. |
| `addManualSettlement` / `deleteManualSettlement` | Manage settlement entries and persist changes. |
| `addCategory` / `removeCategory` | Manage custom categories without automatically exporting the trip data. |
| `importFromJson(jsonStr)` | Imports a trip list or a settings document. A trip-list import replaces all existing trips. |
| `setSortMode(mode)` | Saves the sort mode. |
| `setThemeMode(mode)` | Saves the theme mode. |
| `setAppLanguage(language)` | Saves the language preference and notifies `MaterialApp` to rebuild in that language. |

Settings exports use `travelbalance_settings` JSON version 2 and include the app language. Version 1 settings files remain importable; their missing language preference is left unchanged.

---

## 5. services/storage_service.dart

**Purpose:** Writes the export JSON file into a user-selected folder and manages dated backups. Android folder access uses the **Storage Access Framework (SAF)** through `saf_util` and `saf_stream`, so no broad storage permission is required.

### `StorageFolderException`

Thrown when a folder URI is invalid, the folder was deleted, or access is unavailable. Its `message` can be shown to the user.

### Backup files

```text
travelbalance_export.json              # Current file, overwritten on export
travelbalance_export_2026_10_06.json   # Previous version saved as a backup
travelbalance_export_2026_10_06_1.json # Additional backup created the same day
```

The app's `backupCount` preference controls the number retained (1–50; default 5).

### Methods

| Method | Description |
|--------|-------------|
| `pickFolder()` | Opens the Android folder picker with persistent write permission and returns a `content://` URI, or `null` if cancelled. |
| `displayPath(uri)` | Returns a readable representation of the URI. |
| `ensureFolder(uri)` | Checks the URI, persisted permission, and folder availability; throws `StorageFolderException` when invalid. |
| `rotateAndSave(dirUri, jsonStr)` | Checks the folder, copies the previous export to a dated backup, removes backups beyond the configured limit, then writes formatted JSON. Errors are logged and rethrown. |
| `_newBackupName(existing)` | Generates an available dated filename, adding an index when necessary. |
| `_sortedBackupUris(dirUri)` | Finds backup URIs and sorts them oldest first. |

---

## 6. services/currency_service.dart

**Purpose:** Fetches current exchange rates from the free [Frankfurter API](https://api.frankfurter.app) and caches them for the current app session.

### `CurrencyService`

The supported currency list includes EUR, USD, GBP, CHF, JPY, CAD, AUD, SEK, NOK, DKK, CZK, PLN, HUF, TRY, RON, BGN, HRK, ISK, MXN, BRL, CNY, KRW, SGD, HKD, THB, INR, IDR, and ZAR.

| Method | Description |
|--------|-------------|
| `getRateToEur(currency)` | Returns the EUR value of one unit of the requested currency. EUR is always `1.0`. Uses the session cache first; the API timeout is 10 seconds. |
| `clearCache()` | Clears the session cache. |

API request:

```text
GET https://api.frankfurter.app/latest?from={CURRENCY}&to=EUR
```

The service requests the current rate, not the rate for the expense date. The rate can be edited in the expense form.

---

## 7. services/pdf_export_service.dart

**Purpose:** Generates a localized PDF trip report and opens the platform share sheet.

### `PdfExportService`

| Method | Description |
|--------|-------------|
| `shareEventPdf(ev, {from, to, locale})` | Builds the PDF and shares it through `Printing.sharePdf`. The active app locale is passed to the service. |
| `buildPdf(ev, {from, to, locale})` | Builds the report with balances, statistics, and expenses. |

The service loads the matching JSON localization file and formats dates and amounts using that locale. It attempts to load Roboto through `PdfGoogleFonts` to ensure the euro symbol renders. If loading fails, the standard PDF font is used and `€` is written as `EUR`.

| Page | Format | Contents |
|------|--------|----------|
| Balances | A4 portrait | Balance by person, suggested settlement payments, recorded settlement entries |
| Statistics | A4 portrait | Date range, total expenses, paid and allocated amounts per person, expenses by category; uses the statistics-tab date range |
| Expenses | A4 landscape | Date, category, description/note, payer, beneficiaries, EUR amount, original amount, and total |

Each page includes a localized footer with the creation date and page number.

---

## 8. services/log.dart

**Purpose:** Writes optional diagnostic logs to the app's private directory.

Log file: `<app directory>/logs/travelbalance.log`. At 5 MB, the current file is renamed to `travelbalance.log.1`; an existing `.1` is replaced, so log storage is capped at approximately 10 MB.

| Method | Description |
|--------|-------------|
| `log(message)` | Appends a timestamped line and also sends it to `debugPrint`. File-write errors are caught. |
| `logFiles()` | Returns existing, non-empty log files, newest first. |
| `share()` | Opens the share sheet for the log files; returns `false` when there are none. |

Logging is disabled by default and can be enabled in Settings.

---

## 9. services/formatjson.dart

**Purpose:** Makes JSON output readable.

`formatJson(jsonStr)` parses the input and returns it indented with two spaces. If the input is invalid JSON, the original string is returned unchanged.

---

## 10. utils/calculations.dart

**Purpose:** Calculates balances and suggested settlements, and formats amounts for the active locale.

### Number formatting

| Function | Example | Description |
|----------|---------|-------------|
| `fmtEur(double, locale)` | Locale-dependent amount followed by `€` | Formats a euro amount with two decimal places. |
| `fmtAmt(double, currency, locale)` | Locale-dependent amount followed by currency | Formats an amount in its original currency; EUR uses `fmtEur`. |

### `PersonBalance`

Contains `personId`, `personName`, `paid`, and `owed`. `net` is `paid − owed`: a positive value means the person should receive money; a negative value means they owe money.

### `Settlement`

One suggested payment: `fromPersonId/Name` is the payer, `toPersonId/Name` is the recipient, and `amount` is rounded to two decimal places in EUR.

### `calculateBalances(event, {from, to})`

Calculates a balance per participant, optionally restricted to a date range:

1. Initialize each participant with `paid = 0` and `owed = 0`.
2. For each expense in range, add `payer.amount × exchangeRateToEur` to the payer's `paid` value and each beneficiary share to `owed`.
3. For each settlement entry in range, add its amount to the payer's `paid` and the recipient's `owed`.

### `calculateSettlements(balances)`

Uses a greedy algorithm to reduce the number of transfers:

1. Sort creditors (`net > 0.005`) and debtors (`net < −0.005`) by amount, largest first.
2. Match the largest debtor with the largest creditor for the smaller of their remaining amounts.
3. Update remaining amounts and skip people who are settled.
4. Repeat until all balances are settled.

---

## 11. utils/messenger.dart

```dart
final messengerKey = GlobalKey<ScaffoldMessengerState>();
```

Global key used by `MaterialApp.scaffoldMessengerKey`. It allows `AppProvider` to show SnackBars (for example, export errors) without receiving a `BuildContext`.

---

## 12. screens/home_screen.dart

**Purpose:** Displays the trip list.

### `HomeScreen`

- Reads `AppProvider` and displays trips in the selected sort order.
- The app bar provides sort options (date ascending/descending and name A–Z/Z–A) and a button to create a trip.
- A `MaterialBanner` appears when export fails or no backup folder is selected.
- Shows a progress indicator while data is loading, an empty state when there are no trips, or a list of trip cards.
- Includes the app drawer and a floating action button to create a trip.

### `_EventCard`

Displays the trip name, localized date range, participant and expense counts, and the total amount in EUR. The three-dot menu provides edit and delete actions.

---

## 13. screens/add_edit_event_screen.dart

**Purpose:** Creates and edits trips.

`eventId` is optional; when present, the screen is in edit mode.

### Working copies

The edit screen works with copies of participants (keeping their IDs) and custom categories. Changes are applied only after saving, so cancelling does not modify the stored trip.

### Main behaviour

| Method or action | Description |
|------------------|-------------|
| `initState()` | Loads the trip and counts participant/category references in expenses and settlement entries. |
| `_pickStartDate()` / `_pickEndDate()` | Opens the localized date picker. The end date is moved forward if it would otherwise be before the start date. |
| `_askName(...)` | Opens a shared name dialog with inline validation. |
| Add/rename participant | Names must be unique, ignoring case. Renaming preserves the participant ID. |
| Remove participant | Allowed only when the person is not referenced by an expense or settlement entry; otherwise a warning is shown. |
| Add/rename custom category | Names must be unique and cannot duplicate a standard category. |
| Remove custom category | If used, asks for confirmation. Affected expenses are assigned to the standard “Other” category when the trip is saved. |
| `_save()` | Validates that at least one participant exists. Applies participant and category changes and persists the trip. Category renames/deletions are applied in one pass so swaps and chained renames work correctly. |

Standard category labels are translated for display, while stored category values remain unchanged.

---

## 14. screens/add_edit_expense_screen.dart

**Purpose:** Creates and edits an expense. `eventId` is required; `expenseId` is optional and enables edit mode.

### Form fields

Date · optional description · currency and exchange rate · category · optional note · payers · beneficiaries

### Main helpers

| Method | Description |
|--------|-------------|
| `_init()` | Loads participants and categories; fills the form when editing. Manual beneficiary values are converted from EUR back to the original currency. |
| `_toInput(double)` / `_parseInput(String)` | Converts numeric values to/from the form's comma-or-period decimal input. |
| `_fetchRate()` | Fetches a rate with `CurrencyService` when the currency changes or the refresh button is tapped. |
| `_buildPayers()` | Creates payer entries for enabled participants. |
| `_buildBeneficiaries()` | Equal split: divides the total EUR amount by selected beneficiaries. Manual split: multiplies each original-currency input by the exchange rate. |
| `_save()` | Requires at least one payer, a total greater than zero, and at least one beneficiary, then creates or updates the expense. |

### Amount calculations

`_totalPayersOriginal` and `_totalPayersEur` hold payer totals in the original currency and EUR. `_totalBenOriginal` is the manually entered beneficiary total. `_totalBenEur` is the allocated EUR total. `_benDiff` and `_benDiffOriginal` show the amount paid minus the amount allocated.

### Helper widgets

`_SectionCard` groups form sections. `_PayerRow` contains a payer checkbox and amount. `_SplitToggle` switches between equal and manual allocation. `_BeneficiaryEqualRow` shows a calculated share; `_BeneficiaryManualRow` accepts an amount. `_DiffRow` shows total, allocated amount, and difference with status colours. `_InfoRow` renders a label/value pair.

---

## 15. screens/event_detail_screen.dart

**Purpose:** Shows a trip's expenses, statistics, and balances.

### `EventDetailScreen`

- Uses a three-tab `TabController`: **Expenses**, **Statistics**, and **Balances**.
- App-bar actions share a PDF using the statistics date range or open the trip editor.
- The “New expense” floating button is shown only on the Expenses tab.
- Displays a not-found state if the trip has been deleted.

### Expenses tab

Lists expenses newest first. Tapping a card opens the expense editor. Each card displays the localized category, date, EUR total, original-currency amount when applicable, description, payers, and note. The menu can delete the expense after confirmation.

Standard category badges use fixed colours; custom categories use the fallback colour.

### Statistics tab

The default range spans the first through last expense (or the trip dates when there are no expenses). Date pickers are limited to that range, and Reset clears the filter.

Calculates filtered expenses, amounts paid per person, beneficiary shares per person, category totals, and the grand total. Sections show the range, total and expense count, amounts paid by person, expense shares by person, and totals by category.

`_StatRow` displays a label, progress bar, and amount.

### Balances tab

Balances include all expenses, regardless of the Statistics tab's selected range.

`_showSettlementDialog()` records a payment between participants. It includes a localized date picker, payer and recipient dropdowns, and an EUR amount. If the same person is selected for both sides, the two selections are swapped. The amount must be greater than zero.

The tab displays:

1. Each person's balance (`paid`, `owed`, and `net`).
2. Suggested settlement payments from `calculateSettlements()`, or a confirmation when everyone is settled.
3. Recorded settlement entries with date, participants, amount, and a delete action.

---

## 16. screens/settings_screen.dart

**Purpose:** Configures storage, export/import, appearance, language, and diagnostics.

| Section | Contents |
|---------|----------|
| Storage location | Displays the selected folder and any access warning; opens the folder picker. |
| Export and import | Exports trips/settings or imports a JSON trip list/settings file. Importing a trip list replaces all trips. |
| Automatic export | Enables writes after changes, configures the number of retained backups, and optionally exports settings separately. |
| Appearance | Selects light, dark, or system theme. |
| Language | Selects system language (the default), German, English, French, or Spanish. |
| Diagnostics | Enables log files and shares existing logs. |
| About | Displays the app name and version. |

`prettyFolder(uri)` converts an Android `content://` URI to a readable folder name.

---

## 17. widgets/app_drawer.dart

**Purpose:** Provides trip navigation and a link to Settings.

### `AppDrawer`

Uses the current trip sort order and shows:

```text
Drawer header
  App icon, TravelBalance, localized tagline

Scrollable trip list
  My trips heading and add button
  Trip name, people count, expense count, trip menu

Bottom area
  Settings
  App version
```

Tapping a trip closes the drawer, returns to the home route, and opens that trip's detail screen.

---

## 18. widgets/event_menu_button.dart

**Purpose:** Reusable three-dot trip menu used on the home screen and in the drawer.

### `EventMenuButton`

| Parameter | Description |
|-----------|-------------|
| `event` | The trip to act on |
| `closeDrawerOnEdit` | Closes the drawer before opening the editor |
| `iconSize` | Optional icon size |

**Edit** opens `AddEditEventScreen`. **Delete** asks for confirmation, then calls `prov.deleteEvent()` and persists the change.

---

## 19. Data flow and architecture

```text
UI (screens and widgets)
        │ context.watch / context.read
        ▼
AppProvider
  trips and preferences
  create/update/delete trips, expenses, and settlements
        │ _persist()
        ├───────────────► SharedPreferences (local app data)
        └───────────────► StorageService (optional JSON export + backups)
```

### Export behaviour

| Action | Automatic export |
|--------|:----------------:|
| Create, edit, or delete a trip | Yes |
| Create, edit, or delete an expense | Yes |
| Add or delete a settlement entry | Yes |
| Export now or choose a folder | Yes |
| Import JSON | No; saves internally only |
| Change sorting or preferences | No trip-data export |

When enabled, settings can also be exported as a separate JSON file.

### Currency flow

```text
Choose currency
      │
      ▼
CurrencyService.getRateToEur()
      │ current exchange rate
      ▼
Editable rate in the expense form
      │
      ▼
Expense.exchangeRateToEur
      │
      ▼
amount × rate = EUR amount
```

### Balance flow

```text
calculateBalances(event)
  ├─ expenses: payer.paid += amount × rate
  │             beneficiary.owed += beneficiary.amount
  └─ settlements: payer.paid += settlement.amount
                   recipient.owed += settlement.amount

calculateSettlements(balances)
  └─ greedy matching reduces the number of transfers
```

---

## 20. JSON export format

The main export is a **list of trips**, which is also the structure expected by the trip importer.

```json
[
  {
    "id": "…uuid…",
    "name": "Italy 2026",
    "startDate": "2026-08-01T00:00:00.000",
    "endDate": "2026-08-14T00:00:00.000",
    "participants": [
      { "id": "…uuid…", "name": "Anna" },
      { "id": "…uuid…", "name": "Ben" }
    ],
    "expenses": [
      {
        "id": "…uuid…",
        "date": "2026-08-02T00:00:00.000",
        "description": "Hotel",
        "payers": [{ "personId": "…Anna…", "amount": 300.0 }],
        "currency": "EUR",
        "exchangeRateToEur": 1.0,
        "category": "Unterkunft",
        "note": "",
        "beneficiaries": [
          { "personId": "…Anna…", "amount": 150.0 },
          { "personId": "…Ben…", "amount": 150.0 }
        ],
        "isEqualSplit": true
      }
    ],
    "customCategories": [],
    "manualSettlements": [
      {
        "id": "…uuid…",
        "fromPersonId": "…Ben…",
        "toPersonId": "…Anna…",
        "date": "2026-08-10T00:00:00.000",
        "amount": 50.0
      }
    ]
  }
]
```

| Value | Unit |
|-------|------|
| `payers[].amount` | Original currency |
| `beneficiaries[].amount` | EUR |
| `manualSettlements[].amount` | EUR |
| `customCategories`, `manualSettlements` | Optional; missing fields are read as empty lists |

Settings are exported separately as a `travelbalance_settings` object (version 2). It includes theme, language, sorting, automatic export, logging, backup count, and the setting for exporting settings. Version 1 settings documents can still be imported.

---

## 21. pubspec.yaml dependencies

| Package | Use |
|---------|-----|
| `provider` | State management (`ChangeNotifier`) |
| `uuid` | UUIDs for model IDs |
| `intl` | Locale-aware date and number formatting |
| `shared_preferences` | Local trips and preferences |
| `http` | Frankfurter API requests |
| `file_picker` | JSON file selection |
| `path_provider` | App directory for logs |
| `path` | Cross-platform path operations |
| `pdf` | PDF generation |
| `printing` | PDF fonts and sharing |
| `saf_util` | Android SAF folder selection, listing, and deletion |
| `saf_stream` | Android SAF file reads and writes |
| `share_plus` | Sharing log files |
| `material_ui`, `cupertino_ui` | Flutter Material and Cupertino widgets/localization delegates |
| `flutter_localizations` | Flutter SDK localization support |
| `cupertino_icons` | Cupertino icons |

**Development dependencies:** `flutter_test`, `flutter_lints`, and `flutter_launcher_icons`.

**Assets:** `assets/icon/app_icon.png` and the four JSON localization files under `assets/locales/`.

---

## 22. Android build configuration

| File | Important settings |
|------|--------------------|
| `android/app/build.gradle.kts` | `namespace` / `applicationId`: `com.example.travelbalance`; Java/Kotlin target 17; release currently uses debug signing |
| `android/settings.gradle.kts` | Flutter plugin loader and Android/Kotlin Gradle plugins |
| `android/gradle.properties` | Gradle JVM and AndroidX settings |
| `android/local.properties` | Machine-specific SDK path; generated by Flutter and not committed |
| `AndroidManifest.xml` | Internet permission for exchange rates; SAF is used for backup-folder access |

Before publishing, change the placeholder `applicationId` and configure a release signing key: <https://docs.flutter.dev/deployment/android>

---

[🇩🇪 Deutsche Dokumentation](DOKUMENTATION.de.md) · [Back to the README](../README.md)

*TravelBalance · Code Documentation*
