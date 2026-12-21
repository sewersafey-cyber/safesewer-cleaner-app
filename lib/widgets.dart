// Small shared building blocks for the v2 design.
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'i18n.dart';
import 'phone.dart';
import 'theme.dart';

class Pill extends StatelessWidget {
  final String text;
  final Color fg, bg;
  final IconData? icon;
  const Pill(
    this.text, {
    super.key,
    required this.fg,
    required this.bg,
    this.icon,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 3, 12, 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            text,
            style: K.t(13, FontWeight.w700, fg),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class SimTag extends StatelessWidget {
  final String lang;
  const SimTag(this.lang, {super.key});
  @override
  Widget build(BuildContext context) =>
      Pill(tr('simulated', lang), fg: Colors.white, bg: K.purple);
}

class Dot extends StatelessWidget {
  final double size;
  final Color bg;
  final Widget child;
  const Dot(this.size, this.bg, this.child, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
    child: child,
  );
}

/// White rounded card with soft shadow.
class SCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  const SCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = K.white,
  });
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      boxShadow: K.shadow,
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// Big full-width button.
class BigButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color bg, fg;
  final bool outline;
  final double height;
  const BigButton(
    this.label, {
    super.key,
    this.icon,
    this.onTap,
    this.bg = K.brand,
    this.fg = Colors.white,
    this.outline = false,
    this.height = 58,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Material(
      color: outline
          ? Colors.transparent
          : (onTap == null ? bg.withValues(alpha: 0.4) : bg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: outline ? BorderSide(color: fg, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg, size: 26),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                style: K.t(20, FontWeight.w700, fg),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Speaks text aloud in the chosen language.
Future<void> speak(BuildContext context, AppState app, String text) async {
  final ok = await Phone.say(text, app.lang, force: true);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(tr('noVoice', app.lang))));
  }
}

String hhmm(DateTime? d) {
  if (d == null) return '-';
  final l = d.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  return '$h:${l.minute.toString().padLeft(2, '0')} ${l.hour < 12 ? 'AM' : 'PM'}';
}

/// "Today 2:00 PM" / "Tomorrow" / "12/12".
String dueLabel(DateTime? d, String lang) {
  if (d == null) return '-';
  final l = d.toLocal();
  final now = DateTime.now();
  final day = DateTime(
    l.year,
    l.month,
    l.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (day == 0) return '${tr('today', lang)} ${hhmm(d)}';
  if (day == 1) return tr('tomorrow', lang);
  return '${l.day}/${l.month}';
}

/// Status word in capitals for English, as-is for Hindi/Marathi.
String statusWord(String s, String lang) => tr('status.$s', lang).toUpperCase();
