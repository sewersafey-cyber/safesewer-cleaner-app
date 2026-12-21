// Small phone (360 px), bigger phone font, all three languages:
// no overflowing / colliding text on any tab, the alert screen or the visit card.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safesewer_cleaner/app_state.dart';
import 'package:safesewer_cleaner/main.dart';

void main() {
  for (final lang in ['en', 'hi', 'mr']) {
    testWidgets('layout 360px $lang', (t) async {
      SharedPreferences.setMockInitialValues({'lang': lang});
      t.view.physicalSize = const Size(360, 740);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      final app = AppState();
      await t.runAsync(() async {
        await app.start();
        await app.login('9876543210', '1234');
        await app.refresh();
        await app.checkin('MH-PN-002');
        await app.refresh();
      });
      await t.pumpWidget(SafeSewerApp(app));
      await t.pump();
      final e0 = t.takeException();
      if (e0 != null) fail('home: $e0');
      for (final tab in [1, 2, 3, 4, 0]) {
        final icons = [
          Icons.home_rounded,
          Icons.assignment_rounded,
          null,
          Icons.notifications_rounded,
          Icons.person_rounded,
        ];
        if (icons[tab] == null) {
          await t.tap(find.text('SOS').last);
        } else {
          await t.tap(find.byIcon(icons[tab]!).last);
        }
        await t.pump();
        final e = t.takeException();
        if (e != null) fail('tab $tab: $e');
      }
      app.runDemoScenario('blockage');
      await t.pump(const Duration(milliseconds: 100));
      await t.pump();
      expect(app.popup, isNotNull);
      await t.pumpWidget(const SizedBox());
      t.platformDispatcher.clearTextScaleFactorTestValue();
      app.dispose();
      await t.pump(const Duration(seconds: 3));
    });
  }
}
