import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum _Step { form, sending, done }

class CatchButtonLogin extends StatefulWidget {
  const CatchButtonLogin({super.key});

  @override
  State<CatchButtonLogin> createState() => _CatchButtonLoginState();
}

class _CatchButtonLoginState extends State<CatchButtonLogin> with TickerProviderStateMixin {
  static const _lime = Color(0xFF8FE357);
  static const _soft = Color(0xFF93A07F);
  static const _home = Offset(180, 341);
  static const _buttonSize = Size(100, 38);
  static const _reach = 84.0;
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _email = TextEditingController();
  final _password = TextEditingController();
  var _step = _Step.form;
  var _offset = 0.0;
  var _hidden = true;
  var _mouseOnTrack = false;

  late final _rest = _controller(1200, () {
    if (!_mouseOnTrack) setState(() => _offset = 0);
  });
  late final _send = _controller(1000, _arrive);
  late final _celebrate = _controller(3000);
  late final _redirect = _controller(5000, _restart);

  AnimationController _controller(int milliseconds, [VoidCallback? onDone]) =>
      AnimationController(vsync: this, duration: Duration(milliseconds: milliseconds))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) onDone?.call();
        });

  @override
  void dispose() {
    for (final c in [_rest, _send, _celebrate, _redirect]) {
      c.dispose();
    }
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailValid => _emailPattern.hasMatch(_email.text.trim());
  bool get _passwordValid => _password.text.length >= 8;
  int get _filled => (_emailValid ? 1 : 0) + (_passwordValid ? 1 : 0);
  bool get _calm => _filled == 2;
  double get _since => _celebrate.value * 3;
  double _arrived(double from, [double length = 0.18]) => ((_since - from) / length).clamp(0.0, 1.0);

  void _changed(String _) => setState(() {
        if (_calm) _offset = 0;
      });

  void _flee(double fromX) {
    if (_calm || _step != _Step.form) return;
    setState(() => _offset = fromX >= _home.dx ? -_reach : _reach);
  }

  void _hover(Offset at) {
    _mouseOnTrack = true;
    final button = Rect.fromCenter(
      center: _home + Offset(_offset, 0),
      width: _buttonSize.width,
      height: _buttonSize.height,
    );
    if (button.inflate(18).contains(at)) {
      _rest.stop();
      _flee(at.dx);
    }
  }

  void _press() {
    if (_step != _Step.form) return;
    if (_calm) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _step = _Step.sending);
      _send.forward(from: 0);
    } else {
      _flee(_home.dx + (_offset < 0 ? -1 : 1));
      _rest.forward(from: 0);
    }
  }

  void _arrive() {
    setState(() => _step = _Step.done);
    _celebrate.forward(from: 0);
    _redirect.forward(from: 0);
  }

  void _restart() {
    _redirect.stop();
    _email.clear();
    _password.clear();
    setState(() {
      _step = _Step.form;
      _hidden = true;
      _offset = 0;
    });
  }

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 360,
          height: 506,
          child: Material(
            type: MaterialType.transparency,
            child: ListenableBuilder(
              listenable: Listenable.merge([_rest, _send, _celebrate, _redirect]),
              builder: (context, _) => Transform.scale(
                scale: _step == _Step.done ? 1 + 0.025 * _arrived(0.1, 0.45) : 1,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(left: 16, right: 16, top: 16, bottom: 16, child: _card()),
                    Positioned(left: 38, top: 40, child: _brand()),
                    if (_step != _Step.done) ..._form() else ...[
                      if (_since < 0.28) _leaving(),
                      ..._success(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  TextStyle _style(double size, [Color color = Colors.white, FontWeight weight = FontWeight.w400]) =>
      TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.2, decoration: TextDecoration.none);

  Widget _card() {
    final done = _step == _Step.done;
    final dim = done ? _arrived(0, 0.3) : 0.0;
    final lit = done ? _arrived(0.05, 0.45) : 0.0;
    Color shade(int from, int to) => Color.lerp(Color(from), Color(to), dim)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Color.lerp(Colors.white.withValues(alpha: 0.06), _lime.withValues(alpha: 0.75), lit * lit)!,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [shade(0xFF45572A, 0xFF1E2918), shade(0xFF2A3620, 0xFF1A2016), shade(0xFF151813, 0xFF131611)],
          stops: const [0, 0.55, 1],
        ),
        boxShadow: [BoxShadow(color: _lime.withValues(alpha: 0.08 + 0.32 * lit), blurRadius: 30 - 6 * lit)],
      ),
    );
  }

  Widget _leaving() {
    final gone = _arrived(0, 0.28);
    return Positioned.fill(
      child: IgnorePointer(
        child: Opacity(
          opacity: 1 - gone,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 7 * gone, sigmaY: 7 * gone, tileMode: TileMode.decal),
            child: Stack(clipBehavior: Clip.none, children: _form()),
          ),
        ),
      ),
    );
  }

  Widget _brand() => Row(
        children: [
          Container(
            width: 17,
            height: 17,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _lime, width: 1.6)),
            child: const CircleAvatar(radius: 2.5, backgroundColor: _lime),
          ),
          const SizedBox(width: 9),
          Text('NOVA', style: _style(9, _soft, FontWeight.w700).copyWith(letterSpacing: 3)),
        ],
      );

  List<Widget> _form() {
    final sending = _step != _Step.form;
    final status = sending
        ? 'Taking you in…'
        : switch (_filled) {
            0 => 'Fill both fields to calm it down.',
            1 => 'Almost there — it is getting tired.',
            _ => 'Caught it. Click away.',
          };
    final bright = _calm || sending;
    return [
      Positioned(left: 38, top: 74, child: Text('Welcome back', style: _style(21, Colors.white, FontWeight.w700))),
      Positioned(
        left: 38,
        top: 106,
        child: Text('Fill both fields and the button will finally sit still for you.', style: _style(9.6, _soft)),
      ),
      Positioned(left: 44, top: 150, child: Text('Work email', style: _style(10, _lime))),
      Positioned(
        left: 44,
        top: 168,
        width: 272,
        height: 39,
        child: _field('email', _email, Icons.mail_outline_rounded, 'name@company.com', _emailValid),
      ),
      Positioned(left: 44, top: 228, child: Text('Password', style: _style(10))),
      Positioned(right: 44, top: 228, child: Text('Reset it?', style: _style(10, _lime))),
      Positioned(
        left: 44,
        top: 246,
        width: 272,
        height: 39,
        child: _field('password', _password, Icons.lock_outline_rounded, 'Min. 8 characters', _passwordValid),
      ),
      Positioned(
        key: const ValueKey('slot-track'),
        left: 44,
        top: 307,
        width: 272,
        height: 68,
        child: MouseRegion(
          onHover: (event) => _hover(event.localPosition + const Offset(44, 307)),
          onExit: (_) {
            _mouseOnTrack = false;
            setState(() => _offset = 0);
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _offset),
            duration: Duration(milliseconds: _filled == 0 ? 220 : 380),
            curve: Curves.easeOutBack,
            builder: (context, shift, _) => Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x66050704),
                      borderRadius: BorderRadius.circular(34),
                    ),
                  ),
                ),
                if (shift.abs() > 1) Positioned.fill(child: CustomPaint(painter: _TetherPainter(shift))),
                Positioned(
                  left: 136 - _buttonSize.width / 2 + shift,
                  top: 34 - _buttonSize.height / 2,
                  width: _buttonSize.width,
                  height: _buttonSize.height,
                  child: Transform.rotate(angle: shift / _reach * 0.06, child: _button(bright, sending)),
                ),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 383,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 3, backgroundColor: bright ? _lime : _soft),
            const SizedBox(width: 7),
            Flexible(
              child: Text(status,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(10, bright ? _lime : Colors.white70)),
            ),
          ],
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 408,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _keycap('Tab'),
            Text('  focuses it    ', style: _style(8.5, _soft)),
            _keycap('Enter'),
            Text('  sends', style: _style(8.5, _soft)),
          ],
        ),
      ),
      Positioned(
        left: 38,
        right: 38,
        top: 438,
        child: Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 453,
        child: Text.rich(
          TextSpan(
            text: 'New here? ',
            style: _style(10.5, Colors.white70),
            children: [TextSpan(text: 'Create account', style: _style(10.5, _lime, FontWeight.w600))],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ];
  }

  Widget _keycap(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(4)),
        child: Text(label, style: _style(8, Colors.white70)),
      );

  Widget _button(bool bright, bool sending) => FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            _press();
            return null;
          }),
        },
        child: GestureDetector(
          key: const ValueKey('catch-button'),
          onTap: _press,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: bright
                    ? const [Color(0xFFB4F27C), Color(0xFF6FCB3E)]
                    : const [Color(0xFF4A4F4C), Color(0xFF333836)],
              ),
              boxShadow: [BoxShadow(color: _lime.withValues(alpha: bright ? 0.55 : 0.25), blurRadius: 16)],
            ),
            child: sending
                ? const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 1.8, color: Color(0xFF14240B)),
                  )
                : Text('Sign in', style: _style(11.5, bright ? const Color(0xFF14240B) : Colors.white, FontWeight.w600)),
          ),
        ),
      );

  Widget _field(String name, TextEditingController controller, IconData icon, String hint, bool valid) {
    final password = name == 'password';
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
    );
    return TextField(
      key: ValueKey(name),
      controller: controller,
      enabled: _step == _Step.form,
      obscureText: password && _hidden,
      onChanged: _changed,
      onSubmitted: (_) => _press(),
      cursorColor: _lime,
      style: _style(11.5),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xA60A0F07),
        hintText: hint,
        hintStyle: _style(11, _soft),
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        prefixIcon: Icon(icon, size: 14, color: _soft),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (password)
              GestureDetector(
                key: const ValueKey('eye'),
                onTap: () => setState(() => _hidden = !_hidden),
                child: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 15, color: _soft),
              ),
            if (valid) ...[
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 8,
                backgroundColor: _lime,
                child: Icon(Icons.check_rounded, size: 11, color: Color(0xFF14240B)),
              ),
            ],
            const SizedBox(width: 12),
          ],
        ),
        enabledBorder: border,
        disabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: _lime)),
      ),
    );
  }

  List<Widget> _success() {
    final seconds = 5 - (_redirect.value * 5).floor().clamp(0, 4);
    Widget row(String label, String value) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: _style(10, _soft)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(value,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(10, Colors.white, FontWeight.w600)),
            ),
          ],
        );

    return [
      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            key: const ValueKey('frame-lights'),
            painter: _LightsPainter(run: _arrived(0.05, 0.45), sparks: _arrived(0.2, 2.2)),
          ),
        ),
      ),
      Positioned(
        left: 148,
        top: 92,
        width: 64,
        height: 64,
        child: Transform.scale(
          scale: Curves.easeOutBack.transform(_arrived(0.22, 0.25)),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFB4F27C), Color(0xFF63C236)],
              ),
              boxShadow: [BoxShadow(color: _lime.withValues(alpha: 0.5), blurRadius: 30)],
            ),
            child: const Icon(Icons.check_rounded, size: 34, color: Color(0xFF14240B)),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 178,
        child: Column(
          children: [
            Opacity(
              opacity: _arrived(0.6),
              child: Text("You're in!", style: _style(21, Colors.white, FontWeight.w700)),
            ),
            const SizedBox(height: 5),
            Opacity(
              opacity: _arrived(0.7),
              child: Text.rich(
                TextSpan(
                  text: 'Signed in as ',
                  style: _style(10, _soft),
                  children: [TextSpan(text: _email.text.trim(), style: _style(10, _lime))],
                ),
              ),
            ),
          ],
        ),
      ),
      Positioned(
        left: 44,
        right: 44,
        top: 244,
        child: Opacity(
          opacity: _arrived(0.8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                row('Last sign in', 'Today, 12:36 PM'),
                const SizedBox(height: 18),
                row('Device', 'MacBook Pro · Chrome'),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: 44,
        right: 44,
        top: 342,
        height: 38,
        child: Opacity(
          opacity: _arrived(0.92),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              key: const ValueKey('dashboard'),
            onTap: _restart,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(19),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFB4F27C), Color(0xFF6FCB3E)],
                ),
                boxShadow: [BoxShadow(color: _lime.withValues(alpha: 0.4), blurRadius: 16)],
              ),
              child: Text('Go to dashboard →', style: _style(11.5, const Color(0xFF14240B), FontWeight.w600)),
            ),
          ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 396,
        child: Opacity(
          opacity: _arrived(1.02),
          child: Text('Redirecting in ${seconds}s…', textAlign: TextAlign.center, style: _style(9.5, _soft)),
        ),
      ),
      Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _ConfettiPainter(_arrived(0.6, 2.2))))),
    ];
  }
}

class _TetherPainter extends CustomPainter {
  const _TetherPainter(this.shift);

  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const color = Color(0xFF8FE357);
    final dashed = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: 100, height: 38), const Radius.circular(19)));
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, d + 4), dashed);
      }
    }
    canvas
      ..drawLine(center, center + Offset(shift, 0), Paint()..color = color..strokeWidth = 2)
      ..drawCircle(center, 5, Paint()..color = const Color(0xFF10150C))
      ..drawCircle(
        center,
        5,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_TetherPainter old) => old.shift != shift;
}

class _LightsPainter extends CustomPainter {
  const _LightsPainter({required this.run, required this.sparks});

  final double run;
  final double sparks;

  @override
  void paint(Canvas canvas, Size size) {
    const lime = Color(0xFF8FE357);
    final card = Rect.fromLTRB(16, 16, size.width - 16, size.height - 16);
    const corner = 18.0;
    final sides = [
      (card.topLeft + const Offset(corner, 0), card.topRight - const Offset(corner, 0)),
      (card.topRight + const Offset(0, corner), card.bottomRight - const Offset(0, corner)),
      (card.bottomRight - const Offset(corner, 0), card.bottomLeft + const Offset(corner, 0)),
      (card.bottomLeft - const Offset(0, corner), card.topLeft + const Offset(0, corner)),
    ];
    final settle = 1 - 0.55 * sparks;
    if (run > 0) {
      final reach = Curves.easeInOut.transform(run);
      for (final (from, to) in sides) {
        final head = Offset.lerp(from, to, reach)!;
        canvas
          ..drawLine(
            from,
            head,
            Paint()
              ..color = lime.withValues(alpha: 0.8 * settle)
              ..strokeWidth = 7
              ..strokeCap = StrokeCap.round
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
          )
          ..drawLine(
            from,
            head,
            Paint()
              ..color = const Color(0xFFC9FFA0).withValues(alpha: settle)
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round,
          );
        if (run < 1) canvas.drawCircle(head, 2.6, Paint()..color = Colors.white);
      }
    }
    if (sparks <= 0 || sparks >= 1) return;
    final random = math.Random(3);
    for (var i = 0; i < 70; i++) {
      final (from, to) = sides[i % 4];
      final base = Offset.lerp(from, to, random.nextDouble())!;
      final away = base - card.center;
      canvas.drawCircle(
        base + away / away.distance * (3 + 20 * sparks) * random.nextDouble(),
        0.6 + random.nextDouble() * 1.4,
        Paint()..color = const Color(0xFFE4FFCC).withValues(alpha: 1 - sparks),
      );
    }
  }

  @override
  bool shouldRepaint(_LightsPainter old) => old.run != run || old.sparks != sparks;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final random = math.Random(7);
    const colors = [Color(0xFF8FE357), Color(0xFF6AB7FF), Color(0xFFFFD166), Color(0xFFFF7A90), Color(0xFFB58CFF)];
    const origin = Offset(180, 124);
    final spread = Curves.easeOutCubic.transform(progress);
    for (var i = 0; i < 70; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final reach = 40 + random.nextDouble() * 120;
      final at = origin +
          Offset(math.cos(angle), math.sin(angle)) * (34 + reach * spread) +
          Offset(0, 90 * progress * progress);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(angle + progress * 8)
        ..drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-3, -1.2, 6, 2.4), const Radius.circular(1)),
          Paint()..color = colors[i % colors.length].withValues(alpha: 1 - progress),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
