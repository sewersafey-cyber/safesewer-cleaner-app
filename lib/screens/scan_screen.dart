// QR check-in. Each manhole QR holds "SAFESEWER:MH-PN-001".
// Check-in records arrival only. It never means it is safe to enter.
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide Phone;

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../phone.dart';

class ScanScreen extends StatefulWidget {
  final AppState app;
  final String? expectManhole;
  final String? taskId;
  const ScanScreen(this.app, {super.key, this.expectManhole, this.taskId});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _handle(String? raw) async {
    if (_busy) return;
    final lang = widget.app.lang;
    final id = parseManholeQR(raw);
    if (id == null) return setState(() => _error = tr('badQR', lang));
    if (widget.expectManhole != null && id != widget.expectManhole) {
      return setState(() => _error = '${tr('wrongManhole', lang)} ($id)');
    }
    _busy = true;
    // A task for this manhole that is waiting for check-in, if any.
    final taskId =
        widget.taskId ??
        widget.app.tasks
            .where((t) => t.manholeId == id && t.status == 'accepted')
            .firstOrNull
            ?.id;
    await widget.app.checkin(id, taskId: taskId);
    if (!mounted) return;
    final msg = '${tr('checkedIn', lang)}. ${tr('checkinNote', lang)}';
    Phone.say(msg, lang);
    await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.where_to_vote, size: 60, color: Colors.green),
        title: Text(
          '${tr('checkedIn', lang)}\n$id',
          textAlign: TextAlign.center,
        ),
        content: Text(
          tr('checkinNote', lang),
          style: const TextStyle(
            fontSize: 18,
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(c),
            child: Text(
              tr('understood', lang),
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final lang = app.lang;
    return Scaffold(
      appBar: AppBar(title: Text(tr('scanQR', lang))),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: (cap) => _handle(
                cap.barcodes.isEmpty ? null : cap.barcodes.first.rawValue,
              ),
              errorBuilder: (c, e) => Center(
                child: Icon(
                  Icons.no_photography,
                  size: 80,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
          if (_error != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade700,
              padding: const EdgeInsets.all(12),
              child: Text(
                _error!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (app.api.isMock)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    tr('demoPick', lang),
                    style: const TextStyle(fontSize: 16),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in app.manholes)
                        OutlinedButton(
                          onPressed: () => _handle('SAFESEWER:${m.id}'),
                          child: Text(
                            m.id,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
