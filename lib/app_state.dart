// App state: polls the backend every 5 s and raises new alerts.
import 'dart:async';
import 'dart:convert';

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

  /// Number used at the last sign-in, filled in again after log out.
  String? lastPhone;
  String get wid => worker?.id ?? workerId;

  /// App start: language + saved login. Shows the login screen if no session.
  Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    lang = prefs.getString('lang') ?? 'en';
    Phone.muted = prefs.getBool('muted') ?? false;
    final savedId = prefs.getString('worker_id');
    lastPhone = prefs.getString('last_phone');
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
    try {
      _pendingOut = (jsonDecode(prefs.getString('pending_out') ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final q = prefs.getString('queued_checkin');
      if (q != null) _queuedBody = Map<String, dynamic>.from(jsonDecode(q));
    } catch (_) {}
    final v = prefs.getString('visit');
    if (v != null) {
      try {
        visit = Visit.fromJson(jsonDecode(v));
      } catch (_) {}
    }
    loaded = true;
    notifyListeners();
    if (loggedIn) {
      _startPolling();
      _startTracking();
    }
  }

  /// Returns null on success, or an error key for the UI.
  Future<String?> login(String phone, String pin) async {
    try {
      worker = await api.login(phone, pin);
    } on ApiError catch (e) {
      // 400/401/404 = wrong phone or PIN. Anything else is a server problem.
      if (e.code == 429) return 'tooMany';
      if (e.code == 403) return 'blocked';
      return e.code < 500 ? 'wrongPin' : 'noNet';
    } catch (_) {
      // Mock login throws a plain Exception for a wrong PIN.
      return api.isMock ? 'wrongPin' : 'noNet';
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('worker_id', worker!.id);
    lastPhone = phone.replaceAll(RegExp(r'\D'), '');
    await prefs.setString('last_phone', lastPhone!);
    final api0 = api;
    if (api0 is RealApi && api0.token != null) {
      await prefs.setString('token', api0.token!);
    }
    notifyListeners();
    _startPolling();
    return null;
  }

  /// New cleaner makes their own account. Returns null on success, or an error key.
  Future<String?> signup({
    required String name,
    required String phone,
    required String pin,
    String? supervisorPhone,
  }) async {
    try {
      worker = await api.signup({
        'name': name,
        'phone': '+91$phone',
        'pin': pin,
        'lang': lang,
        if (supervisorPhone != null) 'supervisor_phone': '+91$supervisorPhone',
      });
    } on ApiError catch (e) {
      return switch (e.code) {
        409 => 'phoneTaken',
        429 => 'tooMany',
        403 => 'blocked',
        _ => e.code < 500 ? 'wrongPin' : 'noNet',
      };
    } catch (_) {
      return 'noNet';
    }
    await _afterSignIn(phone);
    return null;
  }

  Future<void> _afterSignIn(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('worker_id', worker!.id);
    lastPhone = phone.replaceAll(RegExp(r'\D'), '');
    await prefs.setString('last_phone', lastPhone!);
    final api0 = api;
    if (api0 is RealApi && api0.token != null) {
      await prefs.setString('token', api0.token!);
    }
    notifyListeners();
    _startPolling();
  }

  Future<void> logout() async {
    _timer?.cancel();
    await Phone.stopTracking();
    worker = null;
    manholes = [];
    openAlerts = [];
    tasks = [];
    popup = null;
    _seen.clear();
    visit = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('visit');
    await prefs.remove('queued_checkin');
    await prefs.remove('worker_id');
    await prefs.remove('token');
    notifyListeners();
  }

  void _startPolling() {
    _timer?.cancel();
    refresh(first: true);
    _timer = Timer.periodic(pollEvery, (_) {
      // Runs even with no internet, so the overdue alarm always sounds.
      _checkOverdue();
      refresh();
    });
  }

  bool get muted => Phone.muted;

  /// Voice on/off. Saved, so it stays off after a restart.
  Future<void> toggleMute() async {
    Phone.muted = !Phone.muted;
    if (Phone.muted) await Phone.stopSpeaking();
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('muted', Phone.muted);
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
      await _flushPendingOut();
      await _syncVisit();
      _checkNewAlerts(first);
      _checkBackToNormal();
    } catch (e) {
      debugPrint('refresh failed: $e');
      // 401 = login expired; 403 on a normal poll = account blocked by admin.
      if (e is ApiError && (e.code == 401 || e.code == 403) && loggedIn) {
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
    final here = visit != null && visit!.manholeId == a.manholeId;
    (a.isDanger || here ? Phone.alarm : Phone.notify)(
      '${tr('level.${a.level}', lang)} · ${manholeName(a.manholeId)}',
      '${tr('type.${a.type}', lang)}. ${neverSafe(lang)}',
    );
    // Same problem at the same manhole again within 10 min: show it, but don't talk again.
    final key = '${a.manholeId}/${a.type}';
    final last = _spokenAt[key];
    if (last == null || DateTime.now().difference(last) > speakCooldown) {
      _spokenAt[key] = DateTime.now();
      Phone.say(alertSpeech(a), lang);
    }
  }

  static const speakCooldown = Duration(minutes: 10);
  final Map<String, DateTime> _spokenAt = {};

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
    await Phone.stopAlarm();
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

  // ---------- Site visit: QR check-in -> "down there" card -> I'm out ----------

  /// How long a cleaner may stay before the supervisor is called.
  static const visitLength = Duration(minutes: 45);

  /// The open site visit on this phone, or null.
  Visit? visit;

  /// Last "down there" state of the visit's manhole, for the back-to-normal alert.
  String? _lastDown;

  Manhole? manholeById(String id) =>
      manholes.where((m) => m.id == id).firstOrNull;

  /// "normal" | "gas" | "water" | "alert" | "offline" for the visit's manhole.
  /// Data counts as current only if the last poll worked in the last 30 s.
  bool get dataFresh =>
      online &&
      lastUpdate != null &&
      DateTime.now().difference(lastUpdate!) < const Duration(seconds: 30);

  /// "normal" | "gas" | "water" | "alert" | "offline" | "nonet" for the visit's manhole.
  /// With no fresh data it is never "normal": old green must not look current.
  String? get visitDown {
    if (visit == null) return null;
    if (!dataFresh) return 'nonet';
    return downThere(manholeById(visit!.manholeId), openAlerts);
  }

  Future<void> _saveVisit() async {
    final prefs = await SharedPreferences.getInstance();
    if (visit == null) {
      await prefs.remove('visit');
    } else {
      await prefs.setString('visit', jsonEncode(visit!.toJson()));
    }
    if (_queuedBody == null || visit?.queued != true) {
      await prefs.remove('queued_checkin');
    } else {
      await prefs.setString('queued_checkin', jsonEncode(_queuedBody));
    }
  }

  Map<String, dynamic> _checkinBody(Visit v, Fix? fix, String? taskId) => {
    'worker_id': wid,
    'manhole_id': v.manholeId,
    'task_id': taskId,
    'ts': v.checkinAt.toUtc().toIso8601String(),
    'expected_out_at': v.expectedOutAt.toUtc().toIso8601String(),
    'lat': fix?.lat,
    'lon': fix?.lon,
    ...?fix?.toJson(),
    'source': 'qr',
    'created_offline': v.queued,
  };

  DateTime? _lastSentFix;

  /// Live location during a visit: at most one point per 30 s to the server.
  void _onFix(Fix f) {
    final v = visit;
    if (v == null || v.id == null) return;
    final t = _lastSentFix;
    if (t != null &&
        DateTime.now().difference(t) < const Duration(seconds: 30)) {
      return;
    }
    _lastSentFix = DateTime.now();
    api.sendLocation(v.id!, f.toJson()).catchError((e) {
      debugPrint('location not sent: $e');
    });
  }

  void _startTracking() {
    if (visit != null) Phone.startTracking(_onFix);
  }

  Map<String, dynamic>? _queuedBody;

  /// Records arrival. Returns true if the server got it now, false if it was
  /// saved on the phone (no internet) and will be sent later.
  Future<bool> checkin(String manholeId, {String? taskId}) async {
    // Don't wait for GPS: record the visit now with the fix already held
    // (the scan screen started looking when it opened); send a fix later.
    final l = Phone.last;
    final fix = l != null && l.age < const Duration(minutes: 2) ? l : null;
    final now = DateTime.now();
    final v = Visit(manholeId, now, now.add(visitLength));
    visit = v;
    _lastDown = null;
    _overdueWarned = false;
    var sent = true;
    try {
      final r = await api.checkin(_checkinBody(v, fix, taskId));
      _applyServerVisit(r);
    } catch (e) {
      debugPrint('checkin failed: $e');
      if (e is ApiError && e.code < 500 && e.code != 408) {
        visit = null; // server said no (e.g. unknown manhole): don't keep it
        await _saveVisit();
        notifyListeners();
        rethrow;
      }
      v.queued = true;
      _queuedBody = _checkinBody(v, fix, taskId);
      sent = false;
    }
    await _saveVisit();
    _startTracking();
    if (fix == null) {
      unawaited(
        Phone.bestFix().then((f) {
          if (f != null) _onFix(f);
        }),
      );
    }
    notifyListeners();
    unawaited(refresh());
    return sent;
  }

  void _applyServerVisit(Map<String, dynamic> r) {
    final v = visit;
    if (v == null) return;
    if (r['visit_id'] != null) v.id = r['visit_id'].toString();
    v.queued = false;
    final out = DateTime.tryParse(r['expected_out_at'] ?? '');
    if (out != null && out.isAfter(v.checkinAt)) {
      visit = Visit(v.manholeId, v.checkinAt, out.toLocal(), id: v.id);
    }
  }

  /// Sends a queued (offline) check-in, and drops a visit the server closed.
  Future<void> _syncVisit() async {
    final v = visit;
    if (v == null) return;
    if (v.queued) {
      try {
        final body = _queuedBody ?? _checkinBody(v, Phone.last, null);
        body['created_offline'] = true;
        _applyServerVisit(await api.checkin(body));
        _queuedBody = null;
        await _saveVisit();
      } catch (e) {
        debugPrint('queued checkin still not sent: $e');
      }
      return;
    }
    if (v.id == null) return;
    try {
      final s = await api.myVisit();
      // Supervisor closed it, or a newer visit replaced it.
      if (s == null || s['visit_id']?.toString() != v.id) {
        visit = null;
        await Phone.stopTracking();
        await _saveVisit();
      }
    } catch (_) {}
  }

  /// "I'm out". Always clears the visit on the phone; tells the server if it can.
  /// "I'm out" taps not yet confirmed by the server. Saved on the phone and
  /// retried on every poll, so the dashboard never keeps a cleaner "on site".
  /// Each: {visit_id} or, for a check-in that never got sent, {checkin: body}; plus ts.
  List<Map<String, dynamic>> _pendingOut = [];
  bool get outPending => _pendingOut.isNotEmpty;

  Future<void> _savePending() async {
    final prefs = await SharedPreferences.getInstance();
    if (_pendingOut.isEmpty) {
      await prefs.remove('pending_out');
    } else {
      await prefs.setString('pending_out', jsonEncode(_pendingOut));
    }
  }

  Future<void> _flushPendingOut() async {
    for (final p in List.of(_pendingOut)) {
      try {
        var id = p['visit_id']?.toString();
        if (id == null && p['checkin'] != null) {
          final r = await api.checkin(Map<String, dynamic>.from(p['checkin']));
          id = r['visit_id']?.toString();
          p['visit_id'] = id;
          p.remove('checkin');
          await _savePending();
        }
        if (id != null) await api.checkout(id, at: DateTime.parse(p['ts']));
        _pendingOut.remove(p);
        await _savePending();
      } catch (e) {
        debugPrint('pending I am out not sent yet: $e');
        return;
      }
    }
  }

  /// "I'm out". Returns true if the server has it now; false = saved, sent later.
  Future<bool> checkout() async {
    final v = visit;
    if (v == null) return true;
    final now = DateTime.now();
    var ok = true;
    try {
      if (v.id == null) throw StateError('check-in not sent yet');
      await api.checkout(v.id!, at: now);
    } catch (e) {
      debugPrint('checkout failed: $e');
      ok = false;
      _pendingOut.add({
        'visit_id': v.id,
        if (v.id == null)
          'checkin': _queuedBody ?? _checkinBody(v, Phone.last, null),
        'ts': now.toUtc().toIso8601String(),
      });
      await _savePending();
    }
    visit = null;
    _lastDown = null;
    _queuedBody = null;
    _overdueWarned = false;
    await Phone.stopTracking();
    await Phone.stopAlarm();
    await _saveVisit();
    notifyListeners();
    unawaited(refresh());
    return ok;
  }

  /// When the visit's manhole goes from an alert back to no alert, say so.
  /// Never "you can go down": only "ask your supervisor".
  bool _overdueWarned = false;

  void _checkOverdue() {
    final v = visit;
    if (v == null || !v.overdue || _overdueWarned) return;
    _overdueWarned = true;
    Phone.alarm(manholeName(v.manholeId), tr('overdue', lang));
    Phone.say(tr('overdue', lang), lang);
    notifyListeners();
  }

  void _checkBackToNormal() {
    final d = visitDown;
    if (d == null) return;
    final was = _lastDown;
    _lastDown = d;
    if (was != null && was != 'normal' && d == 'normal') {
      final msg = tr('backNormal', lang);
      Phone.notify(manholeName(visit!.manholeId), msg);
      Phone.say(msg, lang);
    }
  }

  /// Returns true if the server got it. The UI always offers call/SMS too.
  /// Sends at once with the best fix already held (no waiting for GPS).
  /// The server fills in the visit's or manhole's location if we have none.
  /// Then it tries for a fresh fix and adds it to the open visit.
  Future<bool> sendEmergency({String? manholeId}) async {
    final l = Phone.last;
    final fix = l != null && l.age < const Duration(minutes: 10) ? l : null;
    var ok = true;
    try {
      await api.emergency({
        'worker_id': wid,
        // The manhole the cleaner checked in at, so the admin sees where.
        'manhole_id': manholeId ?? visit?.manholeId,
        'ts': DateTime.now().toUtc().toIso8601String(),
        'lat': fix?.lat,
        'lon': fix?.lon,
        ...?fix?.toJson(),
      });
    } catch (_) {
      ok = false;
    }
    unawaited(
      Phone.bestFix(quick: true).then((f) {
        if (f != null) {
          _lastSentFix = null;
          _onFix(f);
        }
      }),
    );
    return ok;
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
