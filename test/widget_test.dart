import 'package:flutter_test/flutter_test.dart';
import 'package:safesewer_cleaner/i18n.dart';
import 'package:safesewer_cleaner/models.dart';
import 'package:safesewer_cleaner/api.dart';

void main() {
  test('QR parsing accepts only SafeSewer manhole codes', () {
    expect(parseManholeQR('SAFESEWER:MH-PN-001'), 'MH-PN-001');
    expect(parseManholeQR(' SAFESEWER:MH-PN-002 '), 'MH-PN-002');
    expect(parseManholeQR('MH-PN-001'), isNull);
    expect(parseManholeQR('https://example.com'), isNull);
  });

  test('status colours from alerts', () {
    final m = Manhole('MH-PN-001', 'A', true, null, null);
    Alert a(String type, String level) => Alert(
      'x',
      'MH-PN-001',
      type,
      level,
      'alert.$type.$level',
      'open',
      DateTime.now(),
    );
    expect(manholeStatus(m, []), 'green');
    expect(manholeStatus(m, [a('water_rise', 'warning')]), 'amber');
    expect(
      manholeStatus(m, [a('water_rise', 'warning'), a('gas_rise', 'danger')]),
      'red',
    );
    expect(manholeStatus(m, [a('device_offline', 'warning')]), 'grey');
  });

  test('no text in any language says "safe" as permission', () {
    for (final l in langs) {
      final green = tr('status.green', l.code).toLowerCase();
      expect(green.contains('safe'), isFalse);
      expect(neverSafe(l.code).isNotEmpty, isTrue);
    }
    // Every alert key used by the backend has a translation in every language.
    for (final type in [
      'gas_rise',
      'water_rise',
      'water_stagnant',
      'gas_and_stagnant',
      'device_offline',
      'low_battery',
    ]) {
      for (final l in langs) {
        expect(tr('type.$type', l.code), isNot('type.$type'));
      }
    }
  });

  test(
    'backend status v0.3 maps to colours and never looks better than alerts',
    () {
      Alert a(String type, String level) => Alert(
        'x',
        'MH-PN-001',
        type,
        level,
        'alert.$type.$level',
        'acknowledged',
        DateTime.now(),
      );
      expect(
        manholeStatus(Manhole('MH-PN-001', 'A', true, 'no_alert', null), []),
        'green',
      );
      expect(
        manholeStatus(Manhole('MH-PN-001', 'A', true, 'danger', null), []),
        'red',
      );
      expect(
        manholeStatus(Manhole('MH-PN-001', 'A', true, 'offline', null), []),
        'grey',
      );
      expect(
        manholeStatus(Manhole('MH-PN-001', 'A', true, 'no_alert', null), [
          a('gas_rise', 'danger'),
        ]),
        'red',
      );
    },
  );

  test('mock login accepts only the demo number and PIN', () async {
    final api = MockApi();
    expect((await api.login('98765 43210', '1234')).id, 'W-001');
    expect((await api.login('+919876543210', '1234')).id, 'W-001');
    await expectLater(api.login('9876543210', '0000'), throwsException);
    await expectLater(api.login('9999999999', '1234'), throwsException);
  });
}
