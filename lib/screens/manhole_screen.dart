import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'alerts_screen.dart';
import 'scan_screen.dart';

class ManholeScreen extends StatelessWidget {
  final AppState app;
  final String manholeId;
  const ManholeScreen(this.app, this.manholeId, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final lang = app.lang;
      final m = app.manholes.firstWhere(
        (x) => x.id == manholeId,
        orElse: () => Manhole(manholeId, manholeId, false, null, null),
      );
      final s = manholeStatus(m, app.openAlerts);
      final look = Look.status(s);
      final alerts = app.openAlerts.where((a) => a.manholeId == m.id).toList();
      final speech = [
        m.name,
        tr('status.$s', lang),
        if (s == 'green') tr('status.green.sub', lang),
        ...alerts.map((a) => tr('type.${a.type}', lang)),
        neverSafe(lang),
      ].join('. ');
      return Scaffold(
        appBar: AppBar(
          title: Text(m.id),
          actions: [
            if (m.simulated)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SimTag(lang),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Dot(100, look.bg, Icon(look.icon, color: look.fg, size: 56)),
                  const SizedBox(height: 10),
                  Text(
                    statusWord(s, lang),
                    style: K.t(28, FontWeight.w800, look.fg),
                    textAlign: TextAlign.center,
                  ),
                  Text(m.name, style: K.t(18, FontWeight.w600, K.sub)),
                  if (s == 'green') ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: K.amberBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tr('status.green.sub', lang),
                        style: K.t(15, FontWeight.w600, K.amberDark),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            BigButton(
              tr('listen', lang),
              icon: Icons.volume_up_rounded,
              onTap: () => speak(context, app, speech),
            ),
            const SizedBox(height: 18),
            Text(tr('alertsHere', lang), style: K.t(20, FontWeight.w700)),
            const SizedBox(height: 10),
            if (alerts.isEmpty)
              Text(
                tr('noAlerts', lang),
                style: K.t(17, FontWeight.w500, K.sub),
              ),
            for (final a in alerts) ...[
              AlertCard(app, a),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 14),
            BigButton(
              tr('scanQR', lang),
              icon: Icons.qr_code_scanner_rounded,
              bg: K.ink,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScanScreen(app, expectManhole: m.id),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
