// Phone features: voice, vibration, notifications, location, call/SMS.
// Every call is wrapped so a failure never crashes the app.

import 'dart:async';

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

  /// Best location we have right now. Tries, in order:
  /// 1. GPS, high accuracy (10 s)  2. Wi-Fi / mobile towers, low accuracy (5 s)
  /// 3. the phone's last known location, if under 15 min old.
  /// Returns null if all fail (common inside a manhole). Approximate-only
  /// permission is fine. Never throws.
  static Future<Fix?>? _finding;

  /// Several callers at once share one search.
  static Future<Fix?> bestFix({bool quick = false}) =>
      _finding ??= _bestFix(quick).whenComplete(() => _finding = null);

  static Future<Fix?> _bestFix(bool quick) async {
    if (kIsWeb) return null;
    if (!await _permission()) return null;
    Future<Fix?> cur(LocationAccuracy acc, int secs, String src) async {
      try {
        final p = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: acc,
            timeLimit: Duration(seconds: secs),
          ),
        );
        return Fix.from(p, src);
      } catch (_) {
        return null;
      }
    }

    final f =
        await cur(LocationAccuracy.high, quick ? 4 : 10, 'gps') ??
        await cur(LocationAccuracy.low, quick ? 3 : 5, 'network');
    if (f != null) return remember(f);
    try {
      final p = await Geolocator.getLastKnownPosition();
      if (p != null &&
          DateTime.now().difference(p.timestamp) <
              const Duration(minutes: 15)) {
        return remember(Fix.from(p, 'last_known'));
      }
    } catch (_) {}
    return null;
  }

  static Fix? last;

  /// Keeps the most useful recent fix: newer wins, unless it is much worse
  /// and the older one is still under 2 minutes old.
  static Fix remember(Fix f) {
    final l = last;
    if (l == null ||
        f.at.isAfter(l.at) &&
            (f.accuracyM <= l.accuracyM * 3 ||
                l.age > const Duration(minutes: 2))) {
      last = f;
    }
    return last!;
  }

  static Future<bool> _permission() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      return p == LocationPermission.whileInUse ||
          p == LocationPermission.always;
    } catch (_) {
      return false;
    }
  }

  /// Is the phone's location switch on?
  static Future<bool> locationOn() async {
    if (kIsWeb) return true;
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return true;
    }
  }

  static Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
  }

  static StreamSubscription<Position>? _track;
  static Timer? _trackTimer;

  /// Live location during a site visit. A small "SafeSewer is sharing your
  /// location" notification keeps it (and the alert polling) running when the
  /// app is in the background. [onFix] gets every new fix.
  static Future<void> startTracking(void Function(Fix) onFix) async {
    if (kIsWeb || _track != null) return;
    if (!await _permission()) return;
    try {
      _track = Geolocator.getPositionStream(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
          intervalDuration: const Duration(seconds: 20),
          foregroundNotificationConfig: const ForegroundNotificationConfig(
            notificationTitle: 'SafeSewer: on site',
            notificationText: 'Sharing your location with your supervisor until you tap I\'M OUT.',
            notificationChannelName: 'On-site location',
            enableWakeLock: true,
            setOngoing: true,
          ),
        ),
      ).listen((p) => onFix(remember(Fix.from(p, 'gps'))), onError: (_) {});
    } catch (e) {
      debugPrint('tracking stream: $e');
    }
    // Backup every 60 s: Wi-Fi / tower / last known, for when GPS has no signal.
    _trackTimer = Timer.periodic(const Duration(seconds: 60), (_) async {
      final l = last;
      if (l != null && l.age < const Duration(seconds: 50)) return;
      final f = await bestFix(quick: true);
      if (f != null) onFix(f);
    });
  }

  static Future<void> stopTracking() async {
    _trackTimer?.cancel();
    _trackTimer = null;
    try {
      await _track?.cancel();
    } catch (_) {}
    _track = null;
  }

  static Future<void> call(String number) =>
      launchUrl(Uri(scheme: 'tel', path: number));

  static Future<void> sms(String number, String text) =>
      launchUrl(Uri.parse('sms:$number?body=${Uri.encodeComponent(text)}'));
}

/// One location fix, with how exact it is and where it came from.
class Fix {
  final double lat, lon, accuracyM;
  final DateTime at;
  final String source; // gps | network | last_known
  Fix(this.lat, this.lon, this.accuracyM, this.at, this.source);
  factory Fix.from(Position p, String source) => Fix(
    p.latitude,
    p.longitude,
    p.accuracy,
    p.timestamp,
    // A "gps" request that came back very rough was really Wi-Fi/towers.
    source == 'gps' && p.accuracy > 100 ? 'network' : source,
  );
  Duration get age => DateTime.now().difference(at);
  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lon': lon,
    'accuracy_m': accuracyM.round(),
    'fix_at': at.toUtc().toIso8601String(),
    'location_source': source,
  };
}
