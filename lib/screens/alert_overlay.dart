// Full-screen alert shown when a new warning/danger arrives.
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class AlertOverlay extends StatelessWidget {
  final AppState app;
  final Alert alert;
  const AlertOverlay(this.app, this.alert, {super.key});

  @override
  Widget build(BuildContext context) {
    final lang = app.lang;
    final danger = alert.isDanger;
    final top = danger ? K.red : K.amber;
    final bottom = danger ? const Color(0xFF991414) : const Color(0xFFB45309);
    return Material(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight - 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Pill(
                        '${tr('alerts', lang).toUpperCase()} · ${hhmm(alert.createdAt)}',
                        fg: Colors.white,
                        bg: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: _Pulse(
                        child: Dot(
                          150,
                          Colors.white.withValues(alpha: 0.08),
                          Dot(
                            116,
                            Colors.white.withValues(alpha: 0.14),
                            Dot(
                              84,
                              Colors.white,
                              Icon(Icons.warning_rounded, color: top, size: 50),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr('level.${alert.level}', lang).toUpperCase(),
                      textAlign: TextAlign.center,
                      style: K.t(46, FontWeight.w800, Colors.white),
                    ),
                    Text(
                      '${app.manholeName(alert.manholeId)} · ${alert.manholeId}',
                      textAlign: TextAlign.center,
                      style: K.t(16, FontWeight.w500, const Color(0xFFFFE1E1)),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: K.white,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          _row(
                            Icons.warning_rounded,
                            top,
                            danger ? K.redBg : K.amberBg,
                            tr('type.${alert.type}', lang),
                            21,
                            FontWeight.w700,
                            K.ink,
                          ),
                          if (danger) ...[
                            const Divider(height: 22, color: K.line),
                            _row(
                              Icons.block_rounded,
                              K.red,
                              K.redBg,
                              tr('moveAway', lang),
                              18,
                              FontWeight.w600,
                              K.ink,
                            ),
                          ],
                          const Divider(height: 22, color: K.line),
                          _row(
                            Icons.shield_rounded,
                            K.brand,
                            K.brandLight,
                            neverSafe(lang),
                            15.5,
                            FontWeight.w500,
                            K.sub,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    BigButton(
                      tr(app.muted ? 'voiceOn' : 'voiceOff', lang),
                      icon: app.muted
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      outline: true,
                      fg: Colors.white,
                      onTap: app.toggleMute,
                    ),
                    const SizedBox(height: 12),
                    BigButton(
                      tr('listenAgain', lang),
                      icon: Icons.volume_up_rounded,
                      outline: true,
                      fg: Colors.white,
                      onTap: () => speak(context, app, app.alertSpeech(alert)),
                    ),
                    const SizedBox(height: 12),
                    BigButton(
                      tr('understood', lang),
                      icon: Icons.check_circle_rounded,
                      bg: Colors.white,
                      fg: top,
                      height: 62,
                      onTap: () => app.acknowledge(alert),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    IconData i,
    Color fg,
    Color bg,
    String text,
    double size,
    FontWeight w,
    Color c,
  ) => Row(
    children: [
      Dot(42, bg, Icon(i, color: fg, size: 24)),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: K.t(size, w, c))),
    ],
  );
}

/// Gentle pulsing so the alert is noticed.
class _Pulse extends StatefulWidget {
  final Widget child;
  const _Pulse({required this.child});
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(
      begin: 0.94,
      end: 1.04,
    ).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}
