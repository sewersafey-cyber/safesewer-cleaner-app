import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';

class SafetyScreen extends StatelessWidget {
  final AppState app;
  const SafetyScreen(this.app, {super.key});

  static IconData icon(String k) => switch (k) {
    'block' => Icons.block_rounded,
    'science' => Icons.sensors_rounded,
    'gear' => Icons.engineering_rounded,
    'group' => Icons.groups_rounded,
    'run' => Icons.directions_run_rounded,
    _ => Icons.sos_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final all = safetyRules.map((r) => r.text[lang] ?? r.text['en']!).join(' ');
    return Scaffold(
      appBar: AppBar(title: Text(tr('safety', lang))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          BigButton(
            tr('listen', lang),
            icon: Icons.volume_up_rounded,
            onTap: () => speak(context, app, all),
          ),
          const SizedBox(height: 14),
          for (final (i, r) in safetyRules.indexed) ...[
            SCard(
              onTap: () => speak(context, app, r.text[lang] ?? r.text['en']!),
              child: Row(
                children: [
                  Dot(
                    56,
                    i == 0 ? K.redBg : K.brandLight,
                    Icon(
                      icon(r.icon),
                      color: i == 0 ? K.red : K.brand,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      r.text[lang] ?? r.text['en']!,
                      style: K.t(18, FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
