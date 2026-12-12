// Colours, font and small shared styles. Matches the Figma design
// "SafeSewer Cleaner App - Design".
import 'package:material_ui/material_ui.dart';

class K {
  static const ink = Color(0xFF0F172A);
  static const sub = Color(0xFF5C6878);
  static const bg = Color(0xFFF4F6F8);
  static const white = Colors.white;
  static const brand = Color(0xFF0B5E64);
  static const brandDark = Color(0xFF074A4F);
  static const brandLight = Color(0xFFE2F4F3);
  static const line = Color(0xFFE2E7EC);
  static const red = Color(0xFFDC2626);
  static const redDark = Color(0xFF991B1B);
  static const redBg = Color(0xFFFEE2E2);
  static const amber = Color(0xFFD97706);
  static const amberDark = Color(0xFF78450A);
  static const amberBg = Color(0xFFFEF3C7);
  static const green = Color(0xFF15803D);
  static const greenBg = Color(0xFFDCFCE7);
  static const grey = Color(0xFF64748B);
  static const greyBg = Color(0xFFE2E8F0);
  static const purple = Color(0xFF6E29B3);

  static const font = 'Mukta';

  static List<BoxShadow> shadow = [
    BoxShadow(
      color: ink.withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static TextStyle t(
    double size, [
    FontWeight w = FontWeight.w500,
    Color c = ink,
  ]) => TextStyle(
    fontFamily: font,
    fontSize: size,
    fontWeight: w,
    color: c,
    height: 1.2,
  );

  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    fontFamily: font,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: brand,
      primary: brand,
      surface: bg,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: font,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
  );
}

/// Status look for a manhole or alert: colour + icon + word together, never colour alone.
class Look {
  final Color fg, bg;
  final IconData icon;
  const Look(this.fg, this.bg, this.icon);
  static Look status(String s) => switch (s) {
    'red' => const Look(K.red, K.redBg, Icons.warning_rounded),
    'amber' => const Look(K.amber, K.amberBg, Icons.warning_rounded),
    'grey' => const Look(K.grey, K.greyBg, Icons.signal_wifi_off_rounded),
    _ => const Look(K.green, K.greenBg, Icons.check_circle_rounded),
  };
  static Look level(String l) => status(
    l == 'danger'
        ? 'red'
        : l == 'warning'
        ? 'amber'
        : 'grey',
  );
}
