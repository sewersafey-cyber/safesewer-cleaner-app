// QR check-in. Each manhole QR holds "SAFESEWER:MH-PN-001".
// Check-in records arrival only. It never means it is safe to enter.
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide Phone;

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../phone.dart';
import 'site_screen.dart';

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

  @override
  void initState() {
    super.initState();
    // Start finding the location now, so it is ready when the QR is read.
    Phone.bestFix();
  }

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
    setState(() => _error = null);
    bool sent;
    try {
      sent = await widget.app.checkin(id, taskId: taskId);
    } catch (e) {
      // Server refused it (e.g. unknown manhole). Let the cleaner scan again.
      _busy = false;
      if (mounted) setState(() => _error = '${tr('noNet', lang)} ($e)');
      return;
    }
    if (!mounted) return;
    final msg = sent
        ? '${tr('checkedIn', lang)}. ${tr('checkinNote', lang)}'
        : tr('savedOffline', lang);
    Phone.say(msg, lang);
    // Straight to the simple "down there" view.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => SiteScreen(widget.app)),
    );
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
