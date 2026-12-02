import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/app/app_frame.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/app/window_theme.dart';
import 'package:ledger_zero/core/constants/app_icons.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/connectivity_provider.dart';
import 'package:ledger_zero/presentation/widgets/common/offline_indicator.dart';
import 'package:ledger_zero/presentation/widgets/common/unsaved_changes_guard.dart';
import 'package:ledger_zero/presentation/widgets/scaffold_with_navbar.dart';
import 'package:ledger_zero/services/sync/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/window_size.dart';

/// The tab shell adapts to the window: the bottom bar on compact windows,
/// a navigation rail at the start side from 600 dp up. Pumped with plain
/// pages in the five tabs (the real screens have their own adaptive
/// tests) and the app's real frame (`AppFrame`: window theme, lock
/// overlay, Esc as Back). Esc with the real router and the app lock is in
/// `test/app/escape_back_test.dart`.
void main() {
  final rail = find.byKey(const Key('shell.rail'));
  final bar = find.byType(NavigationBar);
  final shellPage = find.byKey(const ValueKey('shell.page'));
  const tabs = ['Home', 'Budget', 'Accounts', 'Transactions', 'Reports'];

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'user_onboarded': true});
    prefs = await SharedPreferences.getInstance();
  });

  Future<GoRouter> pumpShell(
    WidgetTester tester, {
    bool offline = false,
    ThemeData? theme,
  }) async {
    final rootKey = GlobalKey<NavigatorState>();
    StatefulShellBranch branch(String path, String name) => StatefulShellBranch(
      routes: [
        GoRoute(
          path: path,
          builder: (context, state) => _TabPage(name: name),
          routes: [
            GoRoute(
              path: 'detail',
              builder: (context, state) => _DetailPage(name: name),
            ),
          ],
        ),
      ],
    );
    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/form',
          parentNavigatorKey: rootKey,
          builder: (context, state) => const _FormPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              ScaffoldWithNavBar(navigationShell: shell),
          branches: [
            branch('/', 'Home'),
            branch('/budget', 'Budget'),
            branch('/accounts', 'Accounts'),
            branch('/transactions', 'Transactions'),
            branch('/reports', 'Reports'),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          networkSyncConfiguredProvider.overrideWithValue(offline),
          connectivityStatusProvider.overrideWith(
            (ref) => Stream.value(
              offline ? ConnectionStatus.offline : ConnectionStatus.online,
            ),
          ),
        ],
        child: MaterialApp.router(
          theme: theme ?? AppTheme.lightTheme,
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => AppFrame(router: router, child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> exceptionFree(WidgetTester tester) async {
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? modifier,
  }) async {
    if (modifier != null) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyEvent(key);
    if (modifier != null) {
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pumpAndSettle();
  }

  ScrollPosition homeList(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('Home.list')),
          matching: find.byType(Scrollable),
        ),
      )
      .position;

  FocusNode? focused() => FocusManager.instance.primaryFocus;

  testWidgets('the bar below 600 dp, the rail from 600 dp; the tabs are '
      'found and tapped by their labels either way', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await pumpShell(tester);

    for (final (size, wide) in [
      (TestWindows.phone, false),
      (TestWindows.smallWindow, false),
      (const Size(599, 800), false),
      (const Size(600, 800), true),
      (TestWindows.phoneLandscape, true),
      (TestWindows.foldableSquare, true),
      (TestWindows.foldableOpen, true),
      (TestWindows.foldableOpenPortrait, true),
      (TestWindows.tablet, true),
      (TestWindows.tabletPortrait, true),
    ]) {
      await setWindowSize(tester, size);
      await exceptionFree(tester);
      expect(rail, wide ? findsOneWidget : findsNothing, reason: '$size');
      expect(bar, wide ? findsNothing : findsOneWidget, reason: '$size');
      for (final tab in [...tabs.skip(1), tabs.first]) {
        await tester.tap(find.text(tab));
        await exceptionFree(tester);
        expect(find.text('$tab page'), findsOneWidget, reason: '$size $tab');
      }
    }
  });

  testWidgets('below 600 dp the bar is as before: the tab bar with its top '
      'border, the page above it', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await pumpShell(tester);
    final context = tester.element(bar);
    final border = tester.widget<Container>(
      find.ancestor(of: bar, matching: find.byType(Container)).first,
    );
    expect(
      (border.decoration! as BoxDecoration).border,
      Border(
        top: BorderSide(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
    );
    final barRect = tester.getRect(bar);
    expect(barRect.width, TestWindows.phone.width);
    expect(barRect.bottom, TestWindows.phone.height);
    final page = tester.getRect(shellPage);
    expect(page.left, 0);
    expect(page.right, TestWindows.phone.width);
    // The page ends at the border above the bar.
    expect(page.bottom, barRect.top - 1);
  });

  testWidgets('the rail sits at the start, the page beside it, and the rail '
      'scrolls only when its tabs do not fit', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pumpShell(tester);

    final railRect = tester.getRect(rail);
    expect(railRect.left, 0);
    expect(railRect.bottom, TestWindows.tablet.height);
    final page = tester.getRect(shellPage);
    expect(page.left, railRect.right);
    expect(page.right, TestWindows.tablet.width);
    expect(tester.getRect(find.byType(_TabPage)).left, railRect.right);

    for (final (size, scrolls) in [
      (TestWindows.tablet, false),
      (TestWindows.foldableSquare, false),
      (TestWindows.phoneLandscape, false),
      (const Size(700, 300), true),
      (const Size(700, 220), true),
    ]) {
      await setWindowSize(tester, size);
      await exceptionFree(tester);
      expect(
        find.descendant(of: rail, matching: find.byType(Scrollable)),
        scrolls ? findsOneWidget : findsNothing,
        reason: '$size',
      );
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the rail scrolls exactly when its tabs would not fit '
        '(text x$scale)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await setWindowSize(tester, const Size(700, 420));
      await pumpShell(tester);
      for (var height = 420.0; height >= 240; height -= 4) {
        await setWindowSize(tester, Size(700, height));
        await exceptionFree(tester);
        final scrollable = find.descendant(
          of: rail,
          matching: find.byType(Scrollable),
        );
        final last = tester.getRect(
          find.descendant(of: rail, matching: find.text('Reports')),
        );
        if (scrollable.evaluate().isEmpty) {
          // Fits: the last tab and its 12 dp below are inside the rail.
          expect(
            last.bottom + 12,
            lessThanOrEqualTo(height),
            reason: '$height',
          );
        } else {
          // Would not fit: the list really has more to show (a margin of
          // at most a few dp in the estimate is fine).
          final position = tester.state<ScrollableState>(scrollable).position;
          expect(position.maxScrollExtent, greaterThan(0), reason: '$height');
        }
      }
    });
  }

  testWidgets('the first tab is on the line of the page title, not in the '
      'top corner', (tester) async {
    // Nothing above the rail (a freeform window, a status bar at the
    // side), then a status bar on top.
    for (final top in [0.0, 24.0]) {
      await setWindowSize(tester, TestWindows.foldableSquare);
      final insets = FakeViewPadding(top: top);
      tester.view
        ..padding = insets
        ..viewPadding = insets;
      await pumpShell(tester);
      await exceptionFree(tester);
      final icon = tester.getRect(
        find.descendant(of: rail, matching: find.byIcon(AppIcons.home)),
      );
      final title = tester.getRect(find.text('Home page'));
      expect(
        icon.center.dy,
        moreOrLessEquals(title.center.dy, epsilon: 1),
        reason: 'top inset $top',
      );
      expect(icon.top, greaterThanOrEqualTo(top + 16), reason: 'inset $top');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the rail keeps clear of system bars and cutouts, per side; '
      'the page takes the other side', (tester) async {
    await setWindowSize(tester, TestWindows.phoneLandscape);
    // Landscape with 3-button navigation at the left, a cutout at the right
    // and the status bar on top: no two sides alike.
    const insets = FakeViewPadding(left: 48, top: 24, right: 32);
    tester.view
      ..padding = insets
      ..viewPadding = insets;
    await pumpShell(tester);
    await exceptionFree(tester);

    // The rail's background runs to the edges, its tabs stay clear.
    expect(tester.getRect(rail).left, 0);
    expect(tester.getRect(rail).top, 0);
    for (final label in tabs) {
      final tab = tester.getRect(
        find.descendant(of: rail, matching: find.text(label)),
      );
      expect(tab.left, greaterThanOrEqualTo(48), reason: label);
      expect(tab.top, greaterThanOrEqualTo(24), reason: label);
    }
    // The page starts at the rail (no second gap for the left bar) and
    // ends before the cutout.
    final page = tester.getRect(find.byType(_TabPage));
    expect(page.left, tester.getRect(rail).right);
    expect(page.right, TestWindows.phoneLandscape.width - 32);
    final pageContext = tester.element(find.byType(_TabPage));
    expect(MediaQuery.paddingOf(pageContext).left, 0);
    expect(MediaQuery.paddingOf(pageContext).right, 0);
    // The top inset is the page's app bar's.
    expect(MediaQuery.paddingOf(pageContext).top, 24);
  });

  testWidgets('without the bar the page receives the bottom inset; with the '
      'bar, the bar takes it', (tester) async {
    await setWindowSize(tester, TestWindows.foldableOpen);
    const insets = FakeViewPadding(bottom: 48);
    tester.view
      ..padding = insets
      ..viewPadding = insets;
    await pumpShell(tester);

    expect(
      tester.getRect(find.byType(_TabPage)).bottom,
      TestWindows.foldableOpen.height,
    );
    expect(
      MediaQuery.paddingOf(tester.element(find.byType(_TabPage))).bottom,
      48,
    );
    // The rail's tabs stay above the navigation bar.
    expect(tester.getRect(rail).bottom, TestWindows.foldableOpen.height);

    await setWindowSize(tester, TestWindows.phone);
    await exceptionFree(tester);
    expect(
      MediaQuery.paddingOf(tester.element(find.byType(_TabPage))).bottom,
      0,
    );
    // The bar's background runs behind the navigation bar, its tabs stay
    // above it.
    expect(tester.getRect(bar).bottom, TestWindows.phone.height);
    expect(
      tester
          .getRect(find.descendant(of: bar, matching: find.text('Home')))
          .bottom,
      lessThanOrEqualTo(TestWindows.phone.height - 48),
    );
  });

  for (final (name, size) in [
    ('phone landscape', TestWindows.phoneLandscape),
    ('small window', TestWindows.smallWindow),
    ('short split screen', const Size(700, 220)),
    ('foldable', TestWindows.foldableOpen),
    ('tablet', TestWindows.tablet),
  ]) {
    testWidgets('200% text: the tabs fit or scroll, labels at most 1.3 '
        '($name)', (tester) async {
      await setWindowSize(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpShell(tester);
      await exceptionFree(tester);

      if (rail.evaluate().isNotEmpty) {
        final label = tester.element(
          find.descendant(of: rail, matching: find.text('Reports')),
        );
        expect(MediaQuery.textScalerOf(label).scale(10), 13);
      }
      for (final tab in [...tabs.reversed, tabs.first]) {
        final target = find.text(tab).last;
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await exceptionFree(tester);
        expect(find.text('$tab page'), findsOneWidget, reason: tab);
      }
    });
  }

  for (final (from, to) in [
    (TestWindows.phone, TestWindows.foldableOpen),
    (TestWindows.foldableOpen, TestWindows.phone),
  ]) {
    testWidgets('crossing 600 dp keeps the page: the same State, scroll '
        'offset and typed text ($from -> $to -> $from)', (tester) async {
      await setWindowSize(tester, from);
      await pumpShell(tester);
      final page = tester.state(find.byType(_TabPage));
      final field = find.byType(EditableText);
      await tester.enterText(find.byKey(const Key('Home.field')), 'coffee');
      await tester.pumpAndSettle();
      final editable = tester.state(field);
      homeList(tester).jumpTo(300);
      await tester.pumpAndSettle();

      for (final size in [to, from, TestWindows.phoneLandscape, from]) {
        await setWindowSize(tester, size);
        await exceptionFree(tester);
        expect(
          tester.state(find.byType(_TabPage)),
          same(page),
          reason: 'rebuilt from scratch at $size',
        );
        expect(tester.state(field), same(editable), reason: '$size');
        expect(homeList(tester).pixels, 300, reason: '$size');
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('Home.field')))
              .controller!
              .text,
          'coffee',
          reason: '$size',
        );
      }
    });
  }

  testWidgets('the current tab, tapped again, returns to its first page, '
      'in the rail and in the bar', (tester) async {
    for (final size in [TestWindows.tablet, TestWindows.phone]) {
      await setWindowSize(tester, size);
      final router = await pumpShell(tester);
      router.go('/detail');
      await tester.pumpAndSettle();
      expect(find.text('Home detail'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Home detail'), findsNothing, reason: '$size');
      expect(find.text('Home page'), findsOneWidget, reason: '$size');
    }
  });

  group('tab shortcuts', () {
    for (final (platform, modifier) in [
      (TargetPlatform.android, LogicalKeyboardKey.controlLeft),
      (TargetPlatform.iOS, LogicalKeyboardKey.metaLeft),
    ]) {
      testWidgets('${modifier.keyLabel}+1 to 5 switch tabs '
          '(${platform.name})', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final router = await pumpShell(tester);

        const digits = [
          LogicalKeyboardKey.digit1,
          LogicalKeyboardKey.digit2,
          LogicalKeyboardKey.digit3,
          LogicalKeyboardKey.digit4,
          LogicalKeyboardKey.digit5,
        ];
        for (final i in [1, 2, 3, 4, 0]) {
          await press(tester, digits[i], modifier: modifier);
          expect(find.text('${tabs[i]} page'), findsOneWidget);
        }
        // Also after a screen dropped the focus to hide the keyboard.
        FocusScope.of(tester.element(find.byType(_TabPage))).unfocus();
        await tester.pumpAndSettle();
        await press(tester, digits[1], modifier: modifier);
        expect(find.text('Budget page'), findsOneWidget);
        await press(tester, digits[0], modifier: modifier);
        // Not without the modifier: the digit may be typed text.
        await press(tester, digits[1]);
        expect(find.text('Home page'), findsOneWidget);

        // Under a full-screen page they do nothing.
        unawaited(router.push('/form'));
        await tester.pumpAndSettle();
        await press(tester, digits[1], modifier: modifier);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Home page'), findsOneWidget);
        expect(find.text('Budget page'), findsNothing);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  });

  group('skip to content', () {
    for (final size in [TestWindows.phone, TestWindows.tablet]) {
      testWidgets('comes first in the shell\'s focus order, shows only while '
          'focused and moves the focus to the tab ($size)', (tester) async {
        await setWindowSize(tester, size);
        await pumpShell(tester);
        expect(find.text('Skip to content'), findsNothing);

        bool inside<T extends Widget>() =>
            focused()!.context!.findAncestorWidgetOfExactType<T>() != null;

        // From the tab's last stop, Tab leaves the page: on a phone through
        // the bar's five tabs, then to the link; with the rail straight to
        // the link, and the rail follows it.
        await tester.showKeyboard(find.byKey(const Key('Home.field')));
        var barStops = 0;
        for (var i = 0; i < 10; i++) {
          await press(tester, LogicalKeyboardKey.tab);
          if (find.text('Skip to content').evaluate().isNotEmpty) {
            break;
          }
          expect(inside<NavigationBar>(), isTrue);
          barStops++;
        }
        expect(barStops, size == TestWindows.phone ? 5 : 0);
        expect(find.text('Skip to content'), findsOneWidget);
        final link = find.widgetWithText(ElevatedButton, 'Skip to content');
        // Above the page, in the page's column.
        expect(tester.getRect(link).top, 0);
        expect(tester.getRect(link).left, tester.getRect(shellPage).left);

        // The button inside the link.
        await press(tester, LogicalKeyboardKey.tab);
        expect(inside<ElevatedButton>(), isTrue);
        if (size == TestWindows.tablet) {
          await press(tester, LogicalKeyboardKey.tab);
          expect(inside<NavigationRail>(), isTrue);
          expect(find.text('Skip to content'), findsNothing);
          await press(
            tester,
            LogicalKeyboardKey.tab,
            modifier: LogicalKeyboardKey.shiftLeft,
          );
          expect(find.text('Skip to content'), findsOneWidget);
          await press(tester, LogicalKeyboardKey.tab);
          expect(inside<ElevatedButton>(), isTrue);
        }

        // Activating it moves the focus to the tab's content and hides it.
        await press(tester, LogicalKeyboardKey.enter);
        expect(find.text('Skip to content'), findsNothing);
        expect(
          (focused()!.context!.widget as Focus).child,
          isA<StatefulNavigationShell>(),
        );
        // The next stop is in the page.
        await press(tester, LogicalKeyboardKey.tab);
        expect(inside<_TabPage>(), isTrue);
      });
    }
  });

  testWidgets('the offline chip shows above the page in both layouts', (
    tester,
  ) async {
    for (final size in [TestWindows.phone, TestWindows.tablet]) {
      await setWindowSize(tester, size);
      await pumpShell(tester, offline: true);
      final chip = find.byKey(const Key('offline.chip'));
      expect(chip, findsOneWidget, reason: '$size');
      final page = tester.getRect(shellPage);
      final rect = tester.getRect(chip);
      expect(rect.left, greaterThan(page.left), reason: '$size');
      expect(rect.center.dx, closeTo(page.center.dx, 1), reason: '$size');
      expect(
        rect.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(_TabPage)).top),
        reason: '$size',
      );
    }
  });

  testWidgets('snack bars keep 560 dp from 600 dp up and span the phone', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.phone);
    await pumpShell(tester);
    Future<Rect> show() async {
      final messenger = ScaffoldMessenger.of(
        tester.element(find.byType(_TabPage)),
      )..clearSnackBars();
      messenger.showSnackBar(const SnackBar(content: Text('Saved')));
      await tester.pumpAndSettle();
      return tester.getRect(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      );
    }

    final phone = await show();
    // Floating, with the theme's default margins.
    expect(phone.width, TestWindows.phone.width - 30);

    for (final size in [
      TestWindows.phoneLandscape,
      TestWindows.foldableOpen,
      TestWindows.tablet,
    ]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      final wide = await show();
      expect(wide.width, WindowTheme.snackBarWidth, reason: '$size');
      // Centered in the window, like every floating snack bar.
      expect(wide.center.dx, size.width / 2, reason: '$size');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the rail is styled like the bar in every theme', (tester) async {
    for (final theme in [
      AppTheme.lightTheme,
      AppTheme.darkTheme,
      AppTheme.highContrastLightTheme,
      AppTheme.highContrastDarkTheme,
    ]) {
      await setWindowSize(tester, TestWindows.tablet);
      await pumpShell(tester, theme: theme);
      final material = tester.widget<Material>(
        find.descendant(of: rail, matching: find.byType(Material)).first,
      );
      expect(material.color, theme.colorScheme.surfaceContainerLow);
      expect(
        theme.navigationRailTheme.backgroundColor,
        theme.navigationBarTheme.backgroundColor,
      );
      expect(
        theme.navigationRailTheme.indicatorColor,
        theme.navigationBarTheme.indicatorColor,
      );
      final selected = tester.widget<Text>(
        find.descendant(of: rail, matching: find.text('Home')),
      );
      final railLabel = DefaultTextStyle.of(
        tester.element(find.descendant(of: rail, matching: find.text('Home'))),
      ).style;
      expect(selected.data, 'Home');
      expect(railLabel.fontSize, 11);
      expect(railLabel.color, theme.colorScheme.onSurface);
      await tester.pumpWidget(const SizedBox());
    }
  });
}

/// A tab's first page: a list to scroll, a field to type in.
class _TabPage extends StatefulWidget {
  const _TabPage({required this.name});

  final String name;

  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<_TabPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${widget.name} page')),
    body: Column(
      children: [
        TextField(key: Key('${widget.name}.field'), controller: _controller),
        Expanded(
          child: ListView(
            key: Key('${widget.name}.list'),
            children: [
              for (var i = 0; i < 60; i++)
                ListTile(title: Text('${widget.name} row $i')),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DetailPage extends StatelessWidget {
  const _DetailPage({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text('$name detail')));
}

/// A full-screen form above the tabs that asks before discarding.
class _FormPage extends StatefulWidget {
  const _FormPage();

  @override
  State<_FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<_FormPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => UnsavedChangesGuard(
      dirty: _controller.text.isNotEmpty,
      child: Scaffold(
        appBar: AppBar(title: const Text('Form')),
        body: TextField(key: const Key('form.field'), controller: _controller),
      ),
    ),
  );
}
