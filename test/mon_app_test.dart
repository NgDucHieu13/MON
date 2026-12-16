import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_accounts.dart';

void main() {
  Future<void> tapKey(WidgetTester tester, String value) async {
    await tester.tap(find.byKey(ValueKey(value)));
    await tester.pumpAndSettle();
  }

  testWidgets('Home opens with Vietnamese empty state', (tester) async {
    await launchHome(tester);
    await tester.pumpAndSettle();
    expect(find.text('Một chút hôm nay'), findsOneWidget);
    expect(find.text('Chưa có khoảnh khắc'), findsOneWidget);
  });

  testWidgets('four tabs and camera route return to previous tab', (
    tester,
  ) async {
    await launchHome(tester);
    await tester.pumpAndSettle();
    await tapKey(tester, 'tab-circles');
    expect(find.text('Chưa có Circle'), findsOneWidget);
    await tapKey(tester, 'tab-camera');
    expect(find.text('Ghi lại một khoảnh khắc'), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-home')), findsNothing);
    await tapKey(tester, 'camera-close');
    expect(find.text('Chưa có Circle'), findsOneWidget);
    await tapKey(tester, 'tab-memories');
    expect(find.text('Chưa có kỷ niệm'), findsOneWidget);
    await tapKey(tester, 'tab-profile');
    expect(find.text('@an_mon'), findsOneWidget);
    await tapKey(tester, 'tab-home');
    expect(find.text('Một chút hôm nay'), findsOneWidget);
  });

  testWidgets('home filter selection survives tab switch', (tester) async {
    await launchHome(tester);
    await tester.pumpAndSettle();
    await tapKey(tester, 'filter-friends');
    await tapKey(tester, 'tab-circles');
    await tapKey(tester, 'tab-home');
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('filter-friends')),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('settings update locale and theme and preserve navigation', (
    tester,
  ) async {
    await launchHome(tester);
    await tester.pumpAndSettle();
    await tapKey(tester, 'tab-profile');
    await tapKey(tester, 'open-settings');
    await tapKey(tester, 'locale-en');
    expect(find.text('Settings'), findsOneWidget);
    await tapKey(tester, 'theme-dark');
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('en'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('@an_mon'), findsOneWidget);
    await tapKey(tester, 'tab-home');
    expect(find.text('A little of today'), findsOneWidget);
  });

  testWidgets('narrow layout at increased text scale does not overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await launchHome(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'tab-circles');
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'tab-memories');
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'tab-profile');
    expect(tester.takeException(), isNull);
  });
}
