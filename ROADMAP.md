# LedgerZero v1 Roadmap

**Goal:** a privacy-first, one-time-purchase envelope budgeting app for Android. It should be good enough that someone tired of YNAB's subscription would pay €29–49 for it.

**v1 scope:** Android only. English and German. Accounts, envelope budget, transactions (manual and quick-add), scheduled transactions, rules, reports, CSV and YNAB import, local database on the phone (no account, no LedgerZero servers, no tracking), app lock, encrypted backup and restore ("Save to…" anywhere, Android backup end-to-end encrypted), sync phone to phone on the same Wi-Fi. The `ios/` project stays in the repository but iOS is not shipped or tested in v1 (see "Later").

**Out of scope for v1:** PDF/OCR import, ML categorisation, Mint import, desktop and web, home-screen widgets. All of these were removed on the `slim-down` branch and remain in `main`'s history if needed later.

---

## Phase 0: Slim down ✅ (done)

- Removed P2P sync, PDF/OCR import, BERT categoriser, Mint migration, desktop and web targets, home widgets, debug screens and leftover generated files (115 files).
- Fixed the build. Raised the SDK floor to 3.12 (needed for private named parameters) and moved SQLCipher to `sqlite3`'s build hook (`hooks.user_defines.sqlite3.source: sqlcipher`).
- Fixed `ios/Runner.xcodeproj`, which had been unparseable since the "Configure iOS app signing" commit. Flutter then auto-migrated the project to iOS 15, SwiftPM and the UIScene lifecycle.
- Fixed "file is not a database" after restarting an unfinished onboarding; factory reset also deletes the `-wal`/`-shm` files.

## Phase 1: Make it trustworthy ✅ (done, except real-device checks)

**Money and data**
- [x] **Money as integer minor units.** Schema v15 converts every REAL money column with `ROUND(x*100)`; entities, DAOs, imports, exports, backups, sync payloads, rules and the NLP parser use `int` (`lib/core/money/`).
- [x] **`BudgetingService` audit.** One budget identity (balances, activity, TBB) with an invariant test (`budget_invariant_test.dart`) and table-driven tests; dates are UTC calendar days.
- [x] **Round-trip tests.** Backup → restore (`backup_restore_roundtrip_test.dart`, plus on-device), CSV export → import (`csv_round_trip_test.dart`), YNAB import tests, undo round trips.

**Security** (the database encryption below was removed in 2026-11: the database is a plain SQLite file in the app's private storage, backups and sync stay encrypted; see docs/SECURITY.md)
- [x] **Fail closed.** The connection refuses to open without a key and checks `PRAGMA cipher_version` (`lib/data/database/sqlcipher.dart`).
- [x] **Raw hex key.** A random 256-bit data key is passed as `PRAGMA key = "x'…'"`.
- [x] **Key handling reviewed.** Key vault with Argon2id (46 MiB, 2 passes) password wrapping, independent recovery key, optional hardware-bound biometric wrap; password change only re-wraps; legacy installs migrate on first login (`lib/services/security/key_vault.dart`, docs/ENCRYPTION.md).
- [x] **Auto-lock locks.** Locking closes the SQLCipher connection and drops the key (`session_provider.dart`); sync pauses while locked.

**Sync**
- [x] **Conflict rule decided and shown.** Last-writer-wins per row by the row's UTC `updated_at`, device-id tiebreak; overwritten local edits appear in Sync settings → conflicts ("keep mine" / "dismiss").
- [x] **Recovery.** Failing change files are quarantined instead of blocking; after a restore the device rebuilds its sync state from the newest snapshot (`sync_rebootstrap.dart`) without duplicating data.
- [x] **Two-device matrix, simulated.** `sync_simulation_test.dart` covers offline edits on both sides, deletes, double edits and bootstrap across simulated devices. The real-device matrix is still open (see below).

**Tests and tooling**
- [x] **Hanging router test fixed**; the suite is green (939 unit/widget tests, `bash tool/check.sh`).
- [x] **Failing tests triaged**; mocks regenerated, stale and AI-noise tests removed, missing tests added.
- [x] **Dependency refresh** (see "Audit fixes" below): `pdf` 3.13.1 without the `image` pin, Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0 with built-in Kotlin, Java 17.
- [x] **Dead code and docs removed.** No `developerMode`, `delta_debug_utils.dart` or removed-feature l10n keys; `PerformanceMonitor` only runs in debug/profile; README and docs rewritten.
- [x] **Integration tests** (onboarding → budget, relaunch/unlock, CSV import, lock; backup/restore; v14 → v17 upgrade) pass on the iOS Simulator and an Android emulator.
- [ ] **Manual smoke test on a real Android phone**, every flow from onboarding to sync (see the real-device list below).

**Exit criteria:** all tests green ✅; money stored as integers ✅; database, encrypted backups and app lock verified on simulator/emulator ✅ and on real phones (open); two-device sync matrix on real devices (open); no crashes across a full manual run (open).

## Audit fixes (2026-10)

A code audit in October 2026 was worked off in eight packages:

1. **Money and schema v15:** integer minor units everywhere, derived balances no longer stored, `updated_at` on every synced table, one formatter for amounts/dates honouring currency, locale and format settings, locale-aware decimal-comma input, UTC storage of dates.
2. **Ledger correctness:** two-way linked transfers, the income/TBB rule, split and delete semantics, atomic move-money, undo/redo, schedules that keep their day of month, deterministic UUIDv5 ids (budget rows, seeded categories, scheduled occurrences), correct YNAB/CSV import, transaction screen split into a controller and form widgets.
3. **Security:** key vault (data key wrapped by password, recovery key, biometrics), fail-closed SQLCipher, backup format v2 (always encrypted), safe exports (CSV formula injection), local-only logs, FLAG_SECURE and app-switcher cover.
4. **Sync v2 (schema v17):** encrypted change files, sync passphrase and manifest, LWW per row, quarantine, snapshot bootstrap, lifecycle tied to unlock/resume/lock.
5. **Presentation and state:** provider consolidation, refresh bugs, notifications, accessibility (semantics on amounts and charts), dead code removed.
6. **Localisation:** every user-facing string in ARB, complete German translation, `de_DE` number/date formats.
7. **Tests:** green suite, no hangs, noise removed, integration tests on simulator/emulator.
8. **Dependencies, builds, docs:** dependency refresh, Android tooling on AGP 9, chart colours from the theme (`ChartPalette`), README and docs rewritten, `DATABASE_SCHEMA.md` generated from the v17 schema.

## Second audit and fix pass (2026-10-18/19)

A second full audit (budgeting, ledger, import/export, backup and sync, security and card capture, UI flows) found about 60 issues; all were fixed on six branches (`fix/budget`, `fix/ledger`, `fix/import`, `fix/sync`, `fix/security`, `fix/ui`) and merged into `main`. The main changes:

- **Budget rules (BUDGETING_RULES.md, ALGORITHMS.md):** money assigned in later months reduces the current month's To Be Budgeted; a category's overspending resets at the month end and is charged to the next month's TBB; starting balances count from the month the account was created; hidden categories leave the budget screen and all month operations; copy/apply/reset confirm and can be undone.
- **Ledger:** quick-add reads dates and amounts correctly ("yesterday" near midnight, German dates, quantities); edits keep the approval state; schedules stop at closed accounts and their end date; transfers must share a currency, net worth is shown per currency; saves only touch rows that changed (so sync keeps the partner's concurrent edits); rules import drops unknown targets; search finds split lines.
- **Import (CSV_FORMAT.md):** strict, scored date-format detection with two-digit years; whole-word header mapping; bank presets with fixtures for Sparkasse, DKB, ING, comdirect, N26, Volksbank, Deutsche Bank and Revolut (preamble, footer, Soll/Haben, encoding); blank and unreadable rows are skipped with a warning; duplicate detection survives rule renames; YNAB import keeps Budget.csv-only categories, tracking accounts and YNAB 4's nested file layout, and warns on a second import of the same export.
- **Backup and sync (SYNC_ARCHITECTURE.md, ERROR_RECOVERY.md):** an interrupted restore is finished at the next start instead of leaving an empty database; restore warns when the backup belongs to the other household member or is older than the tombstone retention; files of an old sync folder are ignored instead of blocking sync; "Skip file" asks the sender for a snapshot; clock skew between phones is reported; factory reset removes the Wi-Fi pairing and sync folders; the device id survives lost preferences.
- **Security and capture (SECURITY.md, CARD_NOTIFICATIONS.md):** every captured notification is booked on its own and failures are logged (warnings and errors are kept in release builds); duplicates across Wallet and the bank app are held; the app lock stays on after a transient prompt error; KeyStore and database-open failures offer Retry before Reset; onboarding keeps an existing database.
- **UI:** literal routes before `:id` (reorder groups), budget currency chosen with the first account and derived from the device locale, Settings defaults applied in the transaction form, one locale for text and numbers, no spinner flash on writes, shorter onboarding (first account is the last step), settings reachable from every tab.

Follow-up (2026-10-19): **automatic backups** (BACKUP_AND_EXPORT.md 1b). Once a day, at start or resume, the app writes an encrypted backup under the backup password chosen when the feature was turned on, into the app's external files folder (last 7 kept), and lists them for restore. They answer a KeyStore that loses the database key (the reset keeps them); they do not replace an off-phone copy.

Follow-up (2026-10-19): **the automatic month fill waits for the money** (BUDGET_INTERACTIONS.md "Filling a new month"): a new month is only filled once To Be Budgeted covers the amounts, so it never starts in the red; until then the budget screen shows what is missing, with Fill anyway and Not now, and fills by itself when the salary arrives.

Still open from that audit: a hybrid logical clock for sync (clock skew is only reported), a rename-merge when two phones with existing data join, "mark as transfer" on the CSV review screen, and Settings > Currency can still be changed while on-budget accounts exist in another currency. The real-device checks below remain.

## Third review and fix pass (2026-11-03)

An external audit was checked claim by claim against the code; about two thirds held up (an interrupted restore, a stalled sync behind a quarantined file and `releaseFromCategory` were not real problems; credit cards as negative accounts and alerts for the current month only are documented behaviour). Everything real was fixed on six branches (`fix/budget-math`, `fix/reports`, `fix/app-shell`, `fix/forms`, `fix/small`, `fix/engine`) and merged into `main`:

- **Budget (BUDGETING_RULES.md, ALGORITHMS.md):** money budgeted in a later month only reduces an earlier month's To Be Budgeted by the part that money arriving in the later months does not cover (`Held(M)`), so past months no longer go negative after normal budgeting and the leftover offer survives budgeting the current month; "last month budgeted" never copies a negative budget; the amount calculator keeps every fraction digit of an operand (100 × 1.125 = 112.50).
- **Reports:** one definition of spending for the dashboard, spending by category, trends, income vs expense and top payees (no transfer legs, refunds netted per category, uncategorised outflows included); net worth history counts only the budget currency (with a note for the others), dates starting balances and does not drop on transfers to the partner's personal accounts; budget vs actual compares whole months; the "." decimal setting no longer corrupts "Mio."/"Mrd.".
- **App shell:** one router for the app's life and no notification prompt before onboarding is complete (the onboarding bounce below); every entry point, including `main_production.dart`, shows the start-up error screen; factory reset signs out of Google and rebuilds the sync state.
- **Forms:** scheduled transactions have an Outflow | Inflow choice; quick add debounces parsing, ignores stale parses, cannot book twice, scrolls with the keyboard and matches misspelt payees word by word; the split editor shows the remaining amount.
- **Small fixes:** category and account colour and icon are saved and shown; a payee's auto category and default account can be set back to None; rule actions Mark cleared/approved can be added; YNAB CSV import recognises German account names; category CSV round trips keep names starting with = + - @.
- **Engine (RULES.md, CARD_NOTIFICATIONS.md, SYNC_ARCHITECTURE.md):** "Apply rules to all" keeps reconciled rows in their account, refuses cross-currency moves and categories on off-budget rows, and reads its lookups once (about 820 queries → 6 for 420 rows); an index on `transactions(parent_transaction_id)` is created on open without a schema bump (a bump would stall sync until both phones update); card capture books a second same-amount purchase at another merchant and tells the user about held duplicates; "Keep mine" on a delete conflict deletes the way the app does instead of failing on foreign keys.

Still open from that review: concurrent budget moves on two phones sync as absolute cell values (last writer wins per category), the v20 personal-balance triggers recompute per row on large imports, and the onboarding fix needs a run on the emulator before the item below can be ticked.

## Fourth audit, fix pass and plain database (2026-11-10)

A fourth audit (seven reviewers: budget, ledger, import/export/reports, sync/backup, security and card capture, UI flows, release engineering) found about 65 issues, 15 of them high. All were fixed on branches `fix4/capture`, `fix4/sync`, `fix4/import`, `fix4/ledger`, `fix4/shell` and `fix4/release`, merged into `fix/fourth-audit`. The owner then decided to drop the encrypted database (`fix4/noencrypt`). The main changes:

- **Card capture (CARD_NOTIFICATIONS.md):** a notification is booked only with a positive payment signal. Incoming money is an inflow; declined payments, balances, summaries, price alerts and promotions are not booked; unclear wording waits for the user. Repeat purchases are booked; pre-authorisations are marked, replaced or released; lists of payments are split per line. Home and Settings show when capture stopped or held payments back; the native store survives transient KeyStore errors.
- **Sync and backup (SYNC_ARCHITECTURE.md, DELTA_SCHEMA_MIGRATION.md):** captured changes and deletes survive provider None, Disconnect and reconnect; rows moved into a personal account leave the partner's phone; foreign-key repairs propagate; a second phone's schedule catch-up no longer undoes an edit, delete or skip; change files are gated on `SyncSchema.syncVersion`, not the database schema, so a schema change that touches no synced table does not stall sync; the "update the app" state shows on Home and as a notification; automatic on-phone backups no longer silence the off-phone backup reminder; Wi-Fi sync refuses bad requests before reading their body and binds requests to the recipient.
- **Import and export (CSV_FORMAT.md, YNAB_MIGRATION.md):** debit/credit column pairs, same-amount-within-4-days possible duplicates, unknown accounts never fall back to the first account, Revolut reverted rows and fees, headerless files, more date shapes, analysis off the UI thread, "Undo last import" for CSV; YNAB "Assigned" column, tab-separated files, ZIP files (export and YNAB 4), unknown currency symbols, tracking-account detection; export writes `Group: Category` and offers a semicolon/BOM variant for German Excel.
- **Ledger and forms (TRANSACTION_LIFECYCLE.md, RULES.md, PAYEE_MANAGEMENT.md):** income defaults to To Be Budgeted and can always be cleared; one draft and unsaved-changes model for the edit forms; closed accounts take no new bookings; payee Next keeps the typed name; rule conditions offer only the operators their field evaluates; payee rename/merge keeps rules matching; Undo is offered after the changes it records; stable same-day order; the account screen pages its list.
- **Budget and app shell (BUDGETING_RULES.md, BUDGET_INTERACTIONS.md):** starting balances by the local calendar month; a deleted auto-fill template no longer blocks a waiting month; the budget row shows amounts in full at 360 dp; notification taps open on top of Home; factory reset offers a backup and needs a typed word; dates follow the app language by default; the notification permission is asked when first needed.
- **Release engineering:** a production release without the upload key fails; the pairing scanner uses ZXing instead of Google ML Kit (no telemetry in the APK); About screen with version, licences and support; the diagnostic log has a device header; the unused `ledgerzero://` scheme is gone.
- **Plain database (SECURITY.md, ENCRYPTION.md, BACKUP_AND_EXPORT.md §7):** SQLCipher, the device key, the master-password and legacy-unlock code and the v1–v19 upgrade steps are removed; the database is a plain SQLite file in app-private storage, open from start-up, behind the optional app lock. Backups and sync files stay encrypted. Google cloud backup is empty; a phone-to-phone transfer (Android 9+) moves the budget, and a transferred install gets a new sync device id. v20 is the schema baseline; older databases and backups are refused.

Not done in this pass: encryption of sync and backup files off the UI isolate (needs a measurement on a phone), a per-revision cache for the budget recompute, and YNAB "Starting Balance" rows showing as first-month income in reports (balances and To Be Budgeted are correct).

## Large screens: tablets and foldables (2026-12-02)

For Google Play's adaptive quality standard (Tier 3 mandatory for new apps and updates from April 2027, Tier 2 for the large-screen badge). On branch `feat/adaptive-layout`; details, what is visible on a phone and the device checklist are in [docs/PLATFORM_SPECIFICS.md](docs/PLATFORM_SPECIFICS.md#large-screens-tablets-foldables-split-screen).

- [x] Navigation rail from 600 dp, the bottom bar below; the page keeps its state across the switch.
- [x] Every screen is one centered column of at most 800 dp (Reports 860) and scrolls on short and small windows; dialogs and snack bars keep a sensible width.
- [x] Mouse and keyboard: right click and the menu key for the long-press actions, Delete on a transaction, keyboard and mouse reordering, Esc goes back through the unsaved-changes guards and never under the app lock, Ctrl+1 to 5 for the tabs.
- [x] Tests at phone, landscape, split-screen, foldable and tablet sizes; the real screens rendered at those sizes and looked at.
- [ ] A run on an Android tablet or foldable (emulator or device), with a hardware keyboard and a mouse: nothing was run on a device.
- [x] Foldable and tablet store screenshots (the foldable set is required with the listing from April 2027): in `../StoreScreenshotKit/examples/ledgerzero/out_large/`, rendered from the demo app without a device. Redo them once the layout has run on a real tablet or foldable and before upload if the UI changed.
- [ ] List + detail for Accounts on expanded widths (left out of the first pass).
- [ ] iOS (iPhone Duo, iPad): out of scope while v1 is Android only.

## Phase 2: Design and UX (about 2–3 weeks)

The app still looks like default Material 3 with a teal seed colour. The design is what makes people pay, so this phase matters as much as Phase 1.

- [ ] **Pick a visual identity:** typeface with tabular figures for amounts (done: Inter, tabular amounts), tonal surfaces and coloured category/Settings icons (done); app icon (adaptive, themed, round), notification icon and launch screen (done, `tool/icons/generate_icons.py`); still to do: a palette that isn't stock Material.
- [x] **Budget screen first.** Clear TBB banner, fast assignment, readable over/under states, good month navigation (UI refresh 2026-11: month in the app bar, status chip, one-line 56 dp rows).
- [ ] **Transaction entry in under 5 seconds.** Make quick-add the default entry path, payee and category autocomplete up front. (The 1,588-line form screen is already split into `form/` widgets and a controller.)
- [ ] Rework Home/Dashboard, Accounts and Reports once the budget screen sets the visual language.
- [ ] **Onboarding:** from install to the first budgeted euro in under 2 minutes.
- [x] **Localisation:** all strings in ARB, German complete, `de_DE` formats (audit package 6).
- [ ] Accessibility: contrast checks exist for the themes and chart palette, screen-reader labels on amounts and charts are done; still to do: a full TalkBack pass and 48dp touch targets everywhere.
- [x] Semantic colours come from the theme (`AppSemanticColors`, light and dark, contrast-tested).
- [ ] Empty, loading and error states on every screen (a shared `LoadErrorView` exists; not every screen uses it yet).

**Exit criteria:** every screen redesigned. Screenshots good enough for the Play Store. A new user can set up a budget without help.

## Phase 3: Ship (about 1–2 weeks)

- [x] **Monetisation (code):** free download plus a one-time "LedgerZero Pro" unlock through Google Play Billing (`in_app_purchase`, no RevenueCat, no server). Pro: Wi-Fi sync, card notification capture, PDF reports, budget templates and the automatic fill, rules; everything else is free. Restore purchase, offline unlock, refunds lock it again, a development-build switch (docs/PRO.md).
- [ ] **Monetisation (Play Console):** create the in-app product `ledgerzero_pro` once a build is on a testing track, set the price, optionally Family Library, licence testers, and test buy/cancel/pending/restore/refund on a phone (docs/PRO.md).
- [ ] Store setup: application IDs, release keystore and `android/key.properties`, Play Console listing in EN and DE, screenshots, and a short video.
- [x] Privacy policy, terms of use and imprint in the app (EN, DE) and as web pages (`tool/legal/build_pages.py`); in-app rating prompt; automatic versioning (`tool/release.sh`); see docs/RELEASE.md.
- [ ] Privacy (owner): fill in `assets/legal/publisher.json`, have the legal texts checked, host `build/legal/`, the Play data-safety form, and a working support email/domain (`support@ledgerzero.app` is referenced; confirm you own it).
- [ ] Opt-in crash reporting or a "send diagnostic log" button (the local, opt-in error reporter exists).
- [ ] Closed beta with 10–20 testers (Play internal testing), recruited from r/ynab, r/Finanzen and r/personalfinance. Iterate for 1–2 weeks.
- [ ] Launch.

## Android-only, invisible encryption and Wi-Fi sync (2026-10)

- [x] v1 is Android only; iCloud sync and backup removed (ios/ kept for later).
- [x] Wi-Fi sync between paired phones (a household sharing one budget): QR pairing, signed local HTTP exchange of the encrypted change files, UDP discovery (docs/SYNC_ARCHITECTURE.md, "Local Wi-Fi").
- [x] No master password: the database key is kept by the Android KeyStore (flutter_secure_storage) and the database opens at every start, also behind the app lock. App lock = fingerprint/face/device PIN (BiometricPrompt), a UI gate; auto-lock locks only the UI. Older installs unlock once with the password, recovery key or biometrics and move the key (docs/ENCRYPTION.md). Sync and backups stay end-to-end encrypted. (Superseded 2026-11: no database key and no encrypted database any more; see docs/SECURITY.md.)

## Wi-Fi-only sync and Android backup (2026-11)

- [x] Google sign-in and Drive sync removed: sync is Wi-Fi only (the two phones sync when both are on the same Wi-Fi with the app open); a stored Drive provider reads as "None". The engine, transport interface and change-file format are unchanged. `google_sign_in`, `extension_google_sign_in_as_googleapis_auth`, `googleapis`, `googleapis_auth` and the direct `http` dependency are gone; the merged manifest has no Google sign-in or Play services component left.
- [x] Backup files leave the phone through "Save to…" (the system create-document picker: a folder, a USB stick, a cloud app) or the share sheet; either counts for the backup reminder.
- [x] Android cloud backup on, end-to-end encrypted only (`disableIfNoEncryptionCapabilities` on 12+, `requireFlags="clientSideEncryption"` on 9–11, nothing on 7–8.1): the database with its WAL and the preferences. The WAL is checkpointed when the app goes to the background; a restore is handled like a transfer (new sync device id, sync rebuild). The Backup screen explains Android backup and notes a database above 20 MB (25 MB quota; a four-year household measured 19.5 MB).

## Follow-ups

**Real-device verification** (cannot be done on simulators/emulators)
- [ ] App lock on real phones: fingerprint, face and PIN/pattern prompts (Pixel 8, Xiaomi), auto-lock, and removing the screen lock turning the app lock off.
- [ ] FLAG_SECURE on Android.
- [ ] `flutter_secure_storage` 11 on a real phone: automatic-backup password and Wi-Fi pairing kept across restarts; after a KeyStore reset they are forgotten and asked for again, the app starts normally.
- [ ] Moving to a new phone with Android's device-to-device transfer (two real phones, Android 12+ and one on 9–11 if available): budget and settings arrive, the new phone gets its own sync device id and both phones keep syncing; Wi-Fi pairing, card notifications and the automatic-backup password are set up again.
- [ ] Android cloud backup on a real phone with a screen lock (Android 12+ and 9–11 if available): `adb shell bmgr backupnow com.ledgerzero.app` succeeds, uninstall and reinstall restores the budget and settings, the restored install gets a new sync device id and rebuilds its sync state with the partner's phone; without a screen lock nothing of the app is uploaded; a new phone set up from the cloud backup gets the budget; the 25 MB quota is not hit by a realistic database (logcat "Transport quota exceeded"); "Save to…" into Drive/Dropbox/USB works.
- [ ] Restore of a backup on a real phone (plain database file swapped in, app reopens it without a restart).
- [ ] Argon2id time (46 MiB, 2 passes) for the sync passphrase and backup password on a mid-range Android phone stays under ~1.5 s.
- [ ] Wi-Fi sync on two real phones on a real home router: QR scan, discovery (routers that block broadcasts or client-to-client traffic), Xiaomi battery saver, merging the second phone's existing data.
- [ ] Notification delivery: scheduled-transaction reminders and sync-failure notifications on Android (permissions, exact vs. inexact alarms, tap routing).
- [ ] Card notification capture with real bank apps (Sparkasse, ING, DKB, N26, Revolut, Google Wallet, ...): collect anonymised notification texts, add them as parser test cases, and check that the listener survives reboots and vendor battery savers (Xiaomi/MIUI).

**Engineering**
- [ ] Riverpod 3 migration (app-wide; `flutter_riverpod` stays on 2.6).
- [ ] `go_router` 18 together with the move to the unbundled `material_ui`/`cupertino_ui` packages.
- [ ] `csv` 7+ (rewritten parser); re-run all import fixtures.
- [ ] Third-party Android plugins still use deprecated Groovy DSL syntax (Gradle 10 will remove it) and `android.newDsl=false`; update when the plugins do.

**Product**
- [ ] Credit-card payment categories (YNAB-style handling of card spending and payments).
- [ ] Off-budget accounts, next step: import YNAB tracking accounts as off-budget accounts instead of skipping them (their on-budget transfer legs could then stay real transfers with YNAB's category).
- [ ] Goals UI (goal types and targets exist in the data model; the `underfunded` auto-assign rule and the budget row's underfunded icon wait for it).
- [ ] Double-import protection for the YNAB import (a second import of the same export duplicates all transactions; e.g. store YNAB ids / a file fingerprint and skip known rows).
- [ ] CSV import: skip preamble lines above the header, separate debit/credit columns, tab-delimited files.
- [ ] Accessibility: move keyboard/screen-reader focus to the first invalid field on validation errors (today `FormUtils.focusFirstError` only scrolls it into view, and only in the transaction and account forms).
- [x] Budget templates: save, apply and delete exist in the budget screen's month menu (renaming a template is not supported).
- [x] Card notification capture (Android): watched bank/card apps, encrypted queue until unlock, captured payments booked as unapproved transactions (docs/CARD_NOTIFICATIONS.md).
- [ ] Onboarding restarts from the "Your data, your device" slide when the POST_NOTIFICATIONS prompt appears right after the recovery-key step (seen twice on the Android 16 emulator, 2026-10-17; the third run, with the permission already granted, went through). The prompt itself is wrapped in `ExternalUiGuard`; cause found 2026-11-03: the router was rebuilt when the security step set the session unlocked, sending the user back to `/onboarding`, while the notification prompt fired at the same moment. Fixed (one router for the app's life, prompt only after onboarding); still to confirm on the emulator.
- [ ] Bank CSV presets for the major German banks (Sparkasse, ING, DKB, N26, Comdirect).
- [ ] German keywords for the natural-language parser: only a handful of German category/income keywords and relative day words ("gestern", "heute", ...) exist; Chrono parses English date phrases only, and the keyword map only matches the seeded category names.

## In parallel: validate demand (start now)

- [ ] One-page landing site: "YNAB-style budgeting. Pay once. Your data never leaves your phone." Add an email waitlist.
- [ ] Post about it (not an ad, a "would you use this?") in r/ynab, r/Finanzen and r/selfhosted alternatives threads.
- [ ] Go/no-go signal before Phase 3: about 200+ waitlist sign-ups or strong qualitative pull. If it's silent, revisit positioning before spending time on store work.

## Later (v1.1+)

iOS app (the Flutter code and `ios/` project are kept; card notifications there would need an "Add transaction" App Intent for the Shortcuts Transaction automation, Apple Wallet, iOS 17+). Home-screen and lock-screen widgets (respecting privacy and app lock). macOS app. Shared household budgets.
