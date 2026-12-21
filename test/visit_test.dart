import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safesewer_cleaner/app_state.dart';
import 'package:safesewer_cleaner/i18n.dart';
import 'package:safesewer_cleaner/screens/site_screen.dart';

void main() {
  testWidgets('scan -> down there card -> gas -> normal -> I am out', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(400, 900);
    t.view.devicePixelRatio = 1;
    final app = AppState();
    await t.runAsync(() async {
      await app.start();
      await app.login('9876543210', '1234');
      await app.refresh();
      await app.checkin('MH-PN-002');
      await app.refresh();
    });
    expect(app.visit?.manholeId, 'MH-PN-002');
    expect(app.visit?.id, isNotNull);
    expect(app.visitDown, 'normal');

    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: app,
            builder: (_, _) => VisitCard(app),
          ),
        ),
      ),
    );
    expect(find.text('Normal'), findsOneWidget);
    expect(find.textContaining('Ask your supervisor'), findsOneWidget);
    expect(find.text("I'M OUT"), findsOneWidget);

    app.runDemoScenario('gas');
    await t.pump(const Duration(milliseconds: 100));
    await t.pump();
    expect(app.visitDown, 'gas');
    expect(find.text('GAS HIGH'), findsOneWidget);
    expect(find.textContaining('Keep the lid open'), findsOneWidget);

    app.runDemoScenario('normal');
    await t.pump(const Duration(milliseconds: 100));
    await t.pump();
    expect(app.visitDown, 'normal');

    // Visit survives an app restart.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('visit'), contains('MH-PN-002'));

    await t.runAsync(() => app.checkout());
    await t.pump();
    expect(app.visit, isNull);
    expect(prefs.getString('visit'), isNull);
    await t.pumpWidget(const SizedBox());
    app.dispose();
    await t.pump(const Duration(seconds: 3));
  });

  test('no wording that permits going down', () {
    for (final l in langs) {
      final s = '${tr('backNormal', l.code)} ${tr('dt.normal.do', l.code)}'
          .toLowerCase();
      expect(s.contains('can descend'), isFalse);
      expect(s.contains('safe'), isFalse);
    }
    expect(
      tr('backNormal', 'en'),
      'Readings back to normal. Ask your supervisor before going down.',
    );
  });
}
