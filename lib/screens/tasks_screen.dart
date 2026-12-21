// Tasks with a 3-step picture guide: Accept -> Scan QR -> Finish.
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'scan_screen.dart';

class TasksScreen extends StatefulWidget {
  final AppState app;
  const TasksScreen(this.app, {super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool showDone = false;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final lang = app.lang;
    final todo = app.tasks.where((t) => t.status != 'done').toList();
    final done = app.tasks.where((t) => t.status == 'done').toList();
    final list = showDone ? done : todo;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(tr('myTasks', lang), style: K.t(28, FontWeight.w700)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE5EAED),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              _tab(
                '${tr('todo', lang)} · ${todo.length}',
                !showDone,
                () => setState(() => showDone = false),
              ),
              _tab(
                '${tr('doneTab', lang)} · ${done.length}',
                showDone,
                () => setState(() => showDone = true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                const Icon(Icons.task_alt_rounded, size: 72, color: K.line),
                Text(
                  tr('noTasks', lang),
                  style: K.t(20, FontWeight.w600, K.sub),
                ),
              ],
            ),
          ),
        for (final t in list) ...[TaskCard(app, t), const SizedBox(height: 14)],
      ],
    );
  }

  Widget _tab(String label, bool on, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: on ? K.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: on ? K.shadow : null,
        ),
        child: Center(
          child: Text(
            label,
            style: K.t(
              17,
              on ? FontWeight.w700 : FontWeight.w500,
              on ? K.brand : K.sub,
            ),
          ),
        ),
      ),
    ),
  );
}

class TaskCard extends StatelessWidget {
  final AppState app;
  final Task t;
  const TaskCard(this.app, this.t, {super.key});

  static IconData icon(String type) => switch (type) {
    'cleaning' => Icons.cleaning_services_rounded,
    'device_maintenance' => Icons.build_rounded,
    _ => Icons.visibility_rounded,
  };

  int get step => switch (t.status) {
    'assigned' => 0,
    'accepted' => 1,
    'checked_in' => 2,
    _ => 3,
  };

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final m = app.manholes.where((x) => x.id == t.manholeId).firstOrNull;
    final s = m == null ? 'green' : manholeStatus(m, app.openAlerts);
    return SCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Dot(
                52,
                K.brandLight,
                Icon(icon(t.type), color: K.brand, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr(t.titleKey, lang), style: K.t(20, FontWeight.w700)),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: K.sub,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${app.manholeName(t.manholeId)} · ${t.manholeId}',
                            style: K.t(14, FontWeight.w500, K.sub),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    // Below the title, not beside it: beside it squeezed the
                    // title to one word per line on small phones.
                    const SizedBox(height: 6),
                    Pill(
                      dueLabel(t.dueAt, lang),
                      fg: K.brand,
                      bg: K.brandLight,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (step < 3 && (s == 'red' || s == 'amber')) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: s == 'red' ? K.redBg : K.amberBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: s == 'red' ? K.red : K.amber,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(s == 'red' ? 'dangerHereWait' : 'warnHereWait', lang),
                      style: K.t(
                        14.5,
                        FontWeight.w700,
                        s == 'red' ? K.red : K.amberDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          _Stepper(step: step, lang: lang),
          const SizedBox(height: 14),
          if (step == 0)
            BigButton(
              tr('accept', lang),
              icon: Icons.check_rounded,
              onTap: () => app.acceptTask(t),
            ),
          if (step == 1)
            BigButton(
              tr('scanToCheckin', lang),
              icon: Icons.qr_code_scanner_rounded,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ScanScreen(app, expectManhole: t.manholeId, taskId: t.id),
                ),
              ),
            ),
          if (step == 2) ...[
            Text(
              tr('checkinNote', lang),
              style: K.t(14.5, FontWeight.w600, K.red),
            ),
            const SizedBox(height: 10),
            BigButton(
              tr('markDone', lang),
              icon: Icons.task_alt_rounded,
              bg: K.green,
              onTap: () => app.doneTask(t),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int step;
  final String lang;
  const _Stepper({required this.step, required this.lang});
  @override
  Widget build(BuildContext context) {
    const labels = ['step.accept', 'step.scan', 'step.finish'];
    final kids = <Widget>[];
    for (var i = 0; i < 3; i++) {
      final done = i < step, cur = i == step;
      kids.add(
        Flexible(
          flex: 2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Dot(
                36,
                done ? K.green : (cur ? K.brand : K.line),
                done
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 22,
                      )
                    : Text(
                        '${i + 1}',
                        style: K.t(
                          16,
                          FontWeight.w700,
                          cur ? Colors.white : K.sub,
                        ),
                      ),
              ),
              const SizedBox(height: 4),
              Text(
                tr(labels[i], lang),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: K.t(
                  13,
                  cur ? FontWeight.w700 : FontWeight.w500,
                  cur ? K.brand : K.sub,
                ),
              ),
            ],
          ),
        ),
      );
      if (i < 2) {
        kids.add(
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20, left: 4, right: 4),
              height: 3,
              decoration: BoxDecoration(
                color: i < step ? K.green : K.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: kids);
  }
}
