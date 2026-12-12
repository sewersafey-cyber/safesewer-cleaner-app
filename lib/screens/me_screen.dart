import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'safety_screen.dart';

class MeScreen extends StatelessWidget {
  final AppState app;
  const MeScreen(this.app, {super.key});

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final w = app.worker;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Dot(
                84,
                K.brandLight,
                Text(
                  (w?.name ?? '?').characters.first,
                  style: K.t(38, FontWeight.w700, K.brand),
                ),
              ),
              const SizedBox(height: 10),
              Text(w?.name ?? '', style: K.t(24, FontWeight.w700)),
              Text(
                '${tr('workerId', lang)}: ${w?.id ?? ''}',
                style: K.t(15, FontWeight.w500, K.sub),
              ),
              if ((w?.phone ?? '').isNotEmpty)
                Text(w!.phone, style: K.t(15, FontWeight.w500, K.sub)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(tr('language', lang), style: K.t(15, FontWeight.w600, K.sub)),
        const SizedBox(height: 8),
        LangSwitch(app),
        const SizedBox(height: 16),
        _row(
          context,
          Icons.health_and_safety_rounded,
          tr('safety', lang),
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SafetyScreen(app)),
          ),
        ),
        const SizedBox(height: 10),
        if ((w?.supervisorPhone ?? '').isNotEmpty)
          _row(
            context,
            Icons.support_agent_rounded,
            '${tr('supervisor', lang)}: ${w!.supervisorPhone}',
            null,
          ),
        const SizedBox(height: 10),
        _row(
          context,
          Icons.logout_rounded,
          tr('logout', lang),
          app.logout,
          color: K.red,
        ),
      ],
    );
  }

  Widget _row(
    BuildContext c,
    IconData i,
    String label,
    VoidCallback? onTap, {
    Color color = K.brand,
  }) => SCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Dot(
          46,
          color == K.red ? K.redBg : K.brandLight,
          Icon(i, color: color, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            label,
            style: K.t(18, FontWeight.w700, color == K.red ? K.red : K.ink),
          ),
        ),
        if (onTap != null)
          const Icon(Icons.chevron_right_rounded, color: K.sub, size: 28),
      ],
    ),
  );
}
