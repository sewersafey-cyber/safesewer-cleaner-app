// SafeSewer cleaner app. Simple, big icons, voice alerts in English/Hindi/Marathi.
// The app NEVER says a manhole is safe to enter.
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'phone.dart';
import 'screens/alert_overlay.dart';
import 'screens/login_screen.dart';
import 'screens/shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Phone.init();
  final app = AppState();
  runApp(SafeSewerApp(app));
  app.start();
}

class SafeSewerApp extends StatelessWidget {
  final AppState app;
  const SafeSewerApp(this.app, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SafeSewer',
    debugShowCheckedModeBanner: false,
    theme: K.theme(),
    // The alert overlay sits above every screen, so a new danger alert always shows.
    // Big phone font settings broke words one per line; cap the scale.
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: PhoneFrame(
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) => Stack(
            children: [
              child!,
              if (app.popup != null)
                Positioned.fill(child: AlertOverlay(app, app.popup!)),
            ],
          ),
        ),
      ),
    ),
    home: ListenableBuilder(
      listenable: app,
      builder: (context, _) => app.loaded
          ? (app.loggedIn ? Shell(app) : LoginScreen(app))
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
  );
}

/// On a wide screen (browser preview) show the app as a phone-sized column.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  const PhoneFrame({super.key, required this.child});
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF1E293B),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: child,
      ),
    ),
  );
}
