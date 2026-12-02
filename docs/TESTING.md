# Testing

LedgerZero has three test layers. The first two run on the host in about a
minute; the third needs an Android emulator (v1 is Android only).

| Layer | Where | Runs on | Command |
|-------|-------|---------|---------|
| Unit and real-database tests | `test/` (domain, data, database, services, core) | host | `flutter test` |
| Widget tests | `test/` (presentation, app, accessibility, l10n, ui) | host | `flutter test` |
| Performance guards (tag `perf`) | `test/performance/` | host | `flutter test --tags perf --run-skipped` |
| On-device integration tests | `integration_test/` | Android emulator | see below |

`bash tool/check.sh` is the local quality gate: it checks that the generated
localisations are up to date with no untranslated messages, runs
`flutter analyze`, runs `flutter test` (perf tests skipped) and prints a
summary. `bash tool/check.sh --perf` also runs the perf guards. The host
suite currently has about 2,450 unit and widget tests.

## Device rule

Integration tests install the app and **wipe its data** (preferences,
KeyStore-protected entries, the database file). Run them only on an
Android emulator, and always name the device with `-d`.
Never run them on a physical phone that holds real data.

## Unit, real-database and widget tests

```bash
flutter test                                   # everything except perf
flutter test test/domain/undo/                 # one folder
flutter test test/database/migration_test.dart # one file
```

Principles:

- **Real database over mocks.** Anything that touches data runs against an
  in-memory drift database (`test/helpers/test_database.dart`,
  `TestDatabase`), which seeds the default categories and exposes the real
  repositories and services. Mocks (`test/mocks/`, generated with
  `@GenerateNiceMocks`) are kept for widget tests that only need a few canned
  answers and for platform boundaries (connectivity).
- **The budget invariant.** `expectLedgerInvariant` in
  `test/domain/services/ledger_test_helpers.dart` asserts
  `SUM(category available) + To Be Budgeted == SUM(account balances)` for a
  month. Tests that change the ledger call it (undo/redo, deletions,
  migrations, imports, backup/restore). `seedSampleLedger` writes a small
  but complete ledger (income, transfer, split, credit card, budgets) and
  `ledgerFingerprint` captures what a user sees of it (balances, available,
  TBB) for before/after comparisons.
- **Fast crypto.** Production key derivation (Argon2id) is too slow for unit
  tests. Code that derives keys takes injectable KDF parameters; tests pass
  `fastKdf()` from `test/helpers/security_fakes.dart`, together with
  `InMemorySecureStore` (its `readError` simulates a KeyStore that lost
  its key) and `FakeAppLockAuthenticator`. Widget tests that pass the lock
  screen call `mockAppDirectories()` (`test/helpers/app_directories.dart`):
  the lock screen looks for the database file at start-up.
- **No wall-clock waits.** Widget tests use fake time (`tester.pump`). Drift
  stream queries start a zero-length timer when their last listener goes
  away, and `AppDatabase.close()` waits for it: unmount the widget tree and
  pump once *before* closing the database, or the test hangs until it times
  out (see `dbTestWidgets` in the screen tests and `unmount` in
  `test/presentation/router/app_router_test.dart`).

- **Window sizes.** A widget test runs at 800 x 600, which is the medium
  width class (navigation rail). `test/helpers/window_size.dart` has
  `setWindowSize(tester, size)` and `TestWindows`: phone 360 x 780, phone
  in landscape 780 x 360, a small split-screen window 400 x 320, the
  foldables 802 x 802 and 1024 x 768, tablets 1024 x 640 and 1280 x 800.
  Every screen has an `adaptive_*_test.dart` next to its other tests: no
  exception at any size in `TestWindows.all`, the content column capped
  and centered at tablet size, a resize in the middle (the same State
  object, scroll offset and typed text afterwards), 200 % text.

### Looking at the screens without a device

`test/tool/adaptive_shots_test.dart` boots the whole app with the demo
household (`lib/demo/`) and saves the tabs and 26 further screens as PNGs
at each window size, with the app's font and real shadows. It is skipped
unless `SHOTS_OUT` is set:

```bash
flutter test test/tool/adaptive_shots_test.dart --update-goldens \
  --dart-define=SHOTS_OUT=/absolute/folder \
  --dart-define=SHOTS_SIZES=tablet,fold11,phone   # optional; default: all
  # also: SHOTS_THEME=dark, SHOTS_RATIO=2
```

It prints the exceptions (overflows) it met per screen. One symbol in the
user guide comes out as a box: the app's font lacks it and tests have no
fallback font. There is no status bar. Rendering the phone size on two
commits and comparing the files shows whether a change is visible on a
phone.

`test/tool/store_shots_test.dart` is the same idea for the large-screen
store screenshots: the dark theme at three pixels per dp, 24 dp left free
for a status bar, the five screens of the set at 802 x 802, 1024 x 768,
960 x 600 and 1280 x 800, and two phone-shaped captures for the foldable's
outer screen. Both scripts start the app through
`test/tool/demo_app_harness.dart`.

```bash
K=../StoreScreenshotKit/examples/ledgerzero
flutter test test/tool/store_shots_test.dart --update-goldens \
  --dart-define=SHOTS_OUT=$(cd $K && pwd)/raw_large
(cd $K && python3 render_large.py)     # writes out_large/ and checks sizes
```

Text that the app paints itself (`TextPainter` in the charts) must name
the app's font (`AppTextStyles.fontFamily`): painted text inherits no
style, and without a family it is drawn in the phone's font on a device
and as boxes here.

What is covered where (main areas):

| Area | Tests |
|------|-------|
| Budget maths, goals, auto-assign, templates | `test/domain/services/budgeting_*_test.dart`, `budget_invariant_test.dart` |
| Transactions, transfers, splits, reconcile | `test/domain/services/transaction_service*_test.dart` |
| Undo/redo of every recorded action | `test/domain/undo/undo_round_trip_test.dart` |
| Deleting categories, groups, accounts, payees with dependants | `test/domain/services/{category,account,payee}_service_test.dart` |
| Schema baseline v20 (no upgrades from older schemas) | `test/database/migration_test.dart` |
| Database file: plain SQLite, start-up check (missing, damaged, too old), interrupted restore | `test/data/database/connection_test.dart` |
| Start-up, app lock, onboarding, reset | `test/presentation/screens/security/security_flows_test.dart` |
| Crypto (Argon2id, PBKDF2, AES-GCM), password policy | `test/services/security/` |
| Backup format, backup -> restore round trip, automatic backups, moved installs | `test/services/backup/` |
| CSV export -> import round trip, bank formats, YNAB import | `test/services/csv/`, `test/services/import/` |
| Sync format v2, conflict resolution, multi-device simulation | `test/services/sync/` |
| Router gates (onboarding, lock, deep links) and app boot | `test/presentation/router/`, `test/app/` |
| Screens and widgets | `test/presentation/` |
| Large screens: rail, content width, resize, keyboard and mouse | `test/**/adaptive_*_test.dart`, `test/app/escape_back_test.dart` |
| Localisation completeness, German layout, hard-coded text, no claims of an encrypted database or a master password | `test/l10n/` |

### Schema migration tests

The schema dumps live in `drift_schemas/`; the helpers in
`test/database/generated_migrations/` are generated from them. After a schema
change:

```bash
dart run drift_dev schema dump lib/data/database/database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/database/generated_migrations/
```

then add the new version to the migration tests (see the header of
`test/database/migration_test.dart` for one manual rename the generator
needs). v20 is the baseline: the dumps and helpers of older schemas were
removed together with their upgrade steps, so the first new step is
v20 -> v21.

### Mocks

Mocks are generated by mockito. After changing a `@GenerateNiceMocks`
annotation (shared ones are in `test/mocks/`):

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Performance guards

The `perf` tag (configured in `dart_test.yaml`) marks a few tests that check
generous time budgets on large data sets (10,000 transactions: budget
calculation, backup, transaction list rendering). They are skipped
by default so the normal suite stays fast and deterministic. They catch an
accidental N+1 query or full-table loop; they are not benchmarks.

```bash
flutter test --tags perf --run-skipped
```

## Integration tests (on an Android emulator)

The on-device set is deliberately small; everything that can run on the host
does. Each test exercises something the host cannot: the real Keystore
(secure storage), the SQLite build that ships in the app, real file paths
and the full app widget.

| File | What it covers |
|------|----------------|
| `integration_test/app_flow_test.dart` | First launch: onboarding with the app lock on, first account, a transaction, money assigned in the budget. Relaunch: the database opens behind the lock screen, a cancelled prompt keeps the app locked, a successful one shows the same data, a CSV file is imported through the import screens, "Lock now" returns to the lock screen while the database stays open. |
| `integration_test/backup_restore_test.dart` | Encrypted backup and restore of the database on the device. |

`integration_test/helpers.dart` starts the real `MyApp` with real storage and
wipes the app's data before and after the flow. The system prompt of the
app lock (fingerprint, face or screen lock) cannot be driven on an
emulator; the tests answer it with `ScriptedAppLock`, so the real prompt is
covered only by manual testing on a phone.

### Android emulator

The Android app has product flavors, so the flavor is required:

```bash
export JAVA_HOME="/path/to/Android Studio.app/Contents/jbr/Contents/Home"
export ANDROID_HOME=/path/to/Android/sdk
$ANDROID_HOME/emulator/emulator -avd <avd-name> -no-snapshot-save &
flutter devices                            # note the emulator-55xx id
flutter test integration_test/app_flow_test.dart \
  integration_test/backup_restore_test.dart \
  integration_test/schema_upgrade_test.dart \
  --flavor development -d emulator-5554
```

Each file is built and installed separately (about 20-60 s per file). The
Android build needs Java 17 (the JetBrains Runtime bundled with Android
Studio works).

Last verified: all three files passed on an Android emulator (AVD `Medium_Phone_API_36.1`, `--flavor development`).

## Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```
