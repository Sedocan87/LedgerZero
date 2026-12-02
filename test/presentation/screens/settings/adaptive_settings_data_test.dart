// The data pages of Settings (Backup, Sync, Wi-Fi pairing, card
// notifications, income) on phones, foldables and tablets: no overflow at
// any window size, one centered column with its bottom bar or button in
// line on wide windows, a pairing QR code that is always whole on screen,
// and typed passwords that survive a resize.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/domain/entities/scheduled_transaction.dart';
import 'package:ledger_zero/presentation/providers/backup_providers.dart';
import 'package:ledger_zero/presentation/providers/data_providers.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/notification_capture_providers.dart';
import 'package:ledger_zero/presentation/providers/session_provider.dart';
import 'package:ledger_zero/presentation/providers/sync/sync_controller.dart';
import 'package:ledger_zero/presentation/providers/sync/sync_state.dart';
import 'package:ledger_zero/presentation/providers/sync/sync_view_models.dart';
import 'package:ledger_zero/presentation/providers/sync_providers.dart';
import 'package:ledger_zero/presentation/screens/scheduled_transactions/providers/scheduled_transaction_provider.dart';
import 'package:ledger_zero/presentation/screens/settings/backup_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/card_notification_log_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/card_notifications_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/income/income_settings_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/sync/lan_pairing_screens.dart';
import 'package:ledger_zero/presentation/screens/settings/sync/sync_conflicts_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/sync_settings_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/widgets/settings_section.dart';
import 'package:ledger_zero/services/backup/auto_backup_service.dart';
import 'package:ledger_zero/services/backup/backup_service.dart';
import 'package:ledger_zero/services/export/export_file_service.dart';
import 'package:ledger_zero/services/notification_capture/card_notification_parser.dart';
import 'package:ledger_zero/services/notification_capture/notification_capture_channel.dart';
import 'package:ledger_zero/services/notification_capture/notification_capture_service.dart';
import 'package:ledger_zero/services/sync/lan/lan_pairing.dart';
import 'package:ledger_zero/services/sync/lan/lan_peers.dart';
import 'package:ledger_zero/services/sync/sync_conflict_resolver.dart';
import 'package:ledger_zero/services/sync/sync_engine.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_notification_capture_channel.dart';
import '../../../helpers/security_fakes.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';
import '../../providers/sync_controller_lifecycle_test.dart'
    show DummyTransport, FakeConnectivity;
import 'adaptive_settings_harness.dart';

/// Every sync run reports a ready folder; nothing else is called.
class _ReadyEngine implements SyncEngine {
  @override
  Future<SyncSetupStatus> setupStatus() async => SyncSetupStatus.ready;

  @override
  Future<SyncRunReport> sync({SyncCancellation? cancellation}) async =>
      const SyncRunReport(setup: SyncSetupStatus.ready);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Controller extends SyncController {
  _Controller({
    required super.prefs,
    required super.dependencies,
    required super.connectivity,
  }) : super(
         transportFor: (p) =>
             p == SyncProviderType.none ? null : DummyTransport(),
       );

  void emit(SyncState next) => state = next;

  @override
  Future<String?> lanPairingCode() async =>
      '${LanPairingCode.prefix}${'A1b2C3d4' * 24}';

  @override
  Future<void> disconnect() async {}
}

/// Holds nothing and logs [log]; enough for the card notification pages.
class _CaptureService implements NotificationCaptureService {
  List<LoggedCapture> log = [];

  @override
  bool get isSupported => true;

  @override
  Future<CaptureRunResult> processPending() async => const CaptureRunResult();

  @override
  Future<List<HeldCapture>> held() async => [
    HeldCapture(
      CapturedNotification(
        id: 'held',
        packageName: 'de.bank.app',
        appLabel: 'My Bank',
        title: 'Card payment',
        text: 'You spent €12.40 at a shop with a rather long name',
        postedAt: DateTime(2026, 11, 2, 9, 30),
      ),
      const CardNotificationParse(CaptureKind.unreadable),
      CaptureHoldReason.unreadable,
    ),
  ];

  @override
  Future<List<LoggedCapture>> history({
    DateTime? from,
    DateTime? toExclusive,
    String? packageName,
  }) async => log;

  @override
  Future<CaptureAttention> attention() async =>
      const CaptureAttention(watching: true);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late SharedPreferences prefs;
  late TestDatabase t;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'tutorial_completed_sync_setup_intro': true,
    });
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
  });

  tearDown(() => t.close());

  group('Backup', () {
    late Directory dir;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('lz_adaptive_backup_');
    });

    tearDown(() => dir.deleteSync(recursive: true));

    List<Override> overrides() {
      final store = InMemorySecureStore();
      return [
        databaseProvider.overrideWithValue(t.db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        secureStoreProvider.overrideWithValue(store),
        backupServiceProvider.overrideWith(
          (ref) => BackupService(
            t.db,
            files: ExportFileService(
              baseDirectory: () async => Directory(p.join(dir.path, 'tmp')),
              deferDeletion: false,
            ),
            kdf: fastKdf,
          ),
        ),
        autoBackupServiceProvider.overrideWith(
          (ref) => AutoBackupService(
            prefs,
            store,
            backupService: () => ref.read(backupServiceProvider),
            baseDirectory: () async => dir,
          ),
        ),
        autoBackupFilesProvider.overrideWith((ref) async => const []),
        databaseFileSizeProvider.overrideWith((ref) async => 0),
      ];
    }

    Future<void> pump(WidgetTester tester, {Size size = TestWindows.phone}) =>
        pumpSettingsPage(
          tester,
          const BackupScreen(),
          size: size,
          overrides: overrides(),
        );

    testSettingsPage('fits every window size', (tester) async {
      await pump(tester);
      await expectFitsEverySize(tester);
    });

    testSettingsPage('is one centered column on a tablet', (tester) async {
      await pump(tester, size: TestWindows.tablet);
      expectContentColumn(
        tester,
        find.byKey(const ValueKey('backupDataLossWarning')),
        window: TestWindows.tablet,
        inset: 16,
      );
      expect(
        tester.getRect(find.byType(Scrollable).first).width,
        TestWindows.tablet.width,
      );
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expectContentColumn(
        tester,
        find.byKey(const ValueKey('backupDataLossWarning')),
        window: TestWindows.phone,
        inset: 16,
      );
    });

    Future<Finder> openPasswordDialog(WidgetTester tester) async {
      final toggle = find.byKey(const Key('autoBackup.enabled'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      return find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
    }

    testSettingsPage('a password typed in the open dialog survives a resize', (
      tester,
    ) async {
      await pump(tester);
      final fields = await openPasswordDialog(tester);
      await tester.enterText(fields.at(0), 'correct horse battery');
      final editable = find.descendant(
        of: fields.at(0),
        matching: find.byType(EditableText),
      );
      final state = tester.state(editable);

      for (final size in [TestWindows.foldableOpen, TestWindows.phone]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.state(editable), same(state));
        expect(
          tester.widget<EditableText>(editable).controller.text,
          'correct horse battery',
        );
      }
    });

    testSettingsPage('the password dialog scrolls in a small window with the '
        'keyboard up, and its button stays reachable', (tester) async {
      await pump(tester, size: TestWindows.smallWindow);
      await openPasswordDialog(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 120);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
        isTrue,
      );
      final confirm = find.byKey(const Key('autoBackup.confirmPassword'));
      final rect = tester.getRect(confirm);
      expect(rect.bottom, lessThanOrEqualTo(320 - 120));
      expect(rect.top, greaterThanOrEqualTo(0));
    });
  });

  group('Sync', () {
    late _Controller controller;

    List<Override> overrides() {
      controller = _Controller(
        prefs: prefs,
        connectivity: FakeConnectivity(),
        dependencies: () => SyncDependencies(
          engineFor: (_) => _ReadyEngine(),
          dao: t.db.syncDao,
          resolver: SyncConflictResolver(t.db),
        ),
      );
      return [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(t.db),
        syncControllerProvider.overrideWith((ref) => controller),
        lanPeersProvider.overrideWith((ref) => Stream.value(const <LanPeer>[])),
      ];
    }

    testSettingsPage('Sync settings fit every window size', (tester) async {
      await prefs.setString('sync_provider', 'localWifi');
      await pumpSettingsPage(
        tester,
        const SyncSettingsScreen(),
        overrides: overrides(),
      );
      await expectFitsEverySize(tester);
      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      expectContentColumn(
        tester,
        find.byType(DropdownButtonFormField<SyncProviderType>),
        window: TestWindows.tablet,
        inset: 16,
      );
    });

    testSettingsPage('sync conflicts fit every window size', (tester) async {
      await pumpSettingsPage(
        tester,
        const SyncConflictsScreen(),
        overrides: overrides(),
      );
      controller.emit(
        controller.state.copyWith(
          conflicts: [
            for (var i = 0; i < 4; i++)
              SyncConflictItem(
                id: i,
                syncTable: 'payees',
                rowId: 'p$i',
                localSnapshot: '{"name":"Corner shop $i","notes":"mine"}',
                remoteSnapshot: '{"name":"Corner shop $i","notes":"theirs"}',
                remoteDeviceId: 'other',
                resolvedAt: DateTime.utc(2026, 11, 1),
              ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsWidgets);
      await expectFitsEverySize(tester);
      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      expectContentColumn(
        tester,
        find.byType(Card).first,
        window: TestWindows.tablet,
        inset: 16,
      );
    });

    testSettingsPage('the pairing QR code is whole on screen at every window '
        'size, also short ones', (tester) async {
      await pumpSettingsPage(
        tester,
        const LanShowCodeScreen(),
        overrides: overrides(),
      );
      await expectFitsEverySize(tester);
      final qr = find.byKey(const Key('lan_pairing_qr'));
      for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        final body = tester.getRect(find.byType(Scrollable).first);
        final rect = tester.getRect(qr);
        // Under the app bar and inside the window, without scrolling.
        expect(rect.top, greaterThanOrEqualTo(56), reason: name);
        expect(rect.bottom, lessThanOrEqualTo(size.height), reason: name);
        expect(rect.left, greaterThanOrEqualTo(0), reason: name);
        expect(rect.right, lessThanOrEqualTo(size.width), reason: name);
        expect(rect.width, greaterThanOrEqualTo(120), reason: name);
        expect(body.height, greaterThan(0), reason: name);
      }
    });

    testSettingsPage('a phone held upright shows the instructions above a '
        'full-size code, as before', (tester) async {
      await pumpSettingsPage(
        tester,
        const LanShowCodeScreen(),
        overrides: overrides(),
      );
      final qr = tester.getRect(find.byKey(const Key('lan_pairing_qr')));
      final instructions = tester.getRect(
        find.textContaining('On the other phone open Settings'),
      );
      expect(qr.width, 260);
      expect(instructions.bottom, lessThan(qr.top));
    });

    testSettingsPage('the scan screen fits every window size', (tester) async {
      Widget fakeScanner(
        BuildContext context, {
        required ValueChanged<String> onCode,
        required VoidCallback onCameraError,
      }) => const ColoredBox(key: Key('fake_camera'), color: Colors.black);

      await pumpSettingsPage(
        tester,
        LanScanCodeScreen(scannerBuilder: fakeScanner),
        overrides: overrides(),
      );
      await expectFitsEverySize(tester);

      // The typed-code fallback fits a small window with the keyboard up.
      await setWindowSize(tester, TestWindows.smallWindow);
      await tester.tap(find.byKey(const Key('lan_enter_code')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 120);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(const Key('lan_code_submit'))).bottom,
        lessThanOrEqualTo(320 - 120),
      );
    });
  });

  group('Card notifications', () {
    late FakeNotificationCaptureChannel channel;
    late _CaptureService service;

    setUp(() {
      channel = FakeNotificationCaptureChannel()
        ..sources = [
          const CaptureSource(
            packageName: 'de.bank.app',
            label: 'My Bank',
            accountId: 'visa',
          ),
          const CaptureSource(packageName: 'com.wallet', label: 'Wallet'),
        ]
        ..candidates = [
          for (var i = 0; i < 6; i++)
            CandidateApp(
              packageName: 'app.$i',
              label: 'Banking app $i',
              origin: CandidateAppOrigin.recent,
            ),
        ];
      service = _CaptureService()
        ..log = [
          for (var i = 0; i < 6; i++)
            LoggedCapture(
              CapturedNotification(
                id: 'n$i',
                packageName: 'de.bank.app',
                appLabel: 'My Bank',
                text: 'You spent €3.55 at Kiosk number $i',
                postedAt: DateTime(2026, 11, 2, 9, i),
                status: CaptureStatus.failed,
                error: 'database is locked',
              ),
              const CardNotificationParse(
                CaptureKind.outflow,
                amount: 355,
                currency: 'EUR',
                merchant: 'Kiosk',
              ),
            ),
        ];
    });

    List<Override> overrides() => [
      sharedPreferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(t.db),
      notificationCaptureChannelProvider.overrideWithValue(channel),
      notificationCaptureServiceProvider.overrideWithValue(service),
      accountsProvider.overrideWith(
        (ref) => Stream.value(const [
          Account(
            id: 'visa',
            name: 'Visa',
            type: AccountType.credit,
            currency: 'EUR',
            startingBalance: 0,
          ),
        ]),
      ),
    ];

    testSettingsPage('the settings fit every window size; the app picker '
        'scrolls in a small window', (tester) async {
      await pumpSettingsPage(
        tester,
        const CardNotificationsScreen(),
        overrides: overrides(),
      );
      await expectFitsEverySize(tester);

      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      expectContentColumn(
        tester,
        find.byType(SettingsSection).first,
        window: TestWindows.tablet,
      );

      await setWindowSize(tester, TestWindows.smallWindow);
      await tester.pumpAndSettle();
      final add = find.byKey(const Key('cardNotifications.addApp'));
      await tester.scrollUntilVisible(
        add,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Banking app 0'), findsOneWidget);
    });

    testSettingsPage('the log fits every window size; its bottom bar lines up '
        'with the list', (tester) async {
      await pumpSettingsPage(
        tester,
        const CardNotificationLogScreen(),
        overrides: overrides(),
      );
      await expectFitsEverySize(tester);

      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      final bar = find.ancestor(
        of: find.byKey(const Key('cardNotificationLog.add')),
        matching: find.byType(Row),
      );
      expectContentColumn(
        tester,
        bar.first,
        window: TestWindows.tablet,
        inset: 16,
      );
      expectContentColumn(
        tester,
        find.byType(Divider).first,
        window: TestWindows.tablet,
      );
      // Only as tall as its buttons.
      expect(tester.getRect(bar.first).height, lessThan(100));

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expectContentColumn(
        tester,
        bar.first,
        window: TestWindows.phone,
        inset: 16,
      );
    });
  });

  group('Income', () {
    List<Override> overrides() => [
      sharedPreferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(t.db),
      scheduledTransactionsProvider.overrideWith(
        (ref) => Stream.value([
          for (var i = 0; i < 12; i++)
            ScheduledTransaction(
              id: 'salary$i',
              amount: 300000 + i,
              frequency: RecurrenceFrequency.monthly,
              interval: 1,
              nextDate: DateTime.utc(2026, 12, 25),
            ),
        ]),
      ),
    ];

    testSettingsPage('fits every window size; the list is a centered column '
        'with the button at its corner', (tester) async {
      await pumpSettingsPage(
        tester,
        const IncomeSettingsScreen(),
        overrides: overrides(),
      );
      await expectFitsEverySize(tester);

      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      final row = find.byType(ListTile).first;
      expectContentColumn(tester, row, window: TestWindows.tablet);
      final fab = tester.getRect(find.byType(FloatingActionButton));
      final column = tester.getRect(row);
      expect(fab.right, moreOrLessEquals(column.right - 16));

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        moreOrLessEquals(TestWindows.phone.width - 16),
      );
    });

    testSettingsPage('the add sheet fits a small window', (tester) async {
      await pumpSettingsPage(
        tester,
        const IncomeSettingsScreen(),
        size: TestWindows.smallWindow,
        overrides: overrides(),
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AddIncomeSheet), findsOneWidget);
      await scrollThrough(
        tester,
        scrollable: find.descendant(
          of: find.byType(AddIncomeSheet),
          matching: find.byType(Scrollable),
        ),
      );
    });
  });
}
