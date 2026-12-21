// New cleaner sign-up: name, mobile number, choose a 4-digit password (twice),
// language. Saved on the server; the cleaner is signed in straight away.
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart' show LangSwitch;

class SignupScreen extends StatefulWidget {
  final AppState app;
  final String phone;
  const SignupScreen(this.app, {super.key, this.phone = ''});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  late final _phone = TextEditingController(text: widget.phone);
  final _pin = TextEditingController();
  final _pin2 = TextEditingController();
  final _sup = TextEditingController();
  bool _busy = false;
  String? _error;

  String get lang => widget.app.lang;
  String _d(String s) => s.replaceAll(RegExp(r'\D'), '');
  bool get _phoneOk => _d(_phone.text).length == 10;
  bool get _pinOk => RegExp(r'^\d{4}$').hasMatch(_pin.text);
  bool get _supOk => _sup.text.isEmpty || _d(_sup.text).length == 10;
  bool get _ok =>
      _name.text.trim().length >= 2 &&
      _phoneOk &&
      _pinOk &&
      _pin.text == _pin2.text &&
      _supOk;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await widget.app.signup(
      name: _name.text.trim(),
      phone: _d(_phone.text),
      pin: _pin.text,
      supervisorPhone: _sup.text.isEmpty ? null : _d(_sup.text),
    );
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    setState(() {
      _busy = false;
      _error = tr(err, lang);
    });
  }

  InputDecoration _dec(String hint, IconData icon, {String? prefix}) =>
      InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: K.t(18, FontWeight.w500, K.line),
        prefixIcon: Icon(icon, color: K.brand),
        prefixText: prefix,
        prefixStyle: K.t(18, FontWeight.w600),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: K.line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: K.brand, width: 2),
        ),
      );

  Widget _label(String k) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(tr(k, lang), style: K.t(15, FontWeight.w600, K.sub)),
  );

  @override
  Widget build(BuildContext context) {
    final mismatch = _pin2.text.isNotEmpty && _pin.text != _pin2.text;
    return Scaffold(
      appBar: AppBar(title: Text(tr('signUp', lang))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(tr('signUpSub', lang), style: K.t(16, FontWeight.w500, K.sub)),
          _label('chooseLanguage'),
          LangSwitch(widget.app),
          _label('yourName'),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            style: K.t(18, FontWeight.w600),
            onChanged: (_) => setState(() {}),
            decoration: _dec('Ramesh Pawar', Icons.person_rounded),
          ),
          _label('mobileNumber'),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            style: K.t(18, FontWeight.w600),
            onChanged: (_) => setState(() {}),
            decoration: _dec(
              '98765 43210',
              Icons.phone_rounded,
              prefix: '+91 ',
            ),
          ),
          _label('setPassword'),
          TextField(
            controller: _pin,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
            style: K.t(22, FontWeight.w700),
            onChanged: (_) => setState(() {}),
            decoration: _dec('••••', Icons.lock_rounded),
          ),
          _label('repeatPassword'),
          TextField(
            controller: _pin2,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
            style: K.t(22, FontWeight.w700),
            onChanged: (_) => setState(() {}),
            decoration: _dec('••••', Icons.lock_rounded),
          ),
          if (mismatch)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                tr('pinMismatch', lang),
                style: K.t(14, FontWeight.w700, K.red),
              ),
            ),
          _label('supervisorNumber'),
          TextField(
            controller: _sup,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            style: K.t(18, FontWeight.w600),
            onChanged: (_) => setState(() {}),
            decoration: _dec(
              tr('optional', lang),
              Icons.support_agent_rounded,
              prefix: '+91 ',
            ),
          ),
          const SizedBox(height: 20),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(_error!, style: K.t(15, FontWeight.w700, K.red)),
            ),
          if (_busy)
            Column(
              children: [
                const CircularProgressIndicator(),
                if (!widget.app.api.isMock)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      tr('waking', lang),
                      textAlign: TextAlign.center,
                      style: K.t(14, FontWeight.w500, K.sub),
                    ),
                  ),
              ],
            )
          else
            BigButton(
              tr('createAccount', lang),
              icon: Icons.how_to_reg_rounded,
              onTap: _ok ? _submit : null,
            ),
        ],
      ),
    );
  }
}
