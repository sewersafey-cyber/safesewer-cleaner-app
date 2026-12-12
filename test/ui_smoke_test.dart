import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safesewer_cleaner/app_state.dart';
import 'package:safesewer_cleaner/main.dart';

void main() {
  testWidgets('login then all tabs render', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(400, 820);
    t.view.devicePixelRatio = 1;
    final app = AppState();
    await t.runAsync(() => app.start());
    await t.pumpWidget(SafeSewerApp(app));
    await t.pump();
    await t.runAsync(() => app.login('9876543210', '1234'));
    await t.runAsync(() => app.refresh());
    await t.pump();
    expect(find.textContaining('Namaste'), findsOneWidget);
    for (final tab in ['Tasks', 'Alerts', 'Me', 'SOS', 'Home']) {
      await t.tap(find.text(tab).last);
      await t.pump();
    }
    app.runDemoScenario('gas'); // starts its own refresh (40 ms mock delay)
    await t.pump(const Duration(milliseconds: 100));
    await t.pump();
    expect(find.text('I understand'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    app.dispose();
    await t.pump(const Duration(seconds: 3));
  });
}
