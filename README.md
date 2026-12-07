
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

- Flutter SDK and Dart SDK
- Google Chrome
- Internet connection for Firebase Authentication
- Firebase project with Email/Password authentication enabled
- Firebase CLI and FlutterFire CLI for configuration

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

## 3. Phase 4 Feature Status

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

The nine features are carried forward from the approved project scope. Essential and optional classifications must be confirmed against the original approved requirements.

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

We captured these screens during the Phase 4 run in Chrome.

**Recurring bill reminder.** Home shows SAR 50 spent under Subscriptions. Chrome displays a reminder for a bill due tomorrow.

![Mizania Home and a Chrome notification for a bill due tomorrow](docs/screenshots/phase4-recurring-reminder.png)

**CSV export.** Excel shows the downloaded SAR 25 Food expense, along with its date, note and recurrence flag.

![The exported Food expense in Excel](docs/screenshots/phase4-export-in-excel.png)

## 14. Testing and Verification

### Code Analysis

```bash
dart format lib test
flutter analyze
```

A full analyzer result for the [tagged commit](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/aa2935586d375a6d2869b6514eb01735e100b2d9) has yet to be recorded in this README.

### Automated Testing

The team recorded **11 passes** across the validation, recurrence, local auth/data and password-field tests. Run those files with the default Flutter test runner.

```bash
flutter test test/validators_test.dart test/recurring_service_test.dart \
  test/auth_and_data_test.dart test/password_field_test.dart
```

The widget test imports browser-specific code. Run it in Chrome.

```bash
flutter test --platform chrome test/widget_test.dart
```

Sara ran this command on 7 December 2026 while preparing [PR #27](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/27). It finished with **1 test passed**. The test uses local services and covers onboarding, sign-up validation, adding an expense, editing a profile and signing out. The live Firebase and SQLite results below come from the team's earlier manual Chrome run.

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

- The current target platform is Google Chrome.
- Financial data is stored locally within the browser and is not synchronized across devices.
- Clearing browser storage may remove locally stored financial records.
- Bill reminders require the application to remain open.
- Browser notification permission is required.
- Firebase Authentication requires internet access for online account operations.
- Western numerals are used in both supported languages.
- Existing Phase 3 financial data is not automatically migrated into SQLite.

The web-specific notification behavior and platform scope require instructor confirmation where they differ from the approved design.

The testing section records the Chrome run and lists the remaining release checks.

## 16. Team Members and Contributions

| Team member | Phase 4 work recorded in GitHub | Evidence |
|---|---|---|
| Sara Esmaeil | Set up Firebase Web and the auth adapter. Connected Firebase and SQLite at startup, then fixed the profile widget test. Published the final tag. | [PR #22](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/22), [`8ee8aec`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/8ee8aec); [PR #27](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/27), [`ea2ab9a`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/ea2ab9a); [final release](https://github.com/Afrah-F/Project-SWE-463_-Group-4/releases/tag/final-submission) |
| Ghadeer Alsanonah | Added CSV downloads and browser reminder permissions, scheduled reminder checks in the app shell, and documented setup, testing and limitations. | [PR #26](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/26); [`35b70fe`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/35b70fe), [`3cdec61`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/3cdec61), [`e0c220d`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/e0c220d) |
| Afrah Alsubhi | Implemented SQLite persistence and improved recurring expense handling. Merged the Settings and reminders PR, updated the README with the live demo, and configured Firebase Hosting. Ran the earlier Phase 4 Chrome demo. | [PR #24](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/24), [`e322290`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/e322290); [PR #26](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/26) merge; [`1c55846`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/1c55846); [PR #28](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/28), [`25169c6`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/25169c6) |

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

Third-party packages remain subject to their respective licenses. Package versions and licenses should be checked against the final dependency list.

External assets, icons, and other resources must be credited according to their original sources and licenses.

## 18. AI Assistance Disclosure

During Phase 3, ChatGPT supported design review, documentation refinement, and Flutter debugging. Builder.io was used for AI-assisted UI prototyping. Claude assisted with drafting Flutter implementation components, tests, and documentation.

During Phase 4, ChatGPT provided implementation code suggestions and replacement file contents for Firebase Authentication, SQLite persistence, CSV downloads, browser notifications, and related integration changes. It also assisted with debugging, testing instructions, and documentation preparation.

The team integrated the code and ran the checks described above. ChatGPT also helped diagnose the widget test failure and revise the Phase 4 documentation.

## 19. Repository and Final Submission

The source submitted for grading is the [GitHub release `final-submission`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/releases/tag/final-submission), published on 7 December 2026. It points to [`aa2935586d375a6d2869b6514eb01735e100b2d9`](https://github.com/Afrah-F/Project-SWE-463_-Group-4/commit/aa2935586d375a6d2869b6514eb01735e100b2d9) and includes the app integration in [PR #27](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/27) and Firebase Hosting configuration in [PR #28](https://github.com/Afrah-F/Project-SWE-463_-Group-4/pull/28).

- **Repository** [SWE 463 Group 04](https://github.com/Afrah-F/Project-SWE-463_-Group-4)
- **Submitted report** `Group04_Phase4_Final.pdf`
- **Target** Flutter Web in Google Chrome
