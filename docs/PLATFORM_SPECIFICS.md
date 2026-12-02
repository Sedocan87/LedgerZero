# Platform-Specific Behaviors and Configurations

This document outlines the platform-specific implementations, configurations, and behaviors for LedgerZero. v1 supports **Android** only.

## Large screens: tablets, foldables, split screen

Added 2026-12-02 on `feat/adaptive-layout`, for Google Play's adaptive
quality standard (Tier 3 "adaptive ready" is mandatory for new apps and
updates from April 2027; Tier 2 earns the large-screen badge). The method
and the store's rules are written up in `../AdaptiveAppKit` (next to this
repository).

Nothing locks the orientation or blocks resizing, and the Android activity
is not recreated on rotate, fold or resize (`configChanges` in the
manifest), so the work is layout and input.

### The rules every screen follows

- **Layout follows the space a widget gets**, measured where it is
  (`LayoutBuilder`), never the device, the platform or the orientation.
  Width classes (`WindowWidth`, `lib/presentation/widgets/common/adaptive.dart`):
  compact below 600 dp, medium 600 to 839, expanded from 840.
- **Navigation**: the five tabs are the bottom bar below 600 dp and a
  navigation rail at the start side from 600 dp
  (`ScaffoldWithNavBar`). The page keeps its State when the window crosses
  600 dp: one tree in both layouts, the page under a key, only the bar
  switching. The rail's tabs start 5 dp lower than `NavigationRail` puts
  them, so the first icon is on the line of the tab's title and not in the
  window's corner where nothing is above the rail. With the rail the tab page receives the bottom inset, so tab
  lists add `.plusSafeBottom(context)` to their padding.
- **Content width**: one column of at most `kContentMaxWidth` (800 dp),
  centered. A scroll view takes the gutter into its padding
  (`ContentWidthBuilder`), so the gutters scroll and the scrollbar stays at
  the window's edge; content that does not scroll uses `ContentWidth`.
  A tab's app bar lines up with the column (`ContentAlignedAppBar`), a
  floating action button sits at the column's corner
  (`ContentEndFloatFabLocation`). Deliberate exceptions: Reports is 860
  (`kReportsMaxWidth`); onboarding, the lock screen and the YNAB import's
  steps are narrower (560 / 400); empty states keep their 300 to 360.
- **Dialogs** are capped at 560 dp in the theme; long ones are
  `scrollable`. **Snack bars** are 560 dp wide from 600 dp (`WindowTheme`).
  Bottom sheets keep Material's 640 dp.
- **Short windows** (a phone in landscape, 780 x 360; a small split-screen
  window, 400 x 320): everything scrolls instead of overflowing. The
  account page lets its chart scroll away when the rows would get less
  than 180 dp; the pairing QR code is always whole on screen and moves
  beside or above the text.
- **Below 600 dp the app looks as before.** Checked by rendering 31
  screens at 360 x 780 and 30 at 400 x 320 before and after: 55 of 61
  images are identical pixel for pixel; of the other six, three only show
  the two legs of a same-day demo transfer in the other order, two show a
  scheduled row that now ellipsizes instead of overflowing, and one shows
  the YNAB start page that no longer overflows at 400 x 320. Known small
  differences that those captures do not show are listed below.
- Mouse and keyboard: see [ACCESSIBILITY.md](ACCESSIBILITY.md#keyboard-and-focus).

### Visible on a phone

- Hover, focus and splash highlights now show on the amount calculator's
  keys and on the income line of the To Be Budgeted block (they were
  painted under an opaque background).
- Colour swatches in the account form are 48 dp targets with a focus ring:
  each sits 4 dp further in, the row is 8 dp taller.
- The full-screen forms and the account page end their scroll above the
  system navigation bar instead of under it. So do the three reorder
  lists (category groups, categories, rules; a `ReorderableListView` adds
  no inset by itself) and the Settings pages that set their own padding.
- The drag handle of a reorder row is named "Reorder" for screen readers.
- On an account page with a card payment block and very little height the
  header scrolls away with the rows.
- The filter sheet and the payee picker stay above the on-screen keyboard.
- After the app lock is passed, the keyboard focus returns to where it
  was (a text field that was being edited shows the keyboard again).
- Esc on a hardware keyboard at a tab's first page does nothing (Android
  used to turn it into Back, which left the app).
- Enter in Quick add (hardware keyboard), in the payee rename field and in
  the rule condition dialog submits.
- The labels painted into the bar and line charts (amounts, months,
  category names) are in the app's font, Inter. They named no font and
  fell back to the phone's (Roboto).

### Not done

- **List + detail** (two panes on expanded widths). Candidates are
  Accounts -> account page and Transactions -> edit; both detail routes sit
  on the root navigator and would move into their branch
  (`StatefulShellRoute` with `navigatorContainerBuilder`, available in the
  pinned go_router 17.5).
- **iOS** (not shipped in v1): iPhone Duo and iPad were not looked at.
- Store screenshots for a desktop window (the app is not offered on Chromebooks) and for iPhone Duo.
- Tier 1 (tabletop posture, multi-instance) and content zoom.
- A second column on wide windows for Home, Budget or Reports.

### Store screenshots for foldables and tablets

Made 2026-12-02, in `../StoreScreenshotKit/examples/ledgerzero/out_large/` (not in this repository, like the
phone set): `fold/` (one 1:1 at 2160 x 2160, three 4:3 at 2400 x 1800, the outer screen at 1080 x 1728),
`tablet7/` (five at 1920 x 1080) and `tablet10/` (five at 2560 x 1440). English, dark theme, the phone
set's "Night ledger" look and captions. `test/tool/store_shots_test.dart` draws the demo app at each window
size (no device); `render_large.py` in the kit adds captions, frames and the status bar and checks every file
against the store's rules. To redo them after a UI change, see [TESTING.md](TESTING.md).

### What was verified, and how

- `flutter analyze`: no issues. `flutter test`: 2,453 tests pass (2,097
  before), among them 23 `adaptive_*_test.dart` files that pump every
  changed screen at 360 x 780, 780 x 360, 400 x 320, 802 x 802,
  1024 x 768 and 1280 x 800, check the cap and centering, resize in the
  middle (same State, scroll offset and typed text), 200 % text, right
  click, the menu key, Delete on a row, keyboard reordering and Esc.
- Rendered and looked at: every tab and 26 further screens at 1280 x 800,
  1024 x 768, 1024 x 640, 802 x 802, 800 x 1280 and 780 x 360
  (`test/tool/adaptive_shots_test.dart`, see [TESTING.md](TESTING.md)).
- **Not run on any Android device or emulator**, and not on a simulator.

### Still needs a device

- [ ] Android tablet and foldable (1:1 and 4:3): rail from 600 dp; fold,
      unfold, rotate and split screen keep the open screen, its scroll
      position, typed text and an open sheet; nothing overflows in a small
      window; the rail under a status bar, a cutout and 3-button
      navigation in landscape.
- [ ] Hardware keyboard and mouse: Tab reaches every control with a
      visible focus; Esc goes back and asks before discarding; Esc on the
      lock screen does nothing to the app below; Ctrl+1 to Ctrl+5; right
      click on a transaction and a budget row; Delete on a transaction;
      Alt + arrows in the reorder lists; Enter in Quick add does not fire
      from the on-screen keyboard.
- [ ] Mouse: dragging To Be Budgeted onto a budget row, dragging a
      reorder handle, dragging the CSV preview table sideways.
- [ ] Wi-Fi pairing: the smaller QR code of a short window (184 to 224 dp)
      still scans from the other phone; the scanner's camera view on a
      tablet and in split screen.
- [ ] The app lock in split screen (locks when hidden, not when only
      unfocused).

### Adaptive widgets
- The app uses Material Design 3 widgets.
- **Font scaling**: text-heavy areas use scrollable containers so larger system text sizes do not break the layout. See [ACCESSIBILITY.md](ACCESSIBILITY.md).

## Locale, language and currency

* **App language**: `resolveAppLocale` (`lib/presentation/providers/l10n_provider.dart`)
  is the single rule: the language chosen in Settings, else the first
  supported locale in the device's locale list (all entries, in the user's
  order), else English. `MaterialApp.locale`, `appFormatterProvider`
  (amounts, dates) and `appLocalizationsProvider` (notifications, exports)
  all use it, so UI text and number formatting never disagree.
* **Budget currency**: on a fresh install Settings proposes the currency of
  the device locale (`defaultCurrencyForLocales`, `lib/core/money/currency.dart`:
  `de_DE` -> EUR, `en_US` -> USD, `de_CH` -> CHF; unsupported currencies
  fall back to USD). The first on-budget account stores it; afterwards it
  follows the accounts in the budget on every phone; see
  [BUDGETING_RULES.md](BUDGETING_RULES.md#budget-currency).

## Permissions & Capabilities

### Android
- **Permissions** (`android/app/src/main/AndroidManifest.xml`):
  - `INTERNET`: Required for the sockets of Wi-Fi sync (the app talks to no internet server).
  - `ACCESS_NETWORK_STATE`: Used to detect Wi-Fi vs. cellular connections.
  - `USE_BIOMETRIC`: Required for `BiometricPrompt` (the app lock).
  - `VIBRATE`: For haptic feedback.
  - `POST_NOTIFICATIONS`: For local notifications (sync alerts, reminders).
    Asked when a notification is first needed (a reminder is scheduled, a
    backup reminder, sync failure or budget alert is about to be shown; at
    the next unlock or resume if that happened while locked or in the
    background) and when a notification is turned on in Settings, not at
    the end of onboarding (`NotificationPermissionGate`).
  - `RECEIVE_BOOT_COMPLETED`: Lets scheduled local notifications survive a reboot.
- **Camera** (`CAMERA`, added by the `camera` plugin): only for scanning the
  Wi-Fi sync pairing code; asked when the scanner opens. The code is read on
  the phone by `flutter_zxing` (ZXing C++ through FFI). There is no Google
  ML Kit and no Play services in the scanner, so it reports nothing to
  anyone. The app manifest removes what the plugins declare beyond that
  (`RECORD_AUDIO`, the external-storage permissions, `image_picker`'s file
  provider and photo-picker module request) and marks the camera as optional
  (`android.hardware.camera.any`, `required="false"`): the pairing code can
  also be typed.
- **Local network**: Wi-Fi sync listens on TCP 47321 and sends/receives UDP
  broadcasts on 47322 while the app is open. See
  [SYNC_ARCHITECTURE.md](SYNC_ARCHITECTURE.md#local-wi-fi).
- **Notification listener**: `CardNotificationListener`, bound by the system
  (`BIND_NOTIFICATION_LISTENER_SERVICE`) only after the user grants
  notification access; reads notifications of the bank/card apps chosen in
  Settings > Card notifications. `<queries>` lists known bank and wallet
  apps for the app picker. See [CARD_NOTIFICATIONS.md](CARD_NOTIFICATIONS.md).
- **Save to…** (Backup screen): the system's create-document picker
  (`ACTION_CREATE_DOCUMENT` through `file_picker`'s `saveFile`; the
  manifest declares the matching `<queries>` intent). No storage
  permission and no account: the picked location (a folder, a USB stick,
  a cloud app's provider) receives the bytes.
- **Google components**: none of the app's own. `google_sign_in` and Drive
  sync were removed; the only Play components in the merged manifest are
  those pulled in by Google Play Billing (`in_app_purchase`, including
  `GoogleApiActivity` and `com.google.android.datatransport` for Play
  Billing), Play In-App Review, and Play Age Signals (see [PRO.md](PRO.md)).
  `<queries>` names `com.google.android.apps.walletnfcrel` and
  `com.google.android.gms` because card capture offers Google Wallet (whose
  tap-to-pay notifications Play services posts) in its app picker.
- **Deep links**: none. The app registers no URL scheme and no app links,
  and `flutter_deeplinking_enabled` is false on `MainActivity`, so neither
  web pages nor another app's explicit intent with a URI can open a screen
  in it. Notification taps
  carry a payload that the app routes itself
  (`lib/services/notifications/notification_tap_router.dart`).

### iOS
iOS is not supported in v1. The Flutter code and the `ios/` project stay in
the repository, but iOS is not built, tested or documented.

## App lock (biometric authentication)
- **Implementation**: `lib/services/security/app_lock_authenticator.dart` behind the `com.ledgerzero.app/app_lock` method channel; see [ENCRYPTION.md](ENCRYPTION.md#app-lock). It gates the UI only and releases no key.
- **Android**: `AppLockChannel.kt` (`BiometricPrompt` without a CryptoObject: BIOMETRIC_STRONG or DEVICE_CREDENTIAL, below API 30 BIOMETRIC_WEAK or DEVICE_CREDENTIAL; `androidx.biometric`). `MainActivity.kt` extends `FlutterFragmentActivity`, as `BiometricPrompt` requires, and sets `FLAG_SECURE`.

## File System Access
- **Path Provider**: The database (`db.sqlite`, a plain SQLite file) lives in the application documents directory (`app_flutter/` in the app's private storage). Exports, backups being built and restores in progress use the temporary/cache directory (not backed up); diagnostic logs use the cache directory.
- **No-backup directory**: `Context.getNoBackupFilesDir()` (method channel `com.ledgerzero.app/install`, `MainActivity.kt`) holds the install marker that tells a moved install from the original; Android never backs it up or moves it.

## Backup and moving to a new phone (Android)
- `android:allowBackup="true"`, `android:dataExtractionRules="@xml/data_extraction_rules"` (Android 12+), `android:fullBackupContent="@xml/backup_rules"` (Android 7–11; `res/xml-v28/backup_rules.xml` for 9–11).
- **Cloud backup** (Android backup to the user's Google account), only end-to-end encrypted with the screen lock: `app_flutter/db.sqlite`, `app_flutter/db.sqlite-wal` (domain `root`) and `FlutterSharedPreferences.xml` (domain `sharedpref`).
  - Android 12+: `<cloud-backup disableIfNoEncryptionCapabilities="true">`. The attribute belongs to the `cloud-backup` section only (the framework turns it into the required transport flag `FLAG_CLIENT_SIDE_ENCRYPTION_ENABLED` for the whole section); without it, a phone without a screen lock would upload unencrypted.
  - Android 9–11: each include carries `requireFlags="clientSideEncryption"`. A second include per file carries `requireFlags="deviceToDeviceTransfer"` for the transfer: `requireFlags` with several values (`a|b`) means all of them (`(transportFlags & required) == required` in `BackupAgent`), so two includes give "either".
  - Android 7.0–8.1: nothing (`requireFlags` needs API 28; there is no way to require encryption).
- **Device-to-device transfer**: the same three files on Android 9 and later, with or without a screen lock (`<device-transfer>` on 12+, the `deviceToDeviceTransfer` includes on 9–11). Nothing on 7.0–8.1.
- Left out on purpose: the flutter_secure_storage files (KeyStore-encrypted; the key cannot move), the card capture store (`ledgerzero_capture.xml`, KeyStore-encrypted), the cache, exports, the sync folder (`app_flutter/sync`) and the automatic backups (external storage).
- **When**: Android backs up about once a day (backup on, 24 hours since the last one, device idle, on Wi-Fi unless mobile data is allowed), skips apps in the foreground, and restores right after the app is installed (Play Store, setup of a new phone, `adb install`), before it can be launched. The app checkpoints the WAL (`PRAGMA wal_checkpoint(TRUNCATE)`) whenever it goes to the background, so `db.sqlite` alone holds every committed change by then, and the `-wal` is included for the rest.
- **Quota**: 25 MB per app; above it Android calls `onQuotaExceeded` and backs nothing up until the data shrinks. The Backup screen notes a database above 20 MB (`androidBackupSizeNote`).
- **Settings**: the app cannot read whether backup is on (`BackupManager.isBackupEnabled` needs the system permission `BACKUP`) and Android has no public intent action for the backup settings, so the Backup screen explains the setting without a button.
- A restored or moved install gets a new sync device id at its first start; see [SECURITY.md](SECURITY.md#android-backup-and-moving-to-a-new-phone) and [BACKUP_AND_EXPORT.md](BACKUP_AND_EXPORT.md#7-moving-to-a-new-phone). Verifying needs real phones: `adb shell bmgr backupnow` with the GMS transport and a reinstall for the cloud backup, a phone setup for the transfer (the checks are listed in ROADMAP.md).
