import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'aurora_scene.dart';

class AuroraLogin extends StatefulWidget {
  const AuroraLogin({super.key});

  @override
  State<AuroraLogin> createState() => _AuroraLoginState();
}

class _AuroraLoginState extends State<AuroraLogin> with TickerProviderStateMixin {
  static const _demoEmail = 'aria@example.com';
  static const _demoPassword = 'northern-lights';
  static const _welcome = 'Welcome to the sky, Aria';
  static const _teal = Color(0xFF7FE3CF);
  static const _sky = Color(0xFF8FC7FF);
  static const _red = Color(0xFFFF7B83);
  static const _soft = Color(0xFFA6B6C6);

  final _email = TextEditingController();
  final _password = TextEditingController();
  var _hidden = true;
  var _keep = true;
  var _wrong = false;

  late final _clock = AnimationController(vsync: this, duration: const Duration(minutes: 10))..repeat();
  late final _form = _controller(1500)..forward();
  late final _pulse = _controller(1200);
  late final _alarm = _controller(600);
  late final _leave = _controller(3000);

  AnimationController _controller(int milliseconds) =>
      AnimationController(vsync: this, duration: Duration(milliseconds: milliseconds));

  @override
  void dispose() {
    for (final c in [_clock, _form, _pulse, _alarm, _leave]) {
      c.dispose();
    }
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _leaving => _leave.isAnimating || _leave.value > 0;

  void _typed(String _) {
    _pulse.forward(from: 0);
    if (_wrong) {
      setState(() => _wrong = false);
      _alarm.reverse();
    }
  }

  void _signIn() {
    if (_leaving || _email.text.trim().isEmpty || _password.text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_email.text.trim().toLowerCase() == _demoEmail && _password.text == _demoPassword) {
      _alarm.reverse();
      setState(() => _wrong = false);
      _leave.forward(from: 0);
    } else {
      setState(() => _wrong = true);
      _alarm.forward(from: 0);
    }
  }

  void _again() {
    _email.clear();
    _password.clear();
    _leave.reset();
    setState(() => _hidden = true);
    _form.forward(from: 0);
  }

  static double _span(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: ClipRect(
          child: Material(
            type: MaterialType.transparency,
            child: ListenableBuilder(
              listenable: Listenable.merge([_clock, _form, _pulse, _alarm, _leave]),
              builder: (context, _) {
                final time = _clock.value * 600;
                final leave = _leave.value;
                final burst = _span(leave, 0.08, 0.34) * (1 - 0.65 * _span(leave, 0.5, 0.9));
                final dissolve = _span(leave, 0.04, 0.3);
                final form = Curves.easeInOut.transform(_form.value);
                final shake = _wrong ? math.sin(_alarm.value * math.pi * 6) * 9 * (1 - _alarm.value) : 0.0;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    AuroraScene(
                      time: time,
                      pulse: _pulse.isAnimating ? _pulse.value : 0,
                      alarm: _alarm.value,
                      burst: burst,
                    ),
                    if (dissolve < 1)
                      Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Transform.translate(
                              offset: Offset(shake, -24 * dissolve),
                              child: CustomPaint(
                                foregroundPainter: _SparkPainter(form: form, dissolve: dissolve),
                                child: ClipRect(
                                  clipper: _Reveal(form),
                                  child: Opacity(opacity: 1 - dissolve, child: _card()),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (leave > 0.4) _greeting(leave),
                  ],
                );
              },
            ),
          ),
        ),
      );

  TextStyle _style(double size, [Color color = Colors.white, FontWeight weight = FontWeight.w400]) =>
      TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.3, decoration: TextDecoration.none);

  Widget _card() {
    final accent = Color.lerp(_teal, _red, _alarm.value)!;
    final glow = _pulse.isAnimating ? 1 - _pulse.value : 0.0;
    return Container(
      width: 300,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      decoration: BoxDecoration(
        color: const Color(0xA6101C2B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.25 + 0.4 * glow + 0.3 * _alarm.value)),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.12 + 0.3 * glow), blurRadius: 30)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(colors: [_teal, _sky]),
            ),
            child: const Icon(Icons.show_chart_rounded, size: 19, color: Color(0xFF0C1A2A)),
          ),
          const SizedBox(height: 14),
          Text('Welcome back', style: _style(20, Colors.white, FontWeight.w700)),
          Text('Sign in and watch the sky answer you.', style: _style(11, _soft)),
          const SizedBox(height: 16),
          Text('Email', style: _style(10.5, _soft)),
          const SizedBox(height: 5),
          _field('email', _email, 'you@example.com'),
          const SizedBox(height: 12),
          Text('Password', style: _style(10.5, _soft)),
          const SizedBox(height: 5),
          _field('password', _password, 'Your password'),
          if (_wrong) ...[
            const SizedBox(height: 6),
            Text('Wrong email or password. Use the demo login below.', style: _style(10, _red)),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: GestureDetector(
                  key: const ValueKey('keep'),
                  onTap: () => setState(() => _keep = !_keep),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _keep ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                        size: 15,
                        color: _teal,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text('Keep me signed in',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(10.5, _soft)),
                      ),
                    ],
                  ),
                ),
              ),
              Flexible(
                child: Text('Forgot password?',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(10.5, _teal)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              key: const ValueKey('sign-in'),
              onTap: _signIn,
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: const LinearGradient(colors: [_teal, _sky]),
                ),
                child: Text('Sign in', style: _style(12.5, const Color(0xFF0C1A2A), FontWeight.w700)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(child: Text('Demo: $_demoEmail / $_demoPassword', textAlign: TextAlign.center, style: _style(9, _soft))),
        ],
      ),
    );
  }

  Widget _field(String name, TextEditingController controller, String hint) {
    final password = name == 'password';
    final invalid = password && _wrong;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: BorderSide(color: invalid ? _red : Colors.white.withValues(alpha: 0.08)),
    );
    return TextField(
      key: ValueKey(name),
      controller: controller,
      obscureText: password && _hidden,
      onChanged: _typed,
      onSubmitted: (_) => _signIn(),
      cursorColor: _teal,
      style: _style(12),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0x99060E18),
        hintText: hint,
        hintStyle: _style(12, _soft.withValues(alpha: 0.7)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 20),
        suffixIcon: password
            ? GestureDetector(
                key: const ValueKey('eye'),
                onTap: () => setState(() => _hidden = !_hidden),
                child: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 16, color: _soft),
              )
            : null,
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: invalid ? _red : _teal)),
      ),
    );
  }

  Widget _greeting(double leave) {
    final letters = _span(leave, 0.4, 0.74) * _welcome.length;
    final extras = _span(leave, 0.74, 0.9);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    for (var i = 0; i < _welcome.length; i++)
                      TextSpan(
                        text: _welcome[i],
                        style: _style(30, Colors.white.withValues(alpha: (letters - i).clamp(0.0, 1.0)), FontWeight.w700)
                            .copyWith(shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35 * extras), blurRadius: 12)]),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Opacity(
                opacity: extras,
                child: Column(
                  children: [
                    Text('You are signed in. The aurora is yours tonight.', style: _style(12.5, Colors.white)),
                    const SizedBox(height: 16),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        key: const ValueKey('again'),
                        onTap: _again,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            gradient: const LinearGradient(colors: [_teal, _sky]),
                          ),
                          child: Text('Sign in again', style: _style(12, const Color(0xFF0C1A2A), FontWeight.w700)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reveal extends CustomClipper<Rect> {
  const _Reveal(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) => progress >= 1
      ? Rect.fromLTRB(-60, -60, size.width + 60, size.height + 60)
      : Rect.fromLTRB(-60, -60, size.width + 60, size.height * progress);

  @override
  bool shouldReclip(_Reveal old) => old.progress != progress;
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({required this.form, required this.dissolve});

  final double form;
  final double dissolve;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(11);
    final paint = Paint();
    if (form > 0 && form < 1) {
      for (var i = 0; i < 220; i++) {
        final x = random.nextDouble() * size.width;
        final lag = random.nextDouble();
        paint.color = const Color(0xFFCFFFF2).withValues(alpha: (1 - lag) * math.sin(math.pi * form));
        canvas.drawCircle(Offset(x, size.height * form + 46 * lag), 0.6 + random.nextDouble() * 1.4, paint);
      }
    }
    if (dissolve > 0 && dissolve < 1) {
      for (var i = 0; i < 320; i++) {
        final start = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
        final rise = 60 + random.nextDouble() * 220;
        final drift = (random.nextDouble() - 0.5) * 60;
        paint.color = const Color(0xFFD9FFF6).withValues(alpha: math.sin(math.pi * dissolve));
        canvas.drawCircle(start + Offset(drift * dissolve, -rise * dissolve), 0.6 + random.nextDouble() * 1.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.form != form || old.dissolve != dissolve;
}
