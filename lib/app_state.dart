// App state: polls the backend every 5 s and raises new alerts.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'config.dart';
import 'i18n.dart';
import 'models.dart';
import 'phone.dart';

class AppState extends ChangeNotifier {
  final Api api = createApi();
  String lang = 'en';
  Worker? worker;
  List<Manhole> manholes = [];

  /// Active alerts = open + acknowledged (not closed).
  List<Alert> openAlerts = [];
  int get unackedCount => openAlerts.where((a) => a.status == 'open').length;
  List<Task> tasks = [];
  bool online = true;
  bool loaded = false;
  DateTime? lastUpdate;

  /// Alert that must be shown full screen right now (newest unhandled warning/danger).
  Alert? popup;
  final Set<String> _seen = {};
  Timer? _timer;

  /// True once a cleaner has logged in (or a saved session was found).
  bool get loggedIn => worker != null;
  String get wid => worker?.id ?? workerId;

  /// App start: language + saved login. Shows the login screen if no session.
  Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    lang = prefs.getString('lang') ?? 'en';
    final savedId = prefs.getString('worker_id');
    final api0 = api;
    if (api0 is RealApi) api0.token = prefs.getString('token');
    if (savedId != null) {
      try {
        // Real backend: check the saved token (expires after 7 days).
        worker = api0 is RealApi
            ? await api0.me()
            : await api.getWorker(savedId);
      } catch (_) {}
    }
    loaded = true;
    notifyListeners();
    if (loggedIn) _startPolling();
  }

  /// Returns null on success, or an error key for the UI.
  Future<String?> login(String phone, String pin) async {
    try {
      worker = await api.login(phone, pin);
    } catch (_) {
      return 'wrongPin';
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('worker_id', worker!.id);
    final api0 = api;
    if (api0 is RealApi && api0.token != null) {
      await prefs.setString('token', api0.token!);
    }
    notifyListeners();
    _startPolling();
    return null;
  }

  Future<void> logout() async {
    _timer?.cancel();
    worker = null;
    manholes = [];
    openAlerts = [];
    tasks = [];
    popup = null;
    _seen.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('worker_id');
    await prefs.remove('token');
    notifyListeners();
  }

  void _startPolling() {
    _timer?.cancel();
    refresh(first: true);
    _timer = Timer.periodic(pollEvery, (_) => refresh());
  }

  Future<void> setLang(String code) async {
    lang = code;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString('lang', code);
  }

  Future<void>? _inFlight;

  /// A slow (waking) server must not pile up overlapping polls:
  /// callers during a refresh wait for the one already running.
  Future<void> refresh({bool first = false}) =>
      _inFlight ??= _refresh(first).whenComplete(() => _inFlight = null);

  Future<void> _refresh(bool first) async {
    try {
      final r = await Future.wait([
        api.getManholes(),
        api.getActiveAlerts(),
        api.getTasks(wid),
      ]);
      manholes = r[0] as List<Manhole>;
      openAlerts = r[1] as List<Alert>;
      tasks = r[2] as List<Task>;
      online = true;
      lastUpdate = DateTime.now();
      _checkNewAlerts(first);
    } catch (e) {
      debugPrint('refresh failed: $e');
      if (e is ApiError && e.code == 401 && loggedIn) {
        // Login expired or was revoked: back to the login screen.
        _timer?.cancel();
        await logout();
        return;
      }
      online = false; // keep showing last data
    }
    notifyListeners();
  }

  void _checkNewAlerts(bool first) {
    final fresh =
        openAlerts
            .where(
              (a) =>
                  !_seen.contains(a.id) &&
                  a.level != 'info' &&
                  a.status == 'open',
            )
            .toList()
          ..sort((a, b) => (b.isDanger ? 1 : 0) - (a.isDanger ? 1 : 0));
    _seen.addAll(openAlerts.where((a) => a.status == 'open').map((a) => a.id));
    if (fresh.isEmpty) return;
    final a = fresh.first;
    popup = a;
    Phone.vibrate(a.level);
    Phone.notify(
      '${tr('level.${a.level}', lang)} · ${manholeName(a.manholeId)}',
      '${tr('type.${a.type}', lang)}. ${neverSafe(lang)}',
    );
    Phone.say(alertSpeech(a), lang);
  }

  String manholeName(String id) =>
      manholes.where((m) => m.id == id).firstOrNull?.name ?? id;

  String alertSpeech(Alert a) {
    final parts = a.messageKey.split('.');
    final type = parts.length > 1 ? parts[1] : a.type;
    final level = parts.length > 2 ? parts[2] : a.level;
    return [
      tr('level.$level', lang),
      manholeName(a.manholeId),
      tr('type.$type', lang),
      if (level == 'danger') tr('moveAway', lang),
      neverSafe(lang),
    ].join('. ');
  }

  /// Alerts the backend would not let this worker acknowledge (HTTP 403).
  final Set<String> ackBlocked = {};

  Future<void> acknowledge(Alert a) async {
    await Phone.stopVibration();
    await Phone.stopSpeaking();
    if (popup?.id == a.id) popup = null;
    notifyListeners();
    try {
      await api.ackAlert(a.id, wid);
      ackBlocked.remove(a.id);
    } on ApiError catch (e) {
      // Backend allows ack only at a manhole where this worker has an open task.
      if (e.code == 403) {
        ackBlocked.add(a.id);
        Phone.say(tr('askSupervisor', lang), lang);
      }
    } catch (_) {}
    await refresh();
  }

  Future<void> acceptTask(Task t) async {
    await api.acceptTask(t.id);
    await refresh();
  }

  Future<void> doneTask(Task t) async {
    await api.doneTask(t.id);
    await refresh();
  }

  Future<void> checkin(String manholeId, {String? taskId}) async {
    final loc = await Phone.location();
    await api.checkin({
      'worker_id': wid,
      'manhole_id': manholeId,
      'task_id': taskId,
      'ts': DateTime.now().toUtc().toIso8601String(),
      'lat': loc.lat,
      'lon': loc.lon,
    });
    await refresh();
  }

  /// Returns true if the server got it. The UI always offers call/SMS too.
  Future<bool> sendEmergency({String? manholeId}) async {
    final loc = await Phone.location();
    try {
      await api.emergency({
        'worker_id': wid,
        'manhole_id': manholeId,
        'ts': DateTime.now().toUtc().toIso8601String(),
        'lat': loc.lat,
        'lon': loc.lon,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  void runDemoScenario(String name) {
    final a = api;
    if (a is MockApi) {
      a.runScenario(name);
      refresh();
    }
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
