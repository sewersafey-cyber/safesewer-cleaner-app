import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'manhole_screen.dart';
import 'safety_screen.dart';
import 'scan_screen.dart';
import 'site_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState app;
  final void Function(int tab) goTo;
  const HomeScreen(this.app, {super.key, required this.goTo});

  void _push(BuildContext c, Widget w) =>
      Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

  void _demoControls(BuildContext context) {
    if (!app.api.isMock) return;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              title: Text(
                tr('demoControls', app.lang),
                style: K.t(18, FontWeight.w700),
              ),
            ),
            for (final s in const [
              (
                'normal',
                'Normal (close all alerts)',
                Icons.check_circle_rounded,
              ),
              ('gas', 'Gas rise DANGER at MH-PN-002', Icons.warning_rounded),
              (
                'blockage',
                'Gas + stagnant water DANGER at MH-PN-002',
                Icons.warning_rounded,
              ),
              (
                'water',
                'Water rise WARNING at MH-PN-001',
                Icons.water_drop_rounded,
              ),
              (
                'offline',
                'Sensor offline at MH-PN-001',
                Icons.signal_wifi_off_rounded,
              ),
            ])
              ListTile(
                leading: Icon(s.$3, color: K.brand),
                title: Text(s.$2, style: K.t(16)),
                onTap: () {
                  Navigator.pop(context);
                  app.runDemoScenario(s.$1);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final w = app.worker;
    final active = app.openAlerts.where((a) => a.level != 'info').toList()
      ..sort((a, b) => (b.isDanger ? 1 : 0) - (a.isDanger ? 1 : 0));
    final top = active.isEmpty ? null : active.first;
    return RefreshIndicator(
      onRefresh: app.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Header
          Row(
            children: [
              Dot(
                48,
                K.brandLight,
                Text(
                  (w?.name ?? '?').characters.first,
                  style: K.t(22, FontWeight.w700, K.brand),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onLongPress: () => _demoControls(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tr('hello', lang)}, ${w?.name ?? ''}',
                        style: K.t(22, FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(w?.id ?? '', style: K.t(14, FontWeight.w500, K.sub)),
                    ],
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: app.muted ? K.redBg : K.white,
                  shape: BoxShape.circle,
                  boxShadow: K.shadow,
                ),
                child: IconButton(
                  iconSize: 26,
                  tooltip: tr(app.muted ? 'voiceOff' : 'voiceOn', lang),
                  icon: Icon(
                    app.muted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    color: app.muted ? K.red : K.ink,
                  ),
                  onPressed: app.toggleMute,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: K.white,
                  shape: BoxShape.circle,
                  boxShadow: K.shadow,
                ),
                child: IconButton(
                  iconSize: 26,
                  icon: Badge(
                    isLabelVisible: app.unackedCount > 0,
                    label: Text('${app.unackedCount}'),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: K.ink,
                    ),
                  ),
                  onPressed: () => goTo(3),
                ),
              ),
            ],
          ),
          if (app.visit != null) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _push(context, SiteScreen(app)),
              child: VisitCard(app),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              app.online
                  ? Pill(
                      '${tr('live', lang)} · ${hhmm(app.lastUpdate)}',
                      fg: K.green,
                      bg: K.greenBg,
                      icon: Icons.circle,
                    )
                  : Pill(
                      tr('offline', lang),
                      fg: K.amberDark,
                      bg: K.amberBg,
                      icon: Icons.cloud_off_rounded,
                    ),
              if (app.manholes.any((m) => m.simulated)) SimTag(lang),
            ],
          ),
          const SizedBox(height: 16),
          // Alert banner
          if (top != null) ...[
            _AlertBanner(app, top, count: active.length, onTap: () => goTo(3)),
            const SizedBox(height: 18),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('myManholes', lang),
                  style: K.t(20, FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final m in app.manholes) ...[
            ManholeCard(
              app,
              m,
              onTap: () => _push(context, ManholeScreen(app, m.id)),
            ),
            const SizedBox(height: 12),
          ],
          if (app.manholes.any(
            (m) => manholeStatus(m, app.openAlerts) == 'green',
          ))
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: K.amberBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_rounded, color: K.amber, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tr('status.green.sub', lang),
                      style: K.t(14.5, FontWeight.w600, K.amberDark),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              _quick(
                context,
                Icons.qr_code_scanner_rounded,
                tr('step.scan', lang),
                () => _push(context, ScanScreen(app)),
              ),
              const SizedBox(width: 10),
              _quick(
                context,
                Icons.health_and_safety_rounded,
                tr('safety', lang),
                () => _push(context, SafetyScreen(app)),
              ),
              const SizedBox(width: 10),
              _quick(
                context,
                Icons.volume_up_rounded,
                tr('listen', lang),
                () => speak(context, app, _summary()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _summary() {
    final lang = app.lang;
    return [
      for (final m in app.manholes)
        '${m.name}: ${tr('status.${manholeStatus(m, app.openAlerts)}', lang)}',
      neverSafe(lang),
    ].join('. ');
  }

  Widget _quick(
    BuildContext c,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) => Expanded(
    child: SCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        children: [
          Dot(46, K.brandLight, Icon(icon, color: K.brand, size: 25)),
          const SizedBox(height: 6),
          Text(
            label,
            style: K.t(15, FontWeight.w700),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    ),
  );
}

class _AlertBanner extends StatelessWidget {
  final AppState app;
  final Alert a;
  final int count;
  final VoidCallback onTap;
  const _AlertBanner(
    this.app,
    this.a, {
    required this.count,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final c = a.isDanger ? K.red : K.amber;
    final lang = app.lang;
    return Container(
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              children: [
                Dot(
                  50,
                  Colors.white.withValues(alpha: 0.2),
                  const Icon(
                    Icons.warning_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${count > 1 ? '$count × ' : ''}${tr(a.isDanger ? 'banner.danger' : 'banner.warning', lang)}',
                        style: K.t(19, FontWeight.w800, Colors.white),
                      ),
                      Text(
                        '${tr('type.${a.type}', lang)} · ${app.manholeName(a.manholeId)}',
                        style: K.t(
                          14.5,
                          FontWeight.w500,
                          const Color(0xFFFFE1E1),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ManholeCard extends StatelessWidget {
  final AppState app;
  final Manhole m;
  final VoidCallback onTap;
  const ManholeCard(this.app, this.m, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final s = manholeStatus(m, app.openAlerts);
    final look = Look.status(s);
    return SCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
      child: Row(
        children: [
          Dot(58, look.bg, Icon(look.icon, color: look.fg, size: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: K.t(18, FontWeight.w700)),
                Text(m.id, style: K.t(13, FontWeight.w500, K.sub)),
                const SizedBox(height: 4),
                Pill(statusWord(s, app.lang), fg: look.fg, bg: look.bg),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: K.sub, size: 30),
        ],
      ),
    );
  }
}
