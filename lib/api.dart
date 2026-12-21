// All server calls. Uses the mock backend when apiBaseUrl is null.
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

abstract class Api {
  /// Cleaner login with mobile number + 4-digit PIN. Returns the worker, or throws.
  Future<Worker> login(String phone, String pin);
  Future<Worker> getWorker(String id);

  /// New cleaner sign-up (name, phone, pin, lang). Signs in, like login.
  Future<Worker> signup(Map<String, dynamic> body);
  Future<List<Manhole>> getManholes();

  /// Open + acknowledged alerts. A manhole stays red/amber until the alert is CLOSED,
  /// not just acknowledged.
  Future<List<Alert>> getActiveAlerts();
  Future<void> ackAlert(String id, String by);
  Future<List<Task>> getTasks(String workerId);
  Future<void> acceptTask(String id);
  Future<void> doneTask(String id);

  /// Starts a site visit. Returns the server reply (visit_id, expected_out_at, ...).
  Future<Map<String, dynamic>> checkin(Map<String, dynamic> body);

  /// "I'm out": closes the site visit.
  Future<void> checkout(String visitId, {DateTime? at});

  /// Live location point during a visit.
  Future<void> sendLocation(String visitId, Map<String, dynamic> fix);

  /// The worker's open site visit, or null.
  Future<Map<String, dynamic>?> myVisit();
  Future<void> emergency(Map<String, dynamic> body);
  bool get isMock;
}

Api createApi() => apiBaseUrl == null ? MockApi() : RealApi(apiBaseUrl!);

/// HTTP error from the backend. 401 = login expired, 403 = not allowed.
class ApiError implements Exception {
  final int code;
  ApiError(this.code);
  @override
  String toString() => 'HTTP $code';
}

class RealApi implements Api {
  final String base;
  RealApi(this.base);
  @override
  bool get isMock => false;

  Future<dynamic> _get(String path) async {
    final r = await http
        .get(Uri.parse('$base$path'), headers: _auth)
        .timeout(httpTimeout);
    if (r.statusCode >= 300) throw ApiError(r.statusCode);
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  Future<dynamic> _post(String path, [Map<String, dynamic>? body]) async {
    final r = await http
        .post(
          Uri.parse('$base$path'),
          headers: {'Content-Type': 'application/json', ..._auth},
          body: jsonEncode(body ?? {}),
        )
        .timeout(httpTimeout);
    if (r.statusCode >= 300) throw ApiError(r.statusCode);
    return r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
  }

  String? token;
  Map<String, String> get _auth =>
      token == null ? {} : {'Authorization': 'Bearer $token'};

  @override
  Future<Worker> login(String phone, String pin) async {
    final r = await _post('/auth/login', {'phone': phone, 'pin': pin});
    token = r['token'];
    return Worker.fromJson(r['worker']);
  }

  @override
  Future<Worker> signup(Map<String, dynamic> body) async {
    final r = await _post('/auth/signup', body);
    token = r['token'];
    return Worker.fromJson(r['worker']);
  }

  /// Who is logged in, from the saved token. Throws if the token expired.
  Future<Worker> me() async => Worker.fromJson(await _get('/auth/me'));

  @override
  Future<Worker> getWorker(String id) async =>
      Worker.fromJson(await _get('/workers/$id'));
  @override
  Future<List<Manhole>> getManholes() async => (await _get('/manholes') as List)
      .map((j) => Manhole.fromJson(j))
      .toList();
  @override
  // Backend: ?status=open returns every alert that is not closed (open + acknowledged).
  Future<List<Alert>> getActiveAlerts() async =>
      (await _get('/alerts?status=open') as List)
          .map((j) => Alert.fromJson(j))
          .where((a) => a.status != 'closed')
          .toList();

  @override
  Future<void> ackAlert(String id, String by) =>
      _post('/alerts/$id/ack', {'by': by});
  @override
  Future<List<Task>> getTasks(String workerId) async =>
      (await _get('/tasks?worker_id=${Uri.encodeComponent(workerId)}') as List)
          .map((j) => Task.fromJson(j))
          .toList();
  @override
  Future<void> acceptTask(String id) => _post('/tasks/$id/accept');
  @override
  Future<void> doneTask(String id) => _post('/tasks/$id/done');
  @override
  Future<Map<String, dynamic>> checkin(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _post('/checkins', body) ?? {});
  @override
  Future<void> checkout(String visitId, {DateTime? at}) => _post(
    '/checkins/${Uri.encodeComponent(visitId)}/checkout',
    {'ts': (at ?? DateTime.now()).toUtc().toIso8601String()},
  );
  @override
  Future<void> sendLocation(String visitId, Map<String, dynamic> fix) => _post(
    '/site-visits/${Uri.encodeComponent(visitId)}/location',
    {...fix, 'ts': fix['fix_at'], 'source': fix['location_source']},
  );

  @override
  Future<Map<String, dynamic>?> myVisit() async {
    final r = await _get('/site-visits/mine');
    final v = r is Map ? r['visit'] : null;
    return v == null ? null : Map<String, dynamic>.from(v);
  }

  @override
  Future<void> emergency(Map<String, dynamic> body) =>
      _post('/emergency', body);
}

/// Fake in-memory backend for the demo. Everything here is made-up demo data.
class MockApi implements Api {
  @override
  bool get isMock => true;
  int _seq = 100;
  final _worker = {
    'id': 'W-001',
    'name': 'Ramesh',
    'phone': '+919876543210',
    'lang': 'mr',
    'supervisor_phone': '+910000000001',
  };
  final _manholes = [
    {'id': 'MH-PN-001', 'name': 'Shivajinagar Upstream', 'simulated': true},
    {'id': 'MH-PN-002', 'name': 'Shivajinagar Downstream', 'simulated': true},
  ];
  final List<Map<String, dynamic>> _alerts = [];
  late final List<Map<String, dynamic>> _tasks = [
    {
      'id': 'TK-0001',
      'manhole_id': 'MH-PN-002',
      'type': 'cleaning',
      'title_key': 'task.cleaning',
      'status': 'assigned',
      'due_at': _in(3),
      'assigned_by': 'Supervisor',
      'note': '',
    },
    {
      'id': 'TK-0002',
      'manhole_id': 'MH-PN-001',
      'type': 'device_maintenance',
      'title_key': 'task.device_maintenance',
      'status': 'assigned',
      'due_at': _in(26),
      'assigned_by': 'Supervisor',
      'note': '',
    },
  ];
  final List<Map<String, dynamic>> log = [];

  static String _in(int h) =>
      DateTime.now().toUtc().add(Duration(hours: h)).toIso8601String();

  /// Tests set this to act like a phone with no internet.
  bool noInternet = false;
  Future<T> _d<T>(T v) => Future.delayed(const Duration(milliseconds: 40), () {
    if (noInternet) throw TimeoutException('no internet');
    return v;
  });

  /// Like POST /sim/scenario on the real backend: normal, gas, water, blockage, offline.
  void runScenario(String name) {
    for (final a in _alerts) {
      a['status'] = 'closed';
    }
    void add(String mh, String type, String level) => _alerts.add({
      'id': 'AL-000${++_seq}',
      'manhole_id': mh,
      'type': type,
      'level': level,
      'message_key': 'alert.$type.$level',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'status': 'open',
      'acknowledged_by': null,
    });
    if (name == 'gas') add('MH-PN-002', 'gas_rise', 'danger');
    if (name == 'water') add('MH-PN-001', 'water_rise', 'warning');
    if (name == 'blockage') add('MH-PN-002', 'gas_and_stagnant', 'danger');
    if (name == 'offline') add('MH-PN-001', 'device_offline', 'warning');
  }

  Map<String, dynamic>? _task(String id) =>
      _tasks.where((t) => t['id'] == id).firstOrNull;

  /// Demo account: 9876543210 / PIN 1234.
  @override
  Future<Worker> login(String phone, String pin) async {
    await _d(null);
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final last10 = digits.length >= 10
        ? digits.substring(digits.length - 10)
        : digits;
    if (last10 == '9876543210' && pin == '1234') {
      return Worker.fromJson(_worker);
    }
    throw Exception('wrong phone or PIN');
  }

  @override
  Future<Worker> getWorker(String id) => _d(Worker.fromJson(_worker));

  final List<Map<String, dynamic>> signups = [];

  @override
  Future<Worker> signup(Map<String, dynamic> body) async {
    await _d(null);
    final taken = [
      _worker['phone'],
      ...signups.map((w) => w['phone']),
    ].contains(body['phone']);
    if (taken) throw ApiError(409);
    final w = {'id': 'W-00${2 + signups.length}', ...body};
    signups.add(w);
    return Worker.fromJson(w);
  }

  @override
  Future<List<Manhole>> getManholes() => _d(
    _manholes
        .map(
          (m) => Manhole.fromJson({
            ...m,
            'last_reading_at': DateTime.now().toIso8601String(),
          }),
        )
        .toList(),
  );
  @override
  Future<List<Alert>> getActiveAlerts() => _d(
    _alerts.where((a) => a['status'] != 'closed').map(Alert.fromJson).toList(),
  );
  @override
  Future<void> ackAlert(String id, String by) async {
    for (final a in _alerts.where((a) => a['id'] == id)) {
      a['status'] = 'acknowledged';
      a['acknowledged_by'] = by;
    }
    await _d(null);
  }

  @override
  Future<List<Task>> getTasks(String workerId) =>
      _d(_tasks.map(Task.fromJson).toList());
  @override
  Future<void> acceptTask(String id) async {
    _task(id)?['status'] = 'accepted';
    await _d(null);
  }

  @override
  Future<void> doneTask(String id) async {
    _task(id)?['status'] = 'done';
    await _d(null);
  }

  Map<String, dynamic>? _visit;

  @override
  Future<Map<String, dynamic>> checkin(Map<String, dynamic> body) async {
    await _d(null); // throws first when "no internet"
    log.add({'kind': 'checkin', ...body});
    final id = body['task_id'];
    if (id != null) _task(id)?['status'] = 'checked_in';
    _visit = {
      'visit_id': '${++_seq}',
      'manhole_id': body['manhole_id'],
      'checkin_at': body['ts'],
      'expected_out_at': body['expected_out_at'],
      'status': 'on_site',
    };
    return _d(Map<String, dynamic>.from(_visit!));
  }

  @override
  Future<void> checkout(String visitId, {DateTime? at}) async {
    await _d(null); // throws first when "no internet"
    log.add({'kind': 'checkout', 'visit_id': visitId});
    _visit = null;
  }

  @override
  Future<Map<String, dynamic>?> myVisit() => _d(_visit);

  @override
  Future<void> sendLocation(String visitId, Map<String, dynamic> fix) async {
    await _d(null);
    log.add({'kind': 'location', 'visit_id': visitId, ...fix});
  }

  @override
  Future<void> emergency(Map<String, dynamic> body) async {
    log.add({'kind': 'emergency', ...body});
    await _d(null);
  }
}
