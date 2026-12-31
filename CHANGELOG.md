# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [19d672a] - 2026-12-31 17:58:00 IST

- **Progression**: `6c04065` --> `9621f1a` --> `19d672a`
- **Old Commit Hash**: `6c04065`
- **New Commit Hash**: `19d672a`
- **Timestamp (IST)**: `2026-12-31 17:58:00 IST`
- **Commit Message**: `feat(polish): add empty states, pull-to-refresh, animations, responsive grid, and Volentra launcher label`

### Progression Summary
Polished `BoardScreen` (`Source-Code/lib/screens/board_screen.dart`) with a dedicated `_EmptyBoardState` (`Post first opportunity` button), action-ready empty-section states (`Add opportunity` and `Show all` reset button when filtered), and pull-to-refresh via `RefreshIndicator` wired to `OpportunitiesProvider.refresh()`.
Added smooth `TweenAnimationBuilder` progress-bar/percentage transitions on `_ResolvedProgressCard` and `AnimatedSwitcher` fade/transition animations when switching filter chips or empty states.
Added a responsive two-column card grid on wide viewports (`>= 860px`) with expanded max width (`1040px`) while preserving `ListView.separated` on compact screens.
Updated launcher labels and web metadata from `rainwater_calculator` to **Volentra** across `AndroidManifest.xml`, `web/index.html`, and `web/manifest.json` (with civic navy theme colors).
Added empty-state, refresh, and filter-reset tests in `board_screen_test.dart`; verified with `flutter analyze` (0 errors, 0 warnings) and `flutter test --no-test-assets` (`+53: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__15-00-42.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [6c04065] - 2026-12-31 17:53:00 IST

- **Progression**: `3e5b2ae` --> `43bb0b3` --> `6c04065`
- **Old Commit Hash**: `3e5b2ae`
- **New Commit Hash**: `6c04065`
- **Timestamp (IST)**: `2026-12-31 17:53:00 IST`
- **Commit Message**: `feat(ui): add interactive filter chips with live counts and resolved progress`

### Progression Summary
Converted `BoardScreen` (`Source-Code/lib/screens/board_screen.dart`) to hold `OpportunityBoardFilter` state (`all`, `urgent`, `today`, `upcoming`, `done`), toggling back to `All` when an active chip is tapped again.
Added `_BoardFilterChips` with horizontally scrollable Material 3 `FilterChip` controls showing live counts for **All**, **Urgent**, **Today**, **Upcoming**, and **Done** with semantic colors and icons.
Added `_ResolvedProgressCard` summarizing live completion percentage, `LinearProgressIndicator`, and breakdown counts (`resolved · urgent · due today`).
Added a widget test in `Source-Code/test/board_screen_test.dart` covering initial live counts, chip filtering, live progress updates when toggling completion, and filter reset; verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets test/board_screen_test.dart` (`+6: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__15-00-42.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [3e5b2ae] - 2026-12-31 16:00:00 IST

- **Progression**: `12a5c77` --> `6c53454` --> `3e5b2ae`
- **Old Commit Hash**: `12a5c77`
- **New Commit Hash**: `3e5b2ae`
- **Timestamp (IST)**: `2026-12-31 16:00:00 IST`
- **Commit Message**: `feat(ui): organize board into Urgent, Needed Today, Upcoming, and Completed sections`

### Progression Summary
Added `OpportunityBoardSections` and `sectionsFor({DateTime? reference})` in `OpportunitiesProvider` (`Source-Code/lib/providers/opportunities_provider.dart`) to partition opportunities into **Urgent** (overdue, oldest first), **Needed Today** (earliest first), **Upcoming** (soonest first), and **Completed** (most recent first).
Updated `BoardScreen` (`Source-Code/lib/screens/board_screen.dart`) with four `_OpportunitySection` headers featuring semantic icons, sort subtitles, live count pills, empty-section indicators, and `ListView.separated` card lists.
Added unit tests in `opportunities_provider_test.dart` for grouping and date-based sorting, and updated `board_screen_test.dart` to verify all four sections and moving toggled items into `Completed`.
Verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets test/board_screen_test.dart` (`+5: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [12a5c77] - 2026-12-31 15:54:00 IST

- **Progression**: `beea1a9` --> `2d25ed6` --> `12a5c77`
- **Old Commit Hash**: `beea1a9`
- **New Commit Hash**: `12a5c77`
- **Timestamp (IST)**: `2026-12-31 15:54:00 IST`
- **Commit Message**: `feat(ui): add urgency indicators for overdue, due-today, and completed cards`

### Progression Summary
Added urgency indicators to `OpportunityCard` (`Source-Code/lib/widgets/opportunity_card.dart`) powered by `DateHelpers` (`isOverdue`, `isDueToday`, `formatDueLabel`) with an optional `now` reference clock override.
Styled **overdue** requests with a red border (`1.8dp`), subtle red tint, solid red `URGENT` badge, and red overdue label; **due-today** requests with an orange border (`1.4dp`), subtle amber tint, `DUE TODAY` badge, and orange due label; and **completed** requests with a green border (`1.4dp`), subtle green tint, and `Completed` / `Closed` green styling.
Forwarded `currentDate` from `BoardScreen` to `OpportunityCard` for consistent urgency evaluation across cards.
Added widget tests in `Source-Code/test/opportunity_card_test.dart`; verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets` (`+49: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [beea1a9] - 2026-12-31 15:49:30 IST

- **Progression**: `e88bf2c` --> `8cf8b03` --> `beea1a9`
- **Old Commit Hash**: `e88bf2c`
- **New Commit Hash**: `beea1a9`
- **Timestamp (IST)**: `2026-12-31 15:49:30 IST`
- **Commit Message**: `feat(utils): add documented DateHelpers for due-date calculations`

### Progression Summary
Added `Source-Code/lib/utils/date_helpers.dart` (`DateHelpers`) with Dart doc comments (`///`) covering `startOfDay`, `isOverdue`, `isDueToday`, `daysLeft`, and `formatDueLabel`.
Normalized all comparisons to local calendar-day midnights and computed day deltas using UTC midnights to avoid time-of-day and DST drift, with optional `reference` date overrides for deterministic testing.
Added unit tests in `Source-Code/test/date_helpers_test.dart` covering boundary hours, overdue/today/tomorrow/near-term/far-future labels, and `includeAbsoluteDate`.
Verified with `flutter analyze lib/utils/date_helpers.dart test/date_helpers_test.dart` (`No issues found!`) and `flutter test --no-test-assets test/date_helpers_test.dart` (`+5: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [e88bf2c] - 2026-12-31 15:46:00 IST

- **Progression**: `3e78394` --> `d221105` --> `e88bf2c`
- **Old Commit Hash**: `3e78394`
- **New Commit Hash**: `e88bf2c`
- **Timestamp (IST)**: `2026-12-31 15:46:00 IST`
- **Commit Message**: `feat(crud): implement opportunity editing, deletion, and confirmation dialogs`

### Progression Summary
Added `updateOpportunity` (preserving ID, reusing shared validation, persisting per user, and allowing unchanged existing dates) and `deleteOpportunity` (removing item and all local metadata) in `OpportunitiesProvider`.
Enhanced `PostOpportunityScreen` with edit mode (`initialOpportunity`, `initialParticipantContact`, `initialRequestStatus`, `onDelete`) that prefills all fields, labels the action **Save changes**, and confirms deletion via a Material 3 `AlertDialog`.
Added edit and delete icon actions on `OpportunityCard` and wired `BoardScreen` to open prefilled edit mode and show a delete confirmation dialog before calling `deleteOpportunity`.
Added unit and widget tests across `opportunities_provider_test.dart`, `post_opportunity_screen_test.dart`, and `board_screen_test.dart`; verified with `flutter analyze` (`No issues found!`) and `flutter test` (`+42` passing).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [3e78394] - 2026-12-31 15:40:00 IST

- **Progression**: `25458af` --> `d8a5407` --> `3e78394`
- **Old Commit Hash**: `25458af`
- **New Commit Hash**: `3e78394`
- **Timestamp (IST)**: `2026-12-31 15:40:00 IST`
- **Commit Message**: `feat(ui): implement toggleComplete with green check, opacity, and Open/Closed status`

### Progression Summary
Implemented `toggleComplete` in `OpportunitiesProvider` (`Source-Code/lib/providers/opportunities_provider.dart`), automatically toggling request status between `Closed` (completed) and `Open` (reopened) and persisting changes per user.
Added `OpportunityRequestStatus.closed` and upgraded `OpportunityCard` (`opportunity_card.dart`) with a green check icon (`Icons.check_circle_rounded`), strikethrough title styling, and smooth reduced opacity (`AnimatedOpacity` at `0.62` when completed).
Wired `BoardScreen` to `toggleComplete` and updated `opportunity_card_test.dart`, `opportunities_provider_test.dart`, and `board_screen_test.dart` to verify icon color, strikethrough, opacity, and automatic `Open`/`Closed` status updates.
Verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets` (`+38: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [25458af] - 2026-12-31 15:36:00 IST

- **Progression**: `d0e2c19` --> `2e4d1dc` --> `25458af`
- **Old Commit Hash**: `d0e2c19`
- **New Commit Hash**: `25458af`
- **Timestamp (IST)**: `2026-12-31 15:36:00 IST`
- **Commit Message**: `feat(state): persist opportunities separately per user as JSON`

### Progression Summary
Added per-user JSON persistence in `OpportunitiesProvider` (`Source-Code/lib/providers/opportunities_provider.dart`) using isolated `SharedPreferences` keys (`volentra_opportunities_v1_<userId>`).
Persists and restores each logged-in user's opportunities, completion IDs, participant contact overrides, and request status overrides separately via `syncForUser`, `loadForUser`, and `saveForCurrentUser`, resetting cleanly to defaults on logout or corrupted JSON.
Wired `ChangeNotifierProxyProvider<AuthProvider, OpportunitiesProvider>` in `VolentraApp` (`app.dart`) so switching authenticated users automatically loads that user's isolated JSON records without calling `notifyListeners` during build.
Added persistence and corruption-recovery tests in `Source-Code/test/opportunities_provider_test.dart`; verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets` (`+38: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [d0e2c19] - 2026-12-31 15:32:00 IST

- **Progression**: `72c7690` --> `8b57b78` --> `d0e2c19`
- **Old Commit Hash**: `72c7690`
- **New Commit Hash**: `d0e2c19`
- **Timestamp (IST)**: `2026-12-31 15:32:00 IST`
- **Commit Message**: `feat(state): add OpportunitiesProvider with validation, unique IDs, and MultiProvider`

### Progression Summary
Added `OpportunitiesProvider` (`Source-Code/lib/providers/opportunities_provider.dart`) seeded with the 6 sample disaster-management opportunities, exposing `addOpportunity`, `toggleCompleted`, `statusFor`, `contactFor`, `isCompleted`, and summary counts.
Implemented form validation in `addOpportunity` (title, location, participant contact, notes, volunteer count 1–500, and non-past needed-by date) and collision-checked unique ID generation (`_generateUniqueId`).
Integrated `ChangeNotifierProvider<OpportunitiesProvider>` into `VolentraApp` via `MultiProvider` (`app.dart`) and refactored `BoardScreen` to a reactive `StatelessWidget` reading and mutating state through `OpportunitiesProvider`.
Added unit tests in `Source-Code/test/opportunities_provider_test.dart` and updated `board_screen_test.dart`; verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets` (`+36: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [72c7690] - 2026-12-31 15:25:00 IST

- **Progression**: `b1b22cd` --> `be33c16` --> `72c7690`
- **Old Commit Hash**: `b1b22cd`
- **New Commit Hash**: `72c7690`
- **Timestamp (IST)**: `2026-12-31 15:25:00 IST`
- **Commit Message**: `feat(ui): add Needed by date picker defaulting to tomorrow with past dates disabled`

### Progression Summary
Updated `PostOpportunityScreen` (`Source-Code/lib/screens/post_opportunity_screen.dart`) with a **Needed by date** field powered by `showDatePicker`, defaulting to **tomorrow** (`_today + 1 day`).
Prevented selecting past dates using both `firstDate: _today` and `selectableDayPredicate`, plus a guard before updating state and a clear `Past dates disabled` helper label.
Added an optional `now` clock override for deterministic testing and added a widget test in `post_opportunity_screen_test.dart` confirming the tomorrow default, disabled past dates, and future date selection.
Verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets test/post_opportunity_screen_test.dart` (`+4: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [b1b22cd] - 2026-12-31 15:20:00 IST

- **Progression**: `8475b10` --> `01c2eea` --> `b1b22cd`
- **Old Commit Hash**: `8475b10`
- **New Commit Hash**: `b1b22cd`
- **Timestamp (IST)**: `2026-12-31 15:20:00 IST`
- **Commit Message**: `feat(ui): update PostOpportunityScreen with status, contact, notes, Save and Cancel`

### Progression Summary
Refined `PostOpportunityScreen` (`Source-Code/lib/screens/post_opportunity_screen.dart`) to capture **Title**, **Phase** (`Prevention`/`Readiness`/`Action`), **Location**, **Participant contact**, **Request status** (`DropdownButtonFormField<OpportunityRequestStatus>`), **Notes**, **Volunteers needed**, and **Target date**, with responsive **Save** and **Cancel** buttons.
Introduced the `PostedOpportunity` result class so `BoardScreen` preserves the exact participant contact and request status overrides on newly created `OpportunityCard` entries.
Added widget tests in `Source-Code/test/post_opportunity_screen_test.dart` covering rendering of all fields/actions, validation + Save return payload, and Cancel returning `null`.
Verified with `flutter analyze` (`No issues found!` on changed files) and `flutter test --no-test-assets` (`+32: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [8475b10] - 2026-12-31 15:16:00 IST

- **Progression**: `ad81ed4` --> `21bf501` --> `8475b10`
- **Old Commit Hash**: `ad81ed4`
- **New Commit Hash**: `8475b10`
- **Timestamp (IST)**: `2026-12-31 15:16:00 IST`
- **Commit Message**: `feat(ui): display opportunities with ListView.separated and add FAB to post`

### Progression Summary
Updated `BoardScreen` (`Source-Code/lib/screens/board_screen.dart`) to a `StatefulWidget` displaying volunteer opportunities via `ListView.separated` with reusable `OpportunityCard` items, live completion toggling, and dynamic summary metrics (`Opportunities`, `Action Phase`, `Completed`).
Added a `FloatingActionButton.extended` (`Post opportunity`) that navigates to the new `PostOpportunityScreen` and prepends newly created opportunities to the board list with confirmation feedback.
Created `PostOpportunityScreen` (`Source-Code/lib/screens/post_opportunity_screen.dart`) with phase/urgency selectors, validated `AppTextField` inputs, date picker, and `AppButton` submission; registered `/opportunities/new` in `AppRoutes` (`app-routes.dart`).
Expanded `board_screen_test.dart` to verify `ListView.separated` rendering, completion toggling, and FAB navigation; verified with `flutter analyze` (`No issues found!` on changed files) and `flutter test --no-test-assets` (`+29: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [ad81ed4] - 2026-12-31 15:10:00 IST

- **Progression**: `7140ef2` --> `60d1620` --> `ad81ed4`
- **Old Commit Hash**: `7140ef2`
- **New Commit Hash**: `ad81ed4`
- **Timestamp (IST)**: `2026-12-31 15:10:00 IST`
- **Commit Message**: `feat(ui): add reusable OpportunityCard widget and tests`

### Progression Summary
Added reusable Material 3 `OpportunityCard` and `OpportunityRequestStatus` enum in `Source-Code/lib/widgets/opportunity_card.dart`.
Displays the opportunity title, location, accessible completion `Checkbox` toggle (with strikethrough styling when completed), semantic phase badge (`Prevention`, `Readiness`, `Action`), request status pill (`Open`, `Pending`, `Approved`, `Assigned`, `Completed`), participant contact, target date, and volunteer target progress bar.
Added widget tests in `Source-Code/test/opportunity_card_test.dart` covering all rendered metadata fields and completion toggle behavior.
Verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets test/opportunity_card_test.dart` (`+2: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [7140ef2] - 2026-12-31 14:56:00 IST

- **Progression**: `269a13e` --> `a45e003` --> `7140ef2`
- **Old Commit Hash**: `269a13e`
- **New Commit Hash**: `7140ef2`
- **Timestamp (IST)**: `2026-12-31 14:56:00 IST`
- **Commit Message**: `feat(models): add immutable Opportunity model and 6 sample opportunities`

### Progression Summary
Added `Source-Code/lib/models/opportunity_model.dart` with immutable `Opportunity`, `OpportunityPhase` (`prevention`, `readiness`, `action`), and `OpportunityUrgency` (`standard`, `elevated`, `critical`) types.
Implemented strict JSON serialization (`toJson` / `fromJson`), UTC date normalization, unmodifiable `requiredSkills` lists, value equality, `copyWith`, and `spotsRemaining` / `isFull` getters.
Seeded `SampleOpportunities.all` with 6 disaster-management volunteer opportunities (2 prevention, 2 readiness, 2 action) plus a `byPhase` filter helper.
Added unit tests in `Source-Code/test/opportunity_model_test.dart`; verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets test/opportunity_model_test.dart` (`+5: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [269a13e] - 2026-12-31 14:52:00 IST

- **Progression**: `e0cf5ba` --> `f7fa866` --> `269a13e`
- **Old Commit Hash**: `e0cf5ba`
- **New Commit Hash**: `269a13e`
- **Timestamp (IST)**: `2026-12-31 14:52:00 IST`
- **Commit Message**: `feat(ui): enhance BoardScreen with greeting, date, account data, and logout dialog`

### Progression Summary
Upgraded `BoardScreen` (`Source-Code/lib/screens/board_screen.dart`) with a personalised time-of-day greeting (`Good morning/afternoon/evening, <firstName>`), formatted current date badge, and optional `now` clock override.
Added a `Current Account Data` card showing live `AuthProvider` details (full name, email, current date, role, member-since date, and local account count) alongside the civic metrics and dispatch feed.
Added a Material 3 logout confirmation `AlertDialog` triggered from both the `AppBar` icon button and an explicit bottom **Log out** button, ensuring logout only runs after confirmation.
Added widget tests in `Source-Code/test/board_screen_test.dart` and updated `Source-Code/test/widget_test.dart`; verified with `flutter analyze` (0 errors, 0 warnings) and `flutter test --no-test-assets` (`+20: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [e0cf5ba] - 2026-12-31 14:49:00 IST

- **Progression**: `24b1875` --> `df6cc5b` --> `e0cf5ba`
- **Old Commit Hash**: `24b1875`
- **New Commit Hash**: `e0cf5ba`
- **Timestamp (IST)**: `2026-12-31 14:49:00 IST`
- **Commit Message**: `feat(auth): add persistent startup auth gate and BoardScreen`

### Progression Summary
Added `BoardScreen` (`Source-Code/lib/screens/board_screen.dart`) showing the signed-in responder greeting, role badge, civic summary metrics, dispatch board feed, and logout action.
Added `AuthGate` (`Source-Code/lib/screens/auth_gate.dart`) displaying a branded Volentra loading indicator while `AuthProvider.initialize()` restores local JSON session state, then automatically routing to `BoardScreen` when authenticated or `WelcomeScreen` when signed out.
Updated `AppRoutes` (`app-routes.dart`) to wire `/board`, real `AuthProvider` login/register/logout actions, and `AuthGate` for `/`; replaced the starter shell in `app.dart` and `main.dart` with `VolentraApp`.
Updated `widget_test.dart` to cover loading state, signed-out routing, and persistent auto-navigation to `BoardScreen`; verified with `flutter analyze` (0 errors, 0 warnings) and `flutter test --no-test-assets` (`+18: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [24b1875] - 2026-12-31 14:46:00 IST

- **Progression**: `5334e0d` --> `ef864bb` --> `24b1875`
- **Old Commit Hash**: `5334e0d`
- **New Commit Hash**: `24b1875`
- **Timestamp (IST)**: `2026-12-31 14:46:00 IST`
- **Commit Message**: `feat(auth): add provider, UserModel, and AuthProvider with JSON storage`

### Progression Summary
Added `provider` (`^6.1.6`) and promoted `crypto` (`^3.0.8`) to a direct dependency in `Source-Code/pubspec.yaml` alongside existing `shared_preferences` (`^2.5.3`).
Created `Source-Code/lib/models/user_model.dart` (`UserModel` with strict JSON serialization and no password fields) and `Source-Code/lib/providers/auth_provider.dart` (`AuthProvider extends ChangeNotifier`).
Implemented local JSON user storage in `SharedPreferences` with salted SHA-256 password hashing, constant-time hash comparison, duplicate email prevention, `rememberMe` session persistence, `initialize`, `register`, `login`, `logout`, and safe recovery from corrupted JSON.
Added unit tests in `Source-Code/test/auth_provider_test.dart`; verified with `flutter analyze` (`No issues found!`) and `flutter test --no-test-assets test/auth_provider_test.dart` (`+6: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [5334e0d] - 2026-12-31 14:40:00 IST

- **Progression**: `1a14d0f` --> `588457f` --> `5334e0d`
- **Old Commit Hash**: `1a14d0f`
- **New Commit Hash**: `5334e0d`
- **Timestamp (IST)**: `2026-12-31 14:40:00 IST`
- **Commit Message**: `feat(auth): add form validators, inline errors, and disabled invalid submit`

### Progression Summary
Added `Source-Code/lib/utils/validators.dart` (`Validators`) with reusable checks for name, email, registration password (length, uppercase, lowercase, digit), login password, confirm password matching, password strength scoring, and boolean validity helpers.
Wired `Validators` into `LoginScreen` and `RegisterScreen` with `AutovalidateMode.onUserInteraction` for immediate inline errors and live form-validity tracking that disables submit buttons until inputs are valid (and terms accepted on registration).
Added unit tests in `Source-Code/test/validators_test.dart` covering all validator functions and edge cases.
Verified with `flutter analyze` (`No issues found!`) and `flutter test test/validators_test.dart` (`+9: All tests passed!`).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [1a14d0f] - 2026-12-31 14:37:00 IST

- **Progression**: `b24d815` --> `62dd963` --> `1a14d0f`
- **Old Commit Hash**: `b24d815`
- **New Commit Hash**: `1a14d0f`
- **Timestamp (IST)**: `2026-12-31 14:37:00 IST`
- **Commit Message**: `feat(nav): configure named routes for welcome, login, and register`

### Progression Summary
Added `Source-Code/lib/app-routes.dart` defining `AppRoutes` with named constants for `WelcomeScreen` (`/`), `LoginScreen` (`/login`), and `RegisterScreen` (`/register`).
Wired working navigation callbacks using `pushNamed` from welcome, `pushReplacementNamed` when switching between login and register (preventing back-stack loops), and safe back handling returning to welcome.
Included `AppRoutes.routes`, `AppRoutes.onGenerateRoute` with a fallback to `WelcomeScreen`, and helper methods (`openLogin`, `openRegister`, `resetToWelcome`).
Verified with `flutter analyze lib/app-routes.dart` (0 errors, 0 warnings, 1 `file_names` info lint for the hyphenated filename).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [b24d815] - 2026-12-31 14:35:00 IST

- **Progression**: `80c2e9b` --> `859b400` --> `b24d815`
- **Old Commit Hash**: `80c2e9b`
- **New Commit Hash**: `b24d815`
- **Timestamp (IST)**: `2026-12-31 14:35:00 IST`
- **Commit Message**: `feat(ui): add RegisterScreen with reusable AppTextField and AppButton`

### Progression Summary
Added reusable Material 3 `AppTextField` (`Source-Code/lib/widgets/app_text_field.dart`) with built-in accessible password visibility toggling and `AppButton` (`Source-Code/lib/widgets/app_button.dart`) supporting `primary`, `tonal`, `outlined`, and `text` variants with loading states.
Added responsive `RegisterScreen` (`Source-Code/lib/screens/register_screen.dart`) using `AppTextField` and `AppButton` for full name, email, password (with live strength bar), confirm password matching validation, terms consent, and login navigation.
Matched Volentra's civic-response theme (`app-theme.dart`) with a single-column mobile layout and a split brand hero panel on wide viewports (`>= 860px`).
Verified all three files with `flutter analyze` (`No issues found!`, 0 errors/warnings/infos).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [80c2e9b] - 2026-12-31 14:32:30 IST

- **Progression**: `412596b` --> `e44001e` --> `80c2e9b`
- **Old Commit Hash**: `412596b`
- **New Commit Hash**: `80c2e9b`
- **Timestamp (IST)**: `2026-12-31 14:32:30 IST`
- **Commit Message**: `feat(ui): add responsive Volentra login screen`

### Progression Summary
Added `Source-Code/lib/screens/login_screen.dart` implementing a responsive Material 3 `LoginScreen` styled with Volentra's civic-response theme (`app-theme.dart`).
Used a single-column scrollable layout on compact viewports and a split two-column layout (brand panel + centered login card) on viewports `>= 860px` wide.
Included email and password fields with validation, `AutofillGroup` support, keyboard focus progression, a password visibility toggle with tooltips, `Keep me signed in` and `Forgot password?` controls, loading state, and **Register** navigation.
Verified with `flutter analyze lib/screens/login_screen.dart` (`No issues found!`, 0 errors/warnings/infos).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [412596b] - 2026-12-31 14:30:00 IST

- **Progression**: `80373ad` --> `ccb1645` --> `bf5fedb` --> `412596b`
- **Old Commit Hash**: `bf5fedb`
- **New Commit Hash**: `412596b`
- **Timestamp (IST)**: `2026-12-31 14:30:00 IST`
- **Commit Message**: `feat(ui): add Volentra welcome screen with shield illustration`

### Progression Summary
Added `Source-Code/lib/screens/welcome_screen.dart` implementing a responsive, accessible Material 3 `WelcomeScreen` styled with the Volentra civic-response theme (`app-theme.dart`).
Included the Volentra brand header with shield mark and readiness badge, a custom `CustomPainter` vector shield illustration (`_VolentraShieldPainter`) adapting to light/dark themes, headline and mission tagline, and trust highlight pills.
Added full-width **Register** (`FilledButton.icon`) and **Log in** (`OutlinedButton.icon`) actions with optional callbacks and SnackBar fallback feedback.
Verified with `flutter analyze lib/screens/welcome_screen.dart` (`No issues found!`, 0 errors/warnings/infos).

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files (including `2026-12-31__14-19-04.log`).
Log contents were not read because `setup/AGENTS.md` still has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [80373ad] - 2026-12-31 14:23:30 IST

- **Progression**: `9942621` --> `80373ad`
- **Old Commit Hash**: `9942621`
- **New Commit Hash**: `80373ad`
- **Timestamp (IST)**: `2026-12-31 14:23:30 IST`
- **Commit Message**: `feat(theme): add Material 3 Volentra civic-response theme`

### Progression Summary
Added `Source-Code/lib/theme/app-theme.dart` with a complete Material 3 light and dark `AppTheme` for Volentra using `package:material_ui/material_ui.dart`.
Defined civic-response color tokens (`AppColors`), semantic status roles (`VolentraSemanticColors`: success, warning, info, critical), 4dp spacing (`AppSpacing`), rounded corner presets (`AppRadii`), and the full Material 3 typography scale (`AppTypography`).
Configured consistent component themes across buttons, inputs, cards, navigation bar/rail, chips, dialogs, bottom sheets, snackbars, search bar, tabs, badges, and form controls.
Verified with `flutter analyze lib/theme/app-theme.dart` (0 errors, 0 warnings, 1 `file_names` info lint); left existing `Source-Code/lib/theme/app_theme.dart` and `app.dart` untouched.

### Keylogger Report
`setup/keylogger/Windows/logs/` contains session log files, with `2026-12-31__14-19-04.log` as the newest log present (alongside `2026-12-31__11-54-45.log` and `2026-12-31__13-21-28.log`).
Log contents were not read because `setup/AGENTS.md` currently has unresolved merge conflict markers with conflicting rules on accessing keylogger logs.
No `.log` files were staged or committed in this checkpoint.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
