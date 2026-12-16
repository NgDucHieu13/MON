import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_test.dart' show tap, enter, keyed;
import 'demo_test.dart' show startDemo;

Future<void> openDemo(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await startDemo(tester);
  await tap(tester, 'enter-demo');
}

void main() {
  testWidgets('V2 likes and replies stay attached to the correct moment', (
    t,
  ) async {
    await openDemo(t);
    expect(find.textContaining('Trốn ra biển'), findsOneWidget);
    await tap(t, 'heart');
    expect(t.widget<IconButton>(keyed('heart')).isSelected, isTrue);
    await tap(t, 'reply');
    await enter(t, 'reply-text', 'Hẹn gặp lại!');
    await tap(t, 'reply-send');
    expect(find.text('Hẹn gặp lại!'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.drag(keyed('feed-pages'), const Offset(-330, 0));
    await t.pumpAndSettle();
    expect(find.text('Nắng cuối ngày'), findsOneWidget);
    expect(t.widget<IconButton>(keyed('heart')).isSelected, isFalse);
    await tap(t, 'tab-profile');
    await tap(t, 'tab-home');
    expect(find.text('Nắng cuối ngày'), findsOneWidget);
  });
  testWidgets('V2 create, inspect and remove a session group', (t) async {
    await openDemo(t);
    await tap(t, 'tab-circles');
    expect(find.text('Hội bạn thân'), findsOneWidget);
    await tap(t, 'add-group');
    await enter(t, 'new-group-name', 'Cùng chạy');
    await tap(t, 'save-group');
    expect(find.text('Cùng chạy'), findsOneWidget);
    await tap(t, 'group-0');
    await t.tap(find.text('Xóa nhóm'));
    await t.pumpAndSettle();
    expect(find.text('Cùng chạy'), findsNothing);
  });
  testWidgets('V2 calendar filters months and opens photo viewer', (t) async {
    await openDemo(t);
    await tap(t, 'tab-memories');
    expect(keyed('memory-12-0'), findsOneWidget);
    await tap(t, 'calendar');
    await tap(t, 'month-11');
    expect(keyed('memory-12-0'), findsNothing);
    await tap(t, 'memory-11-1');
    expect(find.text('2 / 3'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(t, 'calendar');
    await tap(t, 'month-0');
    expect(keyed('memory-12-5'), findsOneWidget);
  });
  testWidgets(
    'V2 bell opens received requests and demo account explains local data',
    (t) async {
      await openDemo(t);
      await tap(t, 'notifications');
      await t.tap(find.text('Lời mời kết bạn'));
      await t.pumpAndSettle();
      expect(keyed('friend-accept-demo-linh'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, 'tab-profile');
      await tap(t, 'demo-account');
      expect(find.text('Tài khoản demo'), findsOneWidget);
    },
  );
}
