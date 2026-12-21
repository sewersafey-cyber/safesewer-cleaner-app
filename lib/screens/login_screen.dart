// Sign in: choose language, enter mobile number, then 4-digit password on a big keypad.
// The number is remembered on the phone, so signing back in after log out is quick.
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final AppState app;
  const LoginScreen(this.app, {super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  bool _pinStep = false;
  String _pin = '';
  String? _error;
  bool _busy = false;

  String get lang => widget.app.lang;

  @override
  void initState() {
    super.initState();
    final last = widget.app.lastPhone;
    if (last != null) _phone.text = last;
  }

  bool get _phoneOk => _phone.text.replaceAll(RegExp(r'\D'), '').length == 10;

  Future<void> _key(String k) async {
    if (_busy) return;
    setState(() {
      _error = null;
      if (k == 'del') {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else if (_pin.length < 4) {
        _pin += k;
      }
    });
    if (_pin.length == 4) {
      setState(() => _busy = true);
      final err = await widget.app.login(_phone.text, _pin);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (err != null) {
          _error = tr(err, lang);
          _pin = '';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.app,
    builder: (context, _) =>
        Scaffold(body: _pinStep ? _pinView() : _phoneView()),
  );

  Widget _phoneView() => SingleChildScrollView(
    child: Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 290,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [K.brandDark, Color(0xFF0F7678)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(right: -70, top: -90, child: _bubble(260, 0.07)),
                  Positioned(left: -50, bottom: -60, child: _bubble(160, 0.05)),
                  SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Dot(
                              76,
                              Colors.white.withValues(alpha: 0.16),
                              const Icon(
                                Icons.shield_rounded,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'SafeSewer',
                              style: K.t(32, FontWeight.w800, Colors.white),
                            ),
                            Text(
                              tr('appTag', lang),
                              style: K.t(
                                16,
                                FontWeight.w500,
                                const Color(0xFFD8F2EF),
                              ),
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
        Transform.translate(
          offset: const Offset(0, -46),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr('chooseLanguage', lang),
                    style: K.t(15, FontWeight.w600, K.sub),
                  ),
                  const SizedBox(height: 8),
                  LangSwitch(widget.app),
                  const SizedBox(height: 16),
                  Text(
                    tr('mobileNumber', lang),
                    style: K.t(15, FontWeight.w600, K.sub),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    maxLength: 11,
                    style: K.t(21, FontWeight.w600),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '98765 43210',
                      hintStyle: K.t(21, FontWeight.w500, K.line),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 14, right: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_rounded, color: K.brand),
                            const SizedBox(width: 8),
                            Text('+91', style: K.t(20, FontWeight.w600)),
                          ],
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: K.line, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: K.brand, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  BigButton(
                    tr('continue', lang),
                    onTap: _phoneOk
                        ? () => setState(() => _pinStep = true)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  BigButton(
                    tr('newHere', lang),
                    icon: Icons.person_add_alt_1_rounded,
                    outline: true,
                    fg: K.brand,
                    height: 52,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            SignupScreen(widget.app, phone: _phone.text),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, size: 18, color: K.sub),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr('forgotPin', lang),
                          style: K.t(14, FontWeight.w500, K.sub),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (widget.app.api.isMock)
          Text(
            tr('demoLogin', lang),
            style: K.t(14, FontWeight.w600, K.purple),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 14, 32, 24),
          child: Row(
            children: [
              const Icon(Icons.shield_rounded, size: 16, color: K.sub),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('safetyFirst', lang),
                  style: K.t(13, FontWeight.w500, K.sub),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _bubble(double s, double a) => Container(
    width: s,
    height: s,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: a),
      shape: BoxShape.circle,
    ),
  );

  Widget _pinView() => SafeArea(
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            iconSize: 30,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => setState(() {
              _pinStep = false;
              _pin = '';
              _error = null;
            }),
          ),
        ),
        Dot(
          84,
          K.brandLight,
          const Icon(Icons.person_rounded, color: K.brand, size: 46),
        ),
        const SizedBox(height: 10),
        Text('+91 ${_phone.text}', style: K.t(22, FontWeight.w700)),
        Text(tr('enterPin', lang), style: K.t(17, FontWeight.w500, K.sub)),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
          child: Text(
            tr('pinHint', lang),
            textAlign: TextAlign.center,
            style: K.t(14, FontWeight.w500, K.brand),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 9),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? K.brand : Colors.transparent,
                  border: Border.all(
                    color: i < _pin.length ? K.brand : K.sub,
                    width: 2,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          height: 64,
          child: Center(
            child: _busy
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      ),
                      if (!widget.app.api.isMock) ...[
                        const SizedBox(height: 8),
                        Text(
                          tr('waking', lang),
                          textAlign: TextAlign.center,
                          style: K.t(14, FontWeight.w500, K.sub),
                        ),
                      ],
                    ],
                  )
                : Text(_error ?? '', style: K.t(15, FontWeight.w700, K.red)),
          ),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['say', '0', 'del'],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      for (final k in row)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: _keyBtn(k),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 18, top: 6),
          child: Text(
            tr('forgotPin', lang),
            style: K.t(15, FontWeight.w600, K.brand),
          ),
        ),
      ],
    ),
  );

  Widget _keyBtn(String k) {
    final isIcon = k == 'say' || k == 'del';
    return SizedBox(
      height: 70,
      child: Material(
        color: isIcon ? Colors.transparent : K.white,
        elevation: isIcon ? 0 : 0.5,
        shadowColor: K.ink.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => k == 'say'
              ? speak(context, widget.app, tr('enterPin', lang))
              : _key(k),
          child: Center(
            child: isIcon
                ? Icon(
                    k == 'say'
                        ? Icons.volume_up_rounded
                        : Icons.backspace_rounded,
                    size: 30,
                    color: K.brand,
                  )
                : Text(k, style: K.t(30, FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

/// English / हिंदी / मराठी segmented switch.
class LangSwitch extends StatelessWidget {
  final AppState app;
  const LangSwitch(this.app, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: K.bg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (final l in langs)
          Expanded(
            child: GestureDetector(
              onTap: () => app.setLang(l.code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: app.lang == l.code ? K.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: app.lang == l.code ? K.shadow : null,
                ),
                child: Center(
                  child: Text(
                    l.label,
                    style: K.t(
                      17,
                      app.lang == l.code ? FontWeight.w700 : FontWeight.w500,
                      app.lang == l.code ? K.brand : K.sub,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
