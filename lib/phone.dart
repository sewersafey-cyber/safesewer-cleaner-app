// Phone features: voice, vibration, notifications, location, call/SMS.
// Every call is wrapped so a failure never crashes the app.

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';

import 'i18n.dart';

class Phone {
  static final _tts = FlutterTts();
  static final _notif = FlutterLocalNotificationsPlugin();
  static int _notifId = 0;

  static Future<void> init() async {
    try {
      await _tts.setSpeechRate(kIsWeb ? 0.9 : 0.45);
      await _notif.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      await _notif
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('phone init: $e');
    }
  }

  /// Voice muted by the cleaner (alarm tune, vibration and red screen still work).
  static bool muted = false;

  /// Speak in the worker's language. Returns false if the phone has no voice for it.
  /// [force] = the cleaner tapped "Listen again", so speak even when muted.
  static Future<bool> say(
    String text,
    String lang, {
    bool force = false,
  }) async {
    if (muted && !force) return true;
    final code = langs
        .firstWhere((l) => l.code == lang, orElse: () => langs.first)
        .ttsCode;
    var ok = true;
    try {
      await _tts.stop();
      final avail = await _tts.isLanguageAvailable(code);
      ok = avail != false;
      await _tts.setLanguage(code);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('tts: $e');
      ok = false;
    }
    return ok;
  }

  static Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  /// Long repeating vibration for danger, short for warning.
  static Future<void> vibrate(String level) async {
    if (kIsWeb) return;
    try {
      if (level == 'danger') {
        await Vibration.vibrate(
          pattern: [0, 800, 400, 800, 400, 800],
          repeat: 0,
        );
      } else {
        await Vibration.vibrate(pattern: [0, 500, 300, 500]);
      }
    } catch (_) {}
  }

  static Future<void> stopVibration() async {
    if (kIsWeb) return;
    try {
      await Vibration.cancel();
    } catch (_) {}
  }

  static Future<void> notify(String title, String body) async {
    if (kIsWeb) return;
    try {
      await _notif.show(
        id: _notifId++,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'alerts',
            'Safety alerts',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('notify: $e');
    }
  }

  static const _alarmId = 999;

  /// DANGER alarm: its own channel with the SafeSewer alarm tune (res/raw),
  /// repeats until tapped, shows full screen over the lock screen.
  static Future<void> alarm(String title, String body) async {
    if (kIsWeb) return;
    try {
      await _notif.show(
        id: _alarmId,
        title: '⚠ $title',
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'danger_alarm',
            'DANGER alarm',
            channelDescription: 'Loud SafeSewer alarm for danger alerts',
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound('safesewer_alarm'),
            audioAttributesUsage: AudioAttributesUsage.alarm,
            enableVibration: true,
            vibrationPattern: Int64List.fromList([0, 800, 400, 800, 400, 800]),
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
            visibility: NotificationVisibility.public,
            ticker: 'SafeSewer DANGER',
            color: const Color(0xFFD32F2F),
            styleInformation: BigTextStyleInformation(body),
            // FLAG_INSISTENT: keep playing the tune until the alarm is seen.
            additionalFlags: Int32List.fromList([4]),
          ),
        ),
      );
    } catch (e) {
      debugPrint('alarm: $e');
      await notify(title, body);
    }
  }

  static Future<void> stopAlarm() async {
    if (kIsWeb) return;
    try {
      await _notif.cancel(id: _alarmId);
    } catch (_) {}
  }

  /// GPS often fails near manholes. Returns nulls in that case; that is OK.
  static Future<({double? lat, double? lon})> location() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.denied ||
          p == LocationPermission.deniedForever) {
        return (lat: null, lon: null);
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return (lat: pos.latitude, lon: pos.longitude);
    } catch (_) {
      return (lat: null, lon: null);
    }
  }

  static Future<void> call(String number) =>
      launchUrl(Uri(scheme: 'tel', path: number));

  static Future<void> sms(String number, String text) =>
      launchUrl(Uri.parse('sms:$number?body=${Uri.encodeComponent(text)}'));
}
