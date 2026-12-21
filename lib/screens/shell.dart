// Main app frame: bottom navigation with a big red SOS button in the middle.
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../theme.dart';
import 'alerts_screen.dart';
import 'home_screen.dart';
import 'me_screen.dart';
import 'sos_screen.dart';
import 'tasks_screen.dart';

class Shell extends StatefulWidget {
  final AppState app;
  const Shell(this.app, {super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0; // 0 home, 1 tasks, 2 sos, 3 alerts, 4 me

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final pages = [
      HomeScreen(app, goTo: (i) => setState(() => tab = i)),
      TasksScreen(app),
      SosScreen(app, key: const ValueKey('sos')),
      AlertsScreen(app),
      MeScreen(app),
    ];
    return Scaffold(
      body: SafeArea(bottom: false, child: pages[tab]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: K.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Row(
              children: [
                _item(0, Icons.home_rounded, 'nav.home'),
                _item(
                  1,
                  Icons.assignment_rounded,
                  'nav.tasks',
                  badge: app.tasks.where((t) => t.status != 'done').length,
                ),
                Expanded(
                  child: Center(
                    heightFactor: 1,
                    child: GestureDetector(
                      onTap: () => setState(() => tab = 2),
                      child: Container(
                        width: 62,
                        height: 62,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: K.red,
                          shape: BoxShape.circle,
                          border: tab == 2
                              ? Border.all(color: K.redBg, width: 4)
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: K.red.withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Text(
                          'SOS',
                          style: K.t(18, FontWeight.w800, Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
                _item(
                  3,
                  Icons.notifications_rounded,
                  'nav.alerts',
                  badge: app.unackedCount,
                  badgeColor: K.red,
                ),
                _item(4, Icons.person_rounded, 'nav.me'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    int i,
    IconData icon,
    String key, {
    int badge = 0,
    Color badgeColor = K.brand,
  }) {
    final on = tab == i;
    final c = on ? K.brand : K.sub;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => tab = i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: badgeColor,
                label: Text('$badge'),
                child: Icon(icon, color: c, size: 28),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tr(key, widget.app.lang),
                  maxLines: 1,
                  softWrap: false,
                  style: K.t(12.5, on ? FontWeight.w700 : FontWeight.w500, c),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
