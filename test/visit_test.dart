import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safesewer_cleaner/api.dart';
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

  test(
    'no internet: never shows old Normal; I am out is kept and sent later',
    () async {
      SharedPreferences.setMockInitialValues({});
      final app = AppState();
      final mock = app.api as MockApi;
      await app.start();
      await app.login('9876543210', '1234');
      await app.checkin('MH-PN-001');
      await app.refresh();
      expect(app.visitDown, 'normal');

      mock.noInternet = true;
      await app.refresh();
      expect(app.online, isFalse);
      expect(app.visitDown, 'nonet');

      expect(await app.checkout(), isFalse);
      expect(app.visit, isNull);
      expect(app.outPending, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pending_out'), isNotNull);

      mock.noInternet = false;
      await app.refresh();
      expect(app.outPending, isFalse);
      expect(mock.log.where((e) => e['kind'] == 'checkout'), hasLength(1));
      app.dispose();
    },
  );

  test(
    'offline scan then I am out before it synced: both reach the server',
    () async {
      SharedPreferences.setMockInitialValues({});
      final app = AppState();
      final mock = app.api as MockApi;
      await app.start();
      await app.login('9876543210', '1234');
      mock.noInternet = true;
      expect(await app.checkin('MH-PN-002'), isFalse);
      expect(app.visit?.queued, isTrue);
      expect(await app.checkout(), isFalse);
      mock.noInternet = false;
      await app.refresh();
      expect(app.outPending, isFalse);
      expect(
        mock.log.map((e) => e['kind']),
        containsAllInOrder(['checkin', 'checkout']),
      );
      app.dispose();
    },
  );

  test('new cleaner signs up, then signs back in after log out', () async {
    SharedPreferences.setMockInitialValues({});
    final app = AppState();
    await app.start();
    expect(
      await app.signup(name: 'Ramesh Pawar', phone: '9000000001', pin: '4821'),
      isNull,
    );
    expect(app.loggedIn, isTrue);
    expect(app.worker?.name, 'Ramesh Pawar');
    expect(
      await app.signup(name: 'X', phone: '9876543210', pin: '1111'),
      'phoneTaken',
    );
    await app.logout();
    expect(app.lastPhone, '9000000001');
    app.dispose();
  });
}
