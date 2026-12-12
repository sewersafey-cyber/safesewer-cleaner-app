// Emergency: hold the big SOS button 2 s. Tells the server (which SMSes the
// supervisor and shows it on the dashboard) and always offers direct call/SMS.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../phone.dart';
import '../theme.dart';
import '../widgets.dart';

class SosScreen extends StatefulWidget {
  final AppState app;
  const SosScreen(this.app, {super.key});
  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController hold =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _fire();
        });
  String state = 'idle'; // idle | sending | sent | failed

  Future<void> _fire() async {
    setState(() => state = 'sending');
    Phone.vibrate('warning');
    final ok = await widget.app.sendEmergency();
    if (!mounted) return;
    setState(() => state = ok ? 'sent' : 'failed');
    hold.reset();
    Phone.say(
      tr(ok ? 'emergencySent' : 'emergencyFailed', widget.app.lang),
      widget.app.lang,
    );
  }

  @override
  void dispose() {
    hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final lang = app.lang;
    final sup = app.worker?.supervisorPhone ?? '';
    return Container(
      color: const Color(0xFFFEF2F2),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            tr('emergencyTitle', lang),
            style: K.t(28, FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            tr('sosHelp', lang),
            style: K.t(16, FontWeight.w500, K.sub),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Center(
            child: GestureDetector(
              onTapDown: (_) {
                if (state != 'sending') hold.forward();
              },
              onTapUp: (_) {
                if (!hold.isCompleted) hold.reverse();
              },
              onTapCancel: () {
                if (!hold.isCompleted) hold.reverse();
              },
              child: AnimatedBuilder(
                animation: hold,
                builder: (context, _) => SizedBox(
                  width: 250,
                  height: 250,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Dot(250, K.red.withValues(alpha: 0.08), const SizedBox()),
                      Dot(210, K.red.withValues(alpha: 0.14), const SizedBox()),
                      SizedBox(
                        width: 196,
                        height: 196,
                        child: CircularProgressIndicator(
                          value: hold.value,
                          strokeWidth: 8,
                          color: K.redDark,
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          color: K.red,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: K.red.withValues(alpha: 0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (state == 'sending')
                              const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            else
                              Text(
                                'SOS',
                                style: K.t(52, FontWeight.w800, Colors.white),
                              ),
                            Text(
                              tr('hold', lang),
                              style: K.t(
                                16,
                                FontWeight.w700,
                                const Color(0xFFFFD9D9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (state == 'sent' || state == 'failed') ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: state == 'sent' ? K.greenBg : K.amberBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    state == 'sent'
                        ? Icons.check_circle_rounded
                        : Icons.error_rounded,
                    color: state == 'sent' ? K.green : K.amber,
                    size: 32,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tr(
                        state == 'sent' ? 'emergencySent' : 'emergencyFailed',
                        lang,
                      ),
                      style: K.t(
                        17,
                        FontWeight.w700,
                        state == 'sent' ? K.green : K.amberDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            tr('orContact', lang),
            style: K.t(15, FontWeight.w600, K.sub),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          _contact(
            Icons.call_rounded,
            tr('callSupervisor', lang),
            tr('callSub', lang),
            () => Phone.call(sup),
          ),
          const SizedBox(height: 10),
          _contact(
            Icons.sms_rounded,
            tr('smsSupervisor', lang),
            tr('smsSub', lang),
            () => Phone.sms(
              sup,
              '${tr('emergencySms', lang)} ${app.worker?.name ?? ''} (${app.wid})',
            ),
          ),
          const SizedBox(height: 8),
          if (sup.isNotEmpty)
            Text(
              '${tr('supervisor', lang)}: $sup',
              style: K.t(14, FontWeight.w500, K.sub),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  Widget _contact(IconData i, String title, String sub, VoidCallback onTap) =>
      SCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Dot(50, K.redBg, Icon(i, color: K.red, size: 26)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: K.t(19, FontWeight.w700)),
                  Text(sub, style: K.t(13.5, FontWeight.w500, K.sub)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: K.sub, size: 28),
          ],
        ),
      );
}
