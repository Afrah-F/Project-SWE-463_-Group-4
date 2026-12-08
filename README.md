
# Mizania: A Student Budget Tracker

**KFUPM | SWE 463 – Mobile Application Development**

**Section F11 | Group 04 | Phase 4: Final Application and Demonstration**


## Live Application

Mizania is deployed on Firebase Hosting.

**Live Demo:** https://mizania-7ec21.web.app

Open the live demo in Chrome to try Mizania without installing Flutter. The source submitted for grading is published under [`final-submission`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/releases/tag/final-submission).

## 1. Project Overview

Mizania helps university students see what they have spent, what they can still spend this month, and how close they are to a savings goal.

The application supports English and Arabic, including right-to-left layouts. Phase 4 extends the existing prototype with Firebase Authentication, SQLite persistence, CSV file downloads, and functional browser-based bill reminders.

## 2. Getting Started

### Requirements

- Flutter 3.47 or later and Dart 3.13 or later, as specified by the lockfile
- Google Chrome
- Internet connection for Firebase Authentication
- Firebase project with Email/Password authentication enabled
- Firebase CLI and FlutterFire CLI if you need to configure a Firebase project or deploy to Hosting

### Firebase web configuration

Use the team's authorized Firebase web app with Email/Password sign-in enabled. Ask the project owner for the matching web API key or copy it from the web app configuration in Firebase project settings. The project and web app identifiers are already in `lib/firebase_options.dart`.

In the project root, create a local file named `.mizania.local.json` with this entry, replacing the placeholder on your computer:

```json
{"MIZANIA_FIREBASE_WEB_API_KEY": "YOUR_WEB_APP_API_KEY"}
```

The file is ignored by Git. Pass it to Flutter with `--dart-define-from-file=.mizania.local.json` when running or building the web app. A clean checkout can resolve the Firebase options import without a generated file. Live sign-in requires the matching value. Only client configuration belongs in a web build. Keep service-account keys and passwords out of client code.

### SQLite Web Configuration

Install the project dependencies:

```bash
flutter pub get
```

If the SQLite web assets are missing, generate them using:

```bash
dart run sqflite_common_ffi_web:setup
```

The web directory must contain the required SQLite WebAssembly and worker files:

- `sqlite3.wasm`
- `sqflite_sw.js`

### Run the Application

```bash
flutter run -d web-server --web-hostname=localhost --web-port=8080 --dart-define-from-file=.mizania.local.json
```

Open Google Chrome and navigate to:

http://localhost:8080

Using a consistent hostname and port allows browser-local data to remain accessible between sessions.

A regular Chrome browser session is recommended for notification testing.

### Build the Web Release

To verify the release from a fresh checkout, check out `final-submission`. Confirm that `git rev-parse --short HEAD` prints `aa29355`. Then create the ignored Firebase configuration file described above and run:

```bash
flutter pub get
flutter build web --dart-define-from-file=.mizania.local.json
```

Flutter writes the web build to `build/web/`. The build result from a fresh checkout still needs to be recorded.

## 3. Phase 4 Feature Status

The nine features below are the approved project scope. The scope record lists no separate optional features, so all nine are essential.

| ID | Approved Feature | Implementation Status |
|---|---|---|
| F01 | Onboarding, language and currency selection | Implemented. The Chrome widget test covered the welcome screen and the skip-to-sign-up flow. |
| F02 | Monthly budgets and category limits | Implemented; basic calculations verified |
| F03 | Expense logging and monthly recurring expenses | Implemented; expense persistence verified |
| F04 | Expense history, search, filtering, editing and deletion | Implemented; final retest pending |
| F05 | Category management with icons and colors | Implemented; final retest pending |
| F06 | Savings goals and deposits | Implemented; persistence verified |
| F07 | Monthly spending reports and charts | Implemented; final synchronization retest pending |
| F08 | Settings, language, currency, CSV and reminders | Implemented for the selected web platform, with notification limitations |
| F09 | Account management and profile editing | Live Firebase account creation, sign-in and sign-out were observed. The Chrome widget test covered profile editing with local test services. |

## 4. Improvements from Phase 3 to Phase 4

| Component | Phase 3 | Phase 4 |
|---|---|---|
| Authentication | LocalAuthService | FirebaseAuthService |
| Financial data | JSON in SharedPreferences | SQLite database |
| CSV export | Text preview and clipboard copying | Actual CSV file download |
| Bill reminders | Saved preference only | Browser notifications and recurring bill checks |
| Persistence | Local JSON storage | User-specific SQLite records |
| Target platform | Flutter prototype | Flutter Web on Chrome |

The original application design, navigation, localization, and Provider architecture have been preserved.

## 5. Main Application Flow

1. Launch Mizania and complete or skip onboarding.
2. Create an account using Firebase Authentication.
3. Access the Home screen.
4. View the default monthly budget of SAR 3,050.
5. Add a SAR 25 expense under Food.
6. Verify that the remaining budget becomes SAR 3,025.
7. Open History to browse, search, edit, or delete expenses.
8. View monthly spending charts in Reports.
9. Create a savings goal and add deposits.
10. Change language or currency through Settings.
11. Download expense records using Export CSV.
12. Enable bill reminders and grant browser notification permission.
13. Refresh the application and verify data persistence.
14. Sign out securely.

### Default Monthly Budgets

| Category | Monthly Limit (SAR) |
|---|---:|
| Food | 800 |
| Transport | 300 |
| Housing | 1,500 |
| Subscriptions | 100 |
| Course Materials | 200 |
| Other | 150 |
| **Total** | **3,050** |

## 6. Project Structure

```text
lib/
  main.dart
  app.dart
  firebase_options.dart
  models/
  providers/
  services/
  screens/
  widgets/
  theme/
  l10n/
  utils/

test/
web/
```

The application separates presentation, state management, business logic, and persistence to improve maintainability.

### Main Phase 4 Files

| File | Responsibility |
|---|---|
| main.dart | Firebase and database initialization |
| firebase_auth_service.dart | Firebase account operations |
| sqlite_data_repository.dart | SQLite persistence |
| csv_export_service.dart | CSV generation and browser download |
| notification_service.dart | Browser notifications and bill date calculations |
| app_shell.dart | Navigation and periodic reminder checks |
| settings_screen.dart | User preferences, CSV export and notification controls |

## 7. State Management and Architecture

Mizania uses Provider with ChangeNotifier for shared application state.

| Provider | Responsibility |
|---|---|
| AuthProvider | Authentication and user sessions |
| SettingsProvider | Language, currency and preferences |
| CategoryProvider | Categories and monthly budget limits |
| ExpenseProvider | Expenses and spending calculations |
| SavingsProvider | Savings goals and deposits |

Screen-specific interactions use setState.

The existing AuthService and DataRepository interfaces separate the providers from their underlying implementations.

```text
Screens and Widgets
        |
Provider / ChangeNotifier
        |
Services and Repositories
        |
Firebase Authentication
SQLite Database
SharedPreferences
```

SharedPreferences remains responsible for lightweight application preferences and reminder records.

## 8. Firebase Authentication

Phase 4 replaces the temporary local authentication service with Firebase Authentication.

The authentication service supports:

- Account creation
- Email and password sign-in
- Sign-out
- Session restoration
- Profile updates
- Password changes with reauthentication
- Email change verification
- Authentication error handling

Firebase user IDs are used to associate financial records with individual accounts.

Account creation, sign-in, and sign-out were manually verified. Profile changes, password changes, email verification, and account isolation require final regression testing.

## 9. SQLite Database

Financial records are stored using SQLite through sqflite_common_ffi_web.

The database contains four tables:

| Table | Purpose |
|---|---|
| categories | User-specific budget categories |
| expenses | Expense records |
| savings_goals | User savings goals |
| category_state | Category initialization tracking |

Records are associated with the Firebase user ID.

Database transactions are used when replacing category and expense collections. Composite primary keys distinguish records belonging to different users.

The existing model serialization methods are reused to store structured JSON payloads within SQLite tables.

Expense and savings persistence were manually verified after refreshing the application.

## 10. CSV File Export

Users can download their expense records directly from Settings.

The generated CSV file includes:

- Date
- Category
- Amount
- Note
- Recurring status

The export supports UTF-8 encoding, Arabic text, CSV escaping, and basic spreadsheet formula-injection protection.

The filename includes the export date:

```text
mizania_expenses_YYYY-MM-DD.csv
```

The exported file was successfully downloaded through Chrome and opened in Microsoft Excel.

## 11. Bill Reminders

Mizania uses the browser Notifications API to deliver reminders for recurring bills.

The application:

- Requests notification permission.
- Identifies original recurring expenses.
- Calculates the next monthly due date.
- Checks upcoming bills every minute while the application is running.
- Sends a reminder one day before the due date.
- Records delivered reminders to reduce duplicate notifications.
- Checks the active account and reminder preference before delivery.
- Supports English and Arabic notification messages.

A recurring bill reminder was successfully delivered through Chrome. A refresh test also confirmed that the same reminder was not delivered again.

The current implementation requires the application to remain open. Background delivery after closing the browser is not supported.

## 12. Dependencies

| Package | Purpose |
|---|---|
| provider | Application state management |
| firebase_core | Firebase initialization |
| firebase_auth | Firebase Authentication |
| sqflite_common | SQLite database interfaces |
| sqflite_common_ffi_web | SQLite support for Flutter Web |
| shared_preferences | Application preferences and reminder records |
| web | Browser notifications and file downloads |
| intl | Date, currency and number formatting |
| flutter_localizations | Localization support |
| fl_chart | Spending charts |
| uuid | Unique record identifiers |
| crypto | Legacy local authentication and associated tests |
| cupertino_icons | UI icons |

## 13. Application Screenshots

These screenshots come from the team’s Phase 4 Chrome run.

**Home and bill reminders.** Home shows SAR 50 spent under Subscriptions, and Chrome displays the reminder for a bill due tomorrow.

![Mizania Home and the Chrome bill reminder](docs/screenshots/phase4-recurring-reminder.png)

**CSV export.** Excel shows the downloaded SAR 25 Food expense and its date, note and recurrence flag.

![The Food expense from Mizania opened in Excel](docs/screenshots/phase4-export-in-excel.png)

## 14. Testing and Verification

### Code Analysis

```bash
dart format lib test
flutter analyze
```

`flutter analyze` was run on the [tagged commit](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/aa2935586d375a6d2869b6514eb01735e100b2d9) on 8 December 2026. It reported **38 issues: 0 errors and 0 warnings**. All 38 are info-level `deprecated_member_use` notices for `package:flutter/material.dart` and the Material and Cupertino localization delegates, which Flutter deprecated after v3.47.0-0.0.pre.

### Automated Testing

Sara ran all 12 test cases on the `final-submission` tag (commit `aa29355`) on 8 December 2026. All passed. The checkout had only Flutter-generated changes to the lockfile and plugin registration files, which stayed local. A build from a fresh checkout still needs to be recorded.

| Test file | Cases | What it covers | Runner |
|---|---:|---|---|
| `test/validators_test.dart` | 3 | Amount, category limit, email and password rules | Dart VM |
| `test/recurring_service_test.dart` | 3 | Monthly recurring expense copies | Dart VM |
| `test/auth_and_data_test.dart` | 4 | Local sign-up and sign-in, duplicate email and password change, profile edits, per-user expense persistence | Dart VM |
| `test/password_field_test.dart` | 1 | Password show/hide control | Dart VM |
| `test/widget_test.dart` | 1 | Onboarding, sign-up validation, adding an expense, editing a profile and signing out, using local test services | Chrome |

Run the four Dart VM files (**11 passes**):

```bash
flutter test test/validators_test.dart test/recurring_service_test.dart \
  test/auth_and_data_test.dart test/password_field_test.dart
```

The widget test imports browser-specific code, so a plain `flutter test` cannot load it on the Dart VM. Run it in Chrome (**1 pass**):

```bash
flutter test --platform chrome test/widget_test.dart
```

In the Chrome run the reminder check logs "Bill reminder check failed" because the test browser has no Notification API. The app catches the error and the test passes. Reminder delivery is evidenced by the manual Chrome run below.

### Manual Chrome Walkthrough

1. Use a test account in Chrome. Try submitting an empty sign-in form and check that required-field validation appears, then sign in.
2. For an account with no expenses, Home starts at SAR 3,050. Add a SAR 25 expense under Food. Check that Home shows SAR 3,025 remaining and that the entry appears in History and counts toward the Food category budget.
3. Refresh Chrome at the same address and in the same profile. Check that the expense is still there. Set a SAR 200 savings goal, add SAR 50 and verify 25% progress after refresh.
4. Export a CSV from Settings and open it in a spreadsheet. With browser notifications allowed, test a recurring expense due tomorrow while the app stays open. Check for a duplicate reminder after refresh.
5. Sign out. Use a second test account for the account-isolation check and record whether it can see any records from the first account.

### Manual Testing Results

The table records observations from the team’s earlier Phase 4 Chrome session. Checks on the tagged commit still need a separate record.

| Test | Observed Result | Status |
|---|---|---|
| Firebase account creation | Account appeared in Firebase Console | Passed |
| Firebase sign-in and sign-out | Authentication flow worked | Passed |
| Initial monthly budget | SAR 3,050 | Passed |
| Add Food expense | SAR 25 saved | Passed |
| Remaining budget | SAR 3,025 | Passed |
| Expense persistence | Expense retained after refresh | Passed |
| Savings persistence | Goal and deposit retained after refresh | Passed |
| Savings progress | SAR 50 out of SAR 200 = 25% | Passed |
| CSV export | File downloaded and opened in Excel | Passed |
| Notification permission | Chrome permission granted | Passed |
| Notification delivery | Browser notification displayed | Passed |
| Recurring bill reminder | Reminder delivered for a bill due tomorrow | Passed |
| Duplicate reminder prevention | Reminder did not repeat after refresh | Passed |
| Account isolation | Final verification required | Pending |
| Live profile and password changes | The automated profile check used local services. Live account changes still need a check. | Pending |
| Complete feature regression | Final verification required | Pending |

## 15. Known Limitations

- The current target platform is Google Chrome. No Android APK has been built or demonstrated.
- Financial data is stored locally within the browser and is not synchronized across devices.
- Clearing browser storage may remove locally stored financial records.
- Bill reminders require the application to remain open.
- Browser notification permission is required.
- Firebase Authentication requires internet access for online account operations.
- Western numerals are used in both supported languages.
- Existing Phase 3 financial data is not automatically migrated into SQLite.
- A plain `flutter test` cannot load `test/widget_test.dart` on the Dart VM; run it with `--platform chrome`.

The web-specific notification behavior and platform scope require instructor confirmation where they differ from the approved design.

The testing section records the Chrome run and lists the remaining release checks.

## 16. Team Members and Contributions

| Team member | Phase 4 work recorded in GitHub | Evidence |
|---|---|---|
| Sara Esmaeil | Handled packets 1 and 3. Prepared the Flutter dependencies and Firebase auth adapter, connected the existing Firebase setup and SQLite at startup, and fixed the profile widget test. Published the final tag. | [PR #22](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/22), [`8ee8aec`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/8ee8aec); [PR #27](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/27), [`ea2ab9a`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/ea2ab9a); [final release](https://github.com/Afrah-F/Project-SWE-463_-Group-4/releases/tag/final-submission) |
| Ghadeer Alsanonah | Added CSV downloads and browser reminder permissions, scheduled reminder checks in the app shell, and documented setup, testing and limitations. | [PR #26](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/26); [`35b70fe`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/35b70fe), [`3cdec61`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/3cdec61), [`e0c220d`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/e0c220d) |
| Afrah Alsubhi | Set up the team’s Firebase web app and configured Firebase Hosting. Implemented SQLite persistence and improved recurring expense handling. Merged the Settings and reminders PR, updated the README with the live demo, and ran the earlier Phase 4 Chrome demo. | [PR #24](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/24), [`e322290`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/e322290); [PR #26](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/26) merge; [`1c55846`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/1c55846); [PR #28](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/28), [`25169c6`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/25169c6) |

Earlier Phase 3 work is recorded in [PR #5](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/5) and [PR #14](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/14) for Sara, [PR #10](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/10) for Ghadeer and [PR #15](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/15) for Afrah.

## 17. References and Licenses

- Flutter: https://docs.flutter.dev/
- Dart: https://dart.dev/
- Firebase: https://firebase.google.com/docs
- FlutterFire: https://firebase.flutter.dev/
- Provider: https://pub.dev/packages/provider
- SQLite Web: https://pub.dev/packages/sqflite_common_ffi_web
- SharedPreferences: https://pub.dev/packages/shared_preferences
- Web: https://pub.dev/packages/web
- FL Chart: https://pub.dev/packages/fl_chart
- Notifications API: https://developer.mozilla.org/en-US/docs/Web/API/Notifications_API

### License and Asset Credits

| Component | License or source |
|---|---|
| Flutter SDK and localization delegates | [BSD 3-Clause](https://github.com/flutter/flutter/blob/master/LICENSE) |
| Firebase plugins | BSD 3-Clause. [firebase_core](https://pub.dev/packages/firebase_core/license) and [firebase_auth](https://pub.dev/packages/firebase_auth/license) |
| Provider, charts, identifiers and icon package | MIT. [provider](https://pub.dev/packages/provider/license), [fl_chart](https://pub.dev/packages/fl_chart/license), [uuid](https://pub.dev/packages/uuid/license) and [cupertino_icons](https://pub.dev/packages/cupertino_icons/license) |
| SQLite packages | BSD 2-Clause. [sqflite_common](https://pub.dev/packages/sqflite_common/license) and [sqflite_common_ffi_web](https://pub.dev/packages/sqflite_common_ffi_web/license) |
| Preferences, formatting, browser APIs and hashing | BSD 3-Clause. [shared_preferences](https://pub.dev/packages/shared_preferences/license), [intl](https://pub.dev/packages/intl/license), [web](https://pub.dev/packages/web/license) and [crypto](https://pub.dev/packages/crypto/license) |

Package versions are recorded in `pubspec.lock`. The screenshots were captured by Group 04 during the Phase 4 Chrome run. The supplied project records identify the Mizania logo at `assets/images/logo.png`. Its original creator and license were not documented in those records.

## 18. AI Assistance Disclosure

During Phase 3, ChatGPT supported design review, documentation refinement, and Flutter debugging. Builder.io was used for AI-assisted UI prototyping. Claude assisted with drafting Flutter implementation components, tests, and documentation.

During Phase 4, ChatGPT provided implementation code suggestions and replacement file contents for Firebase Authentication, SQLite persistence, CSV downloads, browser notifications, and related integration changes. It also assisted with debugging, testing instructions, and documentation preparation.

Claude was also used to compare the final report and this README with the assignment requirements and to update their testing, feature-status and contribution sections from the repository history and the recorded test output.

The team integrated the code and ran the checks described above. ChatGPT also helped diagnose the widget test failure and revise the Phase 4 documentation.

## 19. Repository and Final Submission

The source submitted for grading is the [GitHub release `final-submission`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/releases/tag/final-submission), published on 7 December 2026. It points to [`aa2935586d375a6d2869b6514eb01735e100b2d9`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/aa2935586d375a6d2869b6514eb01735e100b2d9) and includes the app integration in [PR #27](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/27) and Firebase Hosting configuration in [PR #28](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/28).

- **Repository** [SWE 463 Group 04](https://github.com/Afrah-F/Project-SWE-463_-Group-4)
- **Submitted report** `Group04_Phase4_Final.pdf`
- **Target** Flutter Web in Google Chrome
- **Release assets** GitHub source archives. No Android APK was supplied for this web release.
