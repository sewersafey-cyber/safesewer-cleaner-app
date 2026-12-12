import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class AlertsScreen extends StatelessWidget {
  final AppState app;
  const AlertsScreen(this.app, {super.key});

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final list = [...app.openAlerts]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(tr('alerts', lang), style: K.t(28, FontWeight.w700)),
        const SizedBox(height: 14),
        if (list.isEmpty)
          SCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Dot(
                  72,
                  K.greenBg,
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: K.green,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  tr('allClear', lang),
                  style: K.t(20, FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  neverSafe(lang),
                  style: K.t(15, FontWeight.w500, K.sub),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        for (final a in list) ...[
          AlertCard(app, a),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class AlertCard extends StatelessWidget {
  final AppState app;
  final Alert a;
  const AlertCard(this.app, this.a, {super.key});

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final look = Look.level(a.level);
    final open = a.status == 'open';
    return Container(
      decoration: BoxDecoration(
        color: K.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: K.shadow,
        border: Border(left: BorderSide(color: look.fg, width: 6)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Dot(50, look.bg, Icon(look.icon, color: look.fg, size: 30)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('level.${a.level}', lang).toUpperCase(),
                      style: K.t(14, FontWeight.w800, look.fg),
                    ),
                    Text(
                      tr('type.${a.type}', lang),
                      style: K.t(19, FontWeight.w700),
                    ),
                    Text(
                      '${app.manholeName(a.manholeId)} · ${hhmm(a.createdAt)}',
                      style: K.t(14, FontWeight.w500, K.sub),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.block_rounded, color: K.red, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  neverSafe(lang),
                  style: K.t(14, FontWeight.w500, K.sub),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    foregroundColor: K.brand,
                    side: const BorderSide(color: K.brand, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.volume_up_rounded),
                  label: Text(
                    tr('listen', lang),
                    style: K.t(17, FontWeight.w700, K.brand),
                  ),
                  onPressed: () => speak(context, app, app.alertSpeech(a)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: open
                    ? FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          backgroundColor: look.fg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(
                          tr('understood', lang),
                          style: K.t(17, FontWeight.w700, Colors.white),
                        ),
                        onPressed: () => app.acknowledge(a),
                      )
                    : Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: K.bg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.done_all_rounded, color: K.sub),
                            const SizedBox(width: 6),
                            Text(
                              tr('seen', lang),
                              style: K.t(16, FontWeight.w600, K.sub),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          if (open && app.ackBlocked.contains(a.id)) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.support_agent_rounded, color: K.red, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr('askSupervisor', lang),
                    style: K.t(15, FontWeight.w700, K.red),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
