// Data shapes from the shared data contract v0.2
// (/mnt/project-files/contracts/data-contract-v0.1.md).

class Worker {
  final String id, name, phone, lang, supervisorPhone;
  Worker(this.id, this.name, this.phone, this.lang, this.supervisorPhone);
  factory Worker.fromJson(Map<String, dynamic> j) => Worker(
    j['id'],
    j['name'] ?? '',
    j['phone'] ?? '',
    j['lang'] ?? 'en',
    j['supervisor_phone'] ?? '',
  );
}

class Manhole {
  final String id, name;
  final bool simulated;
  final String? status; // backend: no_alert | warning | danger | offline
  final DateTime? lastReadingAt;
  Manhole(this.id, this.name, this.simulated, this.status, this.lastReadingAt);
  factory Manhole.fromJson(Map<String, dynamic> j) => Manhole(
    j['id'],
    j['name'] ?? j['id'],
    j['simulated'] == true,
    j['status'],
    DateTime.tryParse(j['last_reading_at'] ?? ''),
  );
}

class Alert {
  final String id, manholeId, type, level, messageKey, status;
  final DateTime createdAt;
  Alert(
    this.id,
    this.manholeId,
    this.type,
    this.level,
    this.messageKey,
    this.status,
    this.createdAt,
  );
  factory Alert.fromJson(Map<String, dynamic> j) => Alert(
    j['id'],
    j['manhole_id'],
    j['type'],
    j['level'],
    j['message_key'] ?? 'alert.${j['type']}.${j['level']}',
    j['status'] ?? 'open',
    DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
  );
  bool get isDanger => level == 'danger';
}

class Task {
  final String id, manholeId, type, titleKey, assignedBy, note;
  String status; // assigned | accepted | checked_in | done
  final DateTime? dueAt;
  Task(
    this.id,
    this.manholeId,
    this.type,
    this.titleKey,
    this.status,
    this.dueAt,
    this.assignedBy,
    this.note,
  );
  factory Task.fromJson(Map<String, dynamic> j) => Task(
    j['id'],
    j['manhole_id'],
    j['type'],
    j['title_key'] ?? 'task.${j['type']}',
    j['status'],
    DateTime.tryParse(j['due_at'] ?? ''),
    j['assigned_by'] ?? '',
    j['note'] ?? '',
  );
}

/// Red / amber / green / grey for one manhole, from its open alerts.
/// Green means only "no sensor alert". It never means safe to enter.
String manholeStatus(Manhole m, List<Alert> open) {
  // Backend (contract v0.3) sends no_alert / warning / danger / offline.
  const fromBackend = {
    'no_alert': 'green',
    'warning': 'amber',
    'danger': 'red',
    'offline': 'grey',
  };
  final mine = open.where((a) => a.manholeId == m.id).toList();
  final local = _fromAlerts(mine);
  final server = fromBackend[m.status];
  if (server == null) return local;
  // Show whichever is worse, so a manhole never looks better than its alerts.
  const rank = {'green': 0, 'grey': 1, 'amber': 2, 'red': 3};
  return rank[server]! >= rank[local]! ? server : local;
}

String _fromAlerts(List<Alert> mine) {
  if (mine.any((a) => a.type == 'device_offline')) return 'grey';
  if (mine.any((a) => a.level == 'danger')) return 'red';
  if (mine.any((a) => a.level == 'warning')) return 'amber';
  return 'green';
}

/// QR on each manhole holds plain text "SAFESEWER:MH-PN-001".
String? parseManholeQR(String? text) {
  final m = RegExp(r'^SAFESEWER:(MH-[A-Z]{2}-\d{3})$')
      .firstMatch((text ?? '').trim());
  return m?.group(1);
}

/// One site visit: from QR check-in until the cleaner taps "I'm out".
/// Stored on the phone too, so it survives an app restart or no internet.
class Visit {
  final String manholeId;
  String? id; // server visit_id; null until the server has it
  final DateTime checkinAt, expectedOutAt;
  bool queued; // true = scanned offline, not yet sent

  Visit(
    this.manholeId,
    this.checkinAt,
    this.expectedOutAt, {
    this.id,
    this.queued = false,
  });

  Map<String, dynamic> toJson() => {
    'manhole_id': manholeId,
    'visit_id': id,
    'checkin_at': checkinAt.toUtc().toIso8601String(),
    'expected_out_at': expectedOutAt.toUtc().toIso8601String(),
    'queued': queued,
  };

  factory Visit.fromJson(Map<String, dynamic> j) => Visit(
    j['manhole_id'],
    DateTime.parse(j['checkin_at']).toLocal(),
    DateTime.parse(j['expected_out_at']).toLocal(),
    id: j['visit_id']?.toString(),
    queued: j['queued'] == true,
  );

  Duration get left => expectedOutAt.difference(DateTime.now());
  bool get overdue => left.isNegative;
}

/// What the "down there" card shows: normal, gas, water or offline.
/// Worst first. 'normal' only means no sensor alert right now.
String downThere(Manhole? m, List<Alert> open) {
  if (m == null) return 'offline';
  final mine = open.where((a) => a.manholeId == m.id).toList();
  bool has(bool Function(Alert) f) => mine.any(f);
  if (has((a) => a.type.contains('gas') && a.level != 'info')) return 'gas';
  if (has((a) => a.type.contains('water') && a.level != 'info')) return 'water';
  final s = manholeStatus(m, open);
  if (s == 'grey') return 'offline';
  if (s == 'red' || s == 'amber') return 'alert';
  return 'normal';
}
