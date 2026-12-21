// "Down there" view after a QR check-in. Very simple on purpose:
// one big colour + word, one plain instruction, a timer and a big I'M OUT button.
// It never says safe and never says "you can go down".
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../phone.dart';
import '../theme.dart';
import '../widgets.dart' show hhmm;

class SiteScreen extends StatelessWidget {
  final AppState app;
  const SiteScreen(this.app, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final v = app.visit;
        if (v == null) {
          // Visit ended (I'm out, or closed by the supervisor).
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) Navigator.of(context).maybePop();
          });
          return const Scaffold();
        }
        return Scaffold(
          appBar: AppBar(title: Text(app.manholeName(v.manholeId))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [VisitCard(app, big: true)],
          ),
        );
      },
    );
  }
}

class VisitCard extends StatefulWidget {
  final AppState app;
  final bool big;
  const VisitCard(this.app, {super.key, this.big = false});
  @override
  State<VisitCard> createState() => _VisitCardState();
}

class _VisitCardState extends State<VisitCard> {
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  static String _mmss(Duration d) {
    final s = d.inSeconds.abs();
    return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _out() async {
    setState(() => _busy = true);
    final app = widget.app;
    final sent = await app.checkout();
    if (!mounted) return;
    final msg = tr(sent ? 'imOutDone' : 'outSaved', app.lang);
    Phone.say(msg, app.lang);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(msg, style: K.t(18, FontWeight.w600, K.white))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final lang = app.lang;
    final v = app.visit;
    if (v == null) return const SizedBox.shrink();
    final d = app.visitDown ?? 'offline';
    final (Color fg, Color bg, IconData icon) = switch (d) {
      'normal' => (K.green, K.greenBg, Icons.check_circle_rounded),
      'gas' => (K.red, K.redBg, Icons.cloud_rounded),
      'water' => (K.red, K.redBg, Icons.water_rounded),
      'alert' => (K.amber, K.amberBg, Icons.warning_rounded),
      'nonet' => (K.red, K.redBg, Icons.wifi_off_rounded),
      _ => (K.grey, K.greyBg, Icons.signal_wifi_off_rounded),
    };
    final left = v.left;
    final reading = app.manholeById(v.manholeId)?.lastReadingAt?.toLocal();
    final big = widget.big;
    return Container(
      decoration: BoxDecoration(
        color: K.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: K.shadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Big status block
          Container(
            color: bg,
            padding: EdgeInsets.all(big ? 24 : 16),
            child: Column(
              children: [
                Text(
                  '${tr('downThere', lang)} · ${v.manholeId}',
                  style: K.t(16, FontWeight.w600, K.sub),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: big ? 12 : 6),
                Icon(icon, size: big ? 96 : 56, color: fg),
                Text(
                  tr('dt.$d', lang),
                  style: K.t(big ? 40 : 28, FontWeight.w800, fg),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  tr('dt.$d.do', lang),
                  style: K.t(big ? 22 : 18, FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                // How old the reading is, so an old "Normal" never looks current.
                if (reading != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${tr('sensorReading', lang)}: ${hhmm(reading)} · '
                    '${DateTime.now().difference(reading).inMinutes} ${tr('minAgo', lang)}',
                    style: K.t(14, FontWeight.w600, K.sub),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          if (v.queued)
            Container(
              color: K.amberBg,
              padding: const EdgeInsets.all(10),
              child: Text(
                '${tr('notSent', lang)}. ${tr('savedOffline', lang)}',
                style: K.t(15, FontWeight.w600, K.amberDark),
              ),
            ),
          // Timer + I'M OUT
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (left.isNegative)
                  Text(
                    tr('overdue', lang),
                    style: K.t(18, FontWeight.w800, K.red),
                    textAlign: TextAlign.center,
                  )
                else
                  Text(
                    '${tr('timeLeft', lang)}  ${_mmss(left)}',
                    style: K.t(18, FontWeight.w700, K.ink),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  height: big ? 72 : 60,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: left.isNegative ? K.red : K.brand,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _busy ? null : _out,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.directions_walk_rounded, size: 30),
                          const SizedBox(width: 8),
                          Text(
                            tr('imOut', lang),
                            style: K.t(big ? 26 : 22, FontWeight.w800, K.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
