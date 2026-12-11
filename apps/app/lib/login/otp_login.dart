import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'code_field.dart';
import 'dashboard.dart';

enum _Step { password, code, checking, wrong, accepted }

class OtpLogin extends StatefulWidget {
  const OtpLogin({super.key, this.code = '482917'});

  final String code;

  @override
  State<OtpLogin> createState() => _OtpLoginState();
}

class _OtpLoginState extends State<OtpLogin> with TickerProviderStateMixin {
  static const _left = 54.0;
  static const _fieldTop = 388.0;
  static const _soft = Color(0xFF8E92A3);
  static const _blue = Color(0xFF6FA8E8);
  static const _green = Color(0xFF46C98B);
  static const _red = Color(0xFFE5636F);

  final _email = TextEditingController(text: 'sara@example.com');
  final _password = TextEditingController(text: 'secret');
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  var _step = _Step.password;

  late final _split = _controller(1100);
  late final _check = _controller(650, _checked);
  late final _shake = _controller(600);
  late final _accept = _controller(1400, () => _leave.forward());
  late final _leave = _controller(450);

  AnimationController _controller(int milliseconds, [VoidCallback? onDone]) =>
      AnimationController(vsync: this, duration: Duration(milliseconds: milliseconds))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) onDone?.call();
        });

  @override
  void dispose() {
    for (final c in [_split, _check, _shake, _accept, _leave]) {
      c.dispose();
    }
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  bool get _typing => _step == _Step.code || _step == _Step.wrong;

  void _primary() {
    if (_step == _Step.password) {
      if (_email.text.trim().isEmpty || _password.text.isEmpty) return;
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _step = _Step.code);
      _split.forward();
    } else if (_typing) {
      _submit();
    }
  }

  void _typed(String value) {
    if (!_typing) return;
    setState(() => _step = _Step.code);
    _submit();
  }

  void _submit() {
    if (_code.text.length < codeLength) {
      _codeFocus.requestFocus();
      return;
    }
    setState(() => _step = _Step.checking);
    _check.forward(from: 0);
  }

  void _checked() {
    if (_code.text == widget.code) {
      _codeFocus.unfocus();
      setState(() => _step = _Step.accepted);
      _accept.forward(from: 0);
    } else {
      _code.clear();
      setState(() => _step = _Step.wrong);
      _shake.forward(from: 0);
      _codeFocus.requestFocus();
    }
  }

  void _back() {
    if (!_typing) return;
    _codeFocus.unfocus();
    _code.clear();
    setState(() => _step = _Step.password);
    _split.reverse();
  }

  void _resend() {
    _code.clear();
    setState(() => _step = _Step.code);
    _codeFocus.requestFocus();
  }

  void _signOut() {
    if (!_leave.isCompleted) return;
    _code.clear();
    _split.reset();
    _accept.reset();
    setState(() => _step = _Step.password);
    _leave.reverse();
  }

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 360,
          height: 640,
          child: Material(
            type: MaterialType.transparency,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ListenableBuilder(
                listenable: Listenable.merge([_split, _check, _shake, _accept, _leave, _code]),
                builder: (context, _) {
                  final away = Curves.easeInOut.transform(_leave.value);
                  final blur = 13 * (1 - away);
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: ImageFiltered(
                          enabled: blur > 0,
                          imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.clamp),
                          child: Dashboard(onSignOut: _signOut),
                        ),
                      ),
                      if (away < 1) ...[
                        Positioned.fill(
                          child: AbsorbPointer(child: ColoredBox(color: Colors.black.withValues(alpha: 0.2 * (1 - away)))),
                        ),
                        Positioned.fill(
                          child: Opacity(
                            opacity: 1 - away,
                            child: Transform.scale(scale: 1 - 0.04 * away, child: Stack(children: _card())),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );

  List<Widget> _card() {
    final password = _step == _Step.password;
    final swap = password ? 1.0 : (_split.value / 0.2).clamp(0.0, 1.0);
    final subtitle = switch (_step) {
      _Step.password => 'All your cards in one wallet.',
      _Step.code || _Step.checking => 'Enter the 6-digit code sent to •• 4417.',
      _Step.wrong => 'That code is not right. Try again.',
      _Step.accepted => 'Code accepted.',
    };

    return [
      Positioned(
        left: 33,
        top: 163,
        width: 294,
        height: 385,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xA80B0D18),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
          ),
        ),
      ),
      const Positioned(left: _left, top: 184, child: VelaMark(size: 31)),
      Positioned(
        left: _left,
        top: 229,
        child: Opacity(
          opacity: swap,
          child: Text(password ? 'Log in to Vela' : 'Two-step verification',
              style: dashStyle(18, Colors.white, FontWeight.w600)),
        ),
      ),
      Positioned(
        left: _left,
        top: 259,
        child: Opacity(
          opacity: swap,
          child: Text(subtitle, style: dashStyle(11, _step == _Step.wrong ? _red : _soft)),
        ),
      ),
      Positioned(left: _left, top: 292, child: Text('Email', style: dashStyle(11))),
      Positioned(left: _left, top: 312, width: 251, height: 43, child: _input('email', _email, enabled: password)),
      Positioned(
        left: _left,
        top: 367,
        child: Opacity(opacity: swap, child: Text(password ? 'Password' : 'Verification code', style: dashStyle(11))),
      ),
      if (password)
        Positioned(right: 360 - 305, top: 367, child: Text('Forgot password?', style: dashStyle(11, _soft)))
      else if (_typing)
        Positioned(right: 360 - 305, top: 367, child: _link('resend', 'Resend code', _resend)),
      if (password && _split.value == 0)
        Positioned(
          key: const ValueKey('slot-password'),
          left: _left,
          top: _fieldTop,
          width: 251,
          height: 43,
          child: _input('password', _password, obscure: true),
        )
      else
        ..._codeArea(),
      Positioned(key: const ValueKey('slot-primary'), left: _left, top: 452, width: 251, height: 43, child: _button()),
      Positioned(
        left: _left,
        right: 360 - 305,
        top: 511,
        child: Center(
          child: password
              ? Text.rich(
                  TextSpan(
                    text: 'New here? ',
                    style: dashStyle(11, _soft),
                    children: [TextSpan(text: 'Create an account', style: dashStyle(11, Colors.white, FontWeight.w600))],
                  ),
                )
              : Opacity(opacity: _typing ? 1 : 0.3, child: _link('back', 'Back to password', _back)),
        ),
      ),
    ];
  }

  Widget _link(String name, String label, VoidCallback onTap) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(key: ValueKey(name), onTap: onTap, child: Text(label, style: dashStyle(11, _soft))),
      );

  Widget _input(String name, TextEditingController controller, {bool obscure = false, bool enabled = true}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: enabled ? 0.16 : 0.04)),
    );
    return TextField(
      key: ValueKey(name),
      controller: controller,
      enabled: enabled,
      obscureText: obscure,
      onSubmitted: (_) => _primary(),
      cursorColor: _blue,
      style: TextStyle(
        fontSize: obscure ? 19 : 12,
        letterSpacing: obscure ? 0.4 : 0,
        color: enabled ? Colors.white : _soft,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: obscure ? 10 : 14),
        enabledBorder: border,
        disabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: _blue)),
      ),
    );
  }

  Widget _button() {
    final (label, busy) = switch (_step) {
      _Step.password => ('Log in', false),
      _Step.code || _Step.wrong => ('Verify', false),
      _Step.checking => ('Verifying', true),
      _Step.accepted => ('Signing you in', true),
    };
    final light = _step == _Step.password;
    final color = light ? const Color(0xFF0B0D18) : Colors.white;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: const ValueKey('primary'),
        behavior: HitTestBehavior.opaque,
        onTap: _primary,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: light ? const Color(0xFFE9EAEF) : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy) ...[
                SizedBox.square(dimension: 11, child: CircularProgressIndicator(strokeWidth: 1.6, color: color)),
                const SizedBox(width: 8),
              ],
              Text(label, style: dashStyle(12, color, FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _codeArea() {
    final accepted = _step == _Step.accepted;
    final t = _split.value;
    final time = _accept.value * 1.4;
    final merge = (time / 0.4).clamp(0.0, 1.0);
    final gather = ((time - 0.2) / 0.25).clamp(0.0, 1.0);
    final verified = ((time - 0.45) / 0.15).clamp(0.0, 1.0);
    final spread = Curves.easeInOutCubic.transform(((t - 0.05) / 0.35).clamp(0.0, 1.0));
    final cutting = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
    final shake = math.sin(_shake.value * math.pi * 6) * 6 * (1 - _shake.value);
    final border = accepted
        ? _green
        : _step == _Step.wrong
            ? _red
            : Color.lerp(Colors.white.withValues(alpha: 0.16), _blue, cutting)!;
    final digits = _code.text;

    return [
      Positioned(
        left: _left + shake,
        top: _fieldTop,
        width: codeFieldSize.width,
        height: codeFieldSize.height,
        child: CustomPaint(
          painter: CodeFieldPainter(
            cuts: [for (var i = 0; i < codeLength - 1; i++) accepted ? mergeCut(i, merge) : splitCut(i, cutting)],
            border: border,
            fill: accepted ? _green.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.04),
            sweep: cutting > 0 && cutting < 1 ? cutting * codeFieldSize.width : null,
          ),
        ),
      ),
      if (gather < 1)
        for (var i = 0; i < codeLength; i++)
          Positioned(
            left: _left +
                shake +
                ui.lerpDouble(ui.lerpDouble(19 + i * 9, codeBoxCenter(i), spread)!, codeFieldSize.width / 2, gather)! -
                12,
            top: _fieldTop,
            width: 24,
            height: codeFieldSize.height,
            child: IgnorePointer(
              child: Opacity(
                opacity: 1 - gather,
                child: Center(
                  child: i < digits.length
                      ? Text(digits[i], style: dashStyle(17, Colors.white, FontWeight.w600))
                      : i == digits.length && _typing && t == 1
                          ? Container(width: 1.6, height: 19, color: _blue)
                          : const CircleAvatar(radius: 2.7, backgroundColor: Colors.white),
                ),
              ),
            ),
          ),
      if (verified > 0)
        Positioned(
          left: _left,
          top: _fieldTop,
          width: codeFieldSize.width,
          height: codeFieldSize.height,
          child: Opacity(
            opacity: verified,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_rounded, size: 15, color: _green),
                const SizedBox(width: 6),
                Text('Verified', style: dashStyle(12.5, _green, FontWeight.w600)),
              ],
            ),
          ),
        ),
      if (_step != _Step.password)
        Positioned(
          key: const ValueKey('slot-code'),
          left: _left,
          top: _fieldTop,
          width: codeFieldSize.width,
          height: codeFieldSize.height,
          child: Opacity(
            opacity: 0,
            child: TextField(
              key: const ValueKey('code'),
              controller: _code,
              focusNode: _codeFocus,
              autofocus: true,
              onChanged: _typed,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(codeLength),
              ],
              showCursor: false,
              enableInteractiveSelection: false,
              expands: true,
              maxLines: null,
            ),
          ),
        ),
    ];
  }
}
