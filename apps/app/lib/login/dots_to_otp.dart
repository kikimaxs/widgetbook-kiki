import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'code_field.dart' show codeLength;
import 'dots_to_otp_motion.dart';
import 'dots_to_otp_painter.dart';
import 'driftway_app.dart';
import 'login_parts.dart';
import 'slingshot_motion.dart' show span;

enum _Step { password, code, verifying, accepted, app }

/// A login where the password dots become the boxes for the code: dots, boxes, tick, app.
class DotsToOtp extends StatefulWidget {
  const DotsToOtp({super.key, this.code = '123456'});

  final String code;

  @override
  State<DotsToOtp> createState() => _DotsToOtpState();
}

class _DotsToOtpState extends State<DotsToOtp> with TickerProviderStateMixin {
  static const _card = Rect.fromLTWH(35, 181, 290, 368);
  static const _ink = Color(0xFF15161A);
  static const _soft = Color(0xFFA3A4A8);
  static const _blue = Color(0xFF62AEDD);
  static const _grey = Color(0xFF75869A);
  static const _green = Color(0xFF62E07E);
  static const _red = Color(0xFFF08A84);

  static const _dotsLeft = 31.5;
  static const _dotsWidth = 227.0;
  static const _pitch = 11.4;
  static const _bullet = '•';
  static const _verifyTime = 0.24;
  static const _revealTime = 0.9;

  final _email = TextEditingController(text: 'sam@example.com');
  final _password = TextEditingController(text: 'porto2026');
  final _code = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _codeFocus = FocusNode();

  var _step = _Step.password;
  var _refused = false;

  /// Where the bill at the bottom of the app was when the user signed out.
  var _billLeft = 0.0;

  late final _swell = _controller(Swell.end)..addListener(_submitWhenReady);
  late final _verify = _controller(_verifyTime, _verified);
  late final _shake = _controller(0.45);
  late final _collapse = _controller(Collapse.end, _open);
  late final _reveal = _controller(_revealTime);
  late final _return = _controller(0.3)..value = 1;

  AnimationController _controller(double seconds, [VoidCallback? onDone]) =>
      AnimationController(vsync: this, duration: Duration(milliseconds: (seconds * 1000).round()))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) onDone?.call();
        });

  @override
  void dispose() {
    for (final c in [_swell, _verify, _shake, _collapse, _reveal, _return]) {
      c.dispose();
    }
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  double get _swellTime => _swell.value * Swell.end;
  double get _verifyingTime => _verify.value * _verifyTime;
  double get _collapseTime => _collapse.value * Collapse.end;
  double get _revealedTime => _reveal.value * _revealTime;

  /// The words on the card belong to the code step.
  bool get _codeWords => _step != _Step.password && _swellTime >= Swell.words;

  // Steps.

  void _primary() {
    if (_step == _Step.password) {
      _logIn();
    } else if (_step == _Step.code) {
      if (_code.text.length < codeLength) return _codeFocus.requestFocus();
      _submitWhenReady();
    }
  }

  void _logIn() {
    if (_email.text.trim().isEmpty) return _emailFocus.requestFocus();
    if (_password.text.isEmpty) return _passwordFocus.requestFocus();
    setState(() {
      _step = _Step.code;
      _refused = false;
    });
    if (_still) {
      _swell.value = 1;
    } else {
      _swell.forward();
    }
    _focusAfterBuild(_codeFocus);
  }

  void _focusAfterBuild(FocusNode node) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      });

  void _typed(String _) {
    setState(() => _refused = false);
    _submitWhenReady();
  }

  /// A quick typist can be done before the boxes are.
  void _submitWhenReady() {
    if (_step != _Step.code || _code.text.length < codeLength || _swellTime < Swell.ready) return;
    setState(() => _step = _Step.verifying);
    if (_still) {
      _verified();
    } else {
      _verify.forward(from: 0);
    }
  }

  void _verified() {
    if (_code.text == widget.code) {
      _codeFocus.unfocus();
      setState(() => _step = _Step.accepted);
      if (_still) {
        _open();
      } else {
        _collapse.forward(from: 0);
      }
      return;
    }
    _code.clear();
    setState(() {
      _step = _Step.code;
      _refused = true;
    });
    if (!_still) _shake.forward(from: 0);
    _codeFocus.requestFocus();
  }

  void _open() {
    setState(() => _step = _Step.app);
    if (_still) {
      _reveal.value = 1;
    } else {
      _reveal.forward(from: 0);
    }
  }

  void _resend() {
    _code.clear();
    setState(() => _refused = false);
    _codeFocus.requestFocus();
  }

  void _back() {
    _code.clear();
    setState(() {
      _step = _Step.password;
      _refused = false;
    });
    if (_still) {
      _swell.value = 0;
    } else {
      _swell.animateBack(0, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
    }
    _focusAfterBuild(_passwordFocus);
  }

  void _signOut() {
    _billLeft = _bill;
    _code.clear();
    _swell.reset();
    _collapse.reset();
    _reveal.reset();
    setState(() => _step = _Step.password);
    if (_still) {
      _return.value = 1;
    } else {
      _return.forward(from: 0);
    }
  }

  double get _bill => _step == _Step.app
      ? Curves.easeOutCubic.transform(span(_revealedTime, 0.66, 0.82))
      : _billLeft * (1 - span(_return.value, 0, 0.35));

  // The password dots. The text field is invisible but drives the caret, so both use the same spacing.

  double get _slot => math.min(_pitch, _dotsWidth / math.max(1, _password.text.length));

  double _dotAt(int i) => _dotsLeft + (i + 0.5) * _slot;

  double get _dotSize => math.min(dotRadius, _slot * 0.36);

  TextStyle get _dotStyle {
    final base = Theme.of(context).textTheme.bodyLarge!.merge(const TextStyle(fontSize: 13, height: 1.2, letterSpacing: 0));
    final painter = TextPainter(text: TextSpan(text: _bullet, style: base), textDirection: TextDirection.ltr)..layout();
    final width = painter.width;
    painter.dispose();
    return base.copyWith(color: Colors.transparent, letterSpacing: _slot - width);
  }

  // Layout.

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 360,
          height: 640,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Material(
              type: MaterialType.transparency,
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _swell, _verify, _shake, _collapse, _reveal, _return, //
                  _password, _code, _emailFocus, _passwordFocus, _codeFocus,
                ]),
                builder: (context, _) => Stack(children: _layers()),
              ),
            ),
          ),
        ),
      );

  List<Widget> _layers() {
    final open = _step == _Step.app;
    final since = _revealedTime;
    final blur = open ? 1 - Curves.easeOut.transform(span(since, 0, 0.5)) : _return.value;
    final card = open ? 1 - span(since, 0.03, 0.2) : span(_return.value, 0.15, 1);
    return [
      Positioned.fill(
        child: IgnorePointer(
          ignoring: !open,
          child: ExcludeFocus(
            excluding: !open,
            child: ExcludeSemantics(
              excluding: !open,
              child: ImageFiltered(
                enabled: blur > 0,
                imageFilter: ui.ImageFilter.blur(sigmaX: 9 * blur, sigmaY: 9 * blur, tileMode: TileMode.clamp),
                child: Transform.scale(
                  scale: 1 + 0.045 * blur,
                  child: DriftwayApp(
                    name: nameFrom(_email.text, fallback: 'traveller'),
                    onSignOut: _signOut,
                    bill: _bill,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      if (blur > 0)
        Positioned.fill(
          child: IgnorePointer(child: ColoredBox(color: const Color(0xFF05070A).withValues(alpha: 0.3 * blur))),
        ),
      if (card > 0)
        Positioned.fromRect(
          rect: _card.translate(0, 12 * (1 - card)),
          child: IgnorePointer(ignoring: open, child: Opacity(opacity: card, child: Stack(children: _cardContent()))),
        ),
    ];
  }

  TextStyle _style(double size, [Color color = Colors.white, FontWeight weight = FontWeight.w400]) =>
      driftwayStyle(size, color, weight);

  /// One line of text in the card, centred on [middle]. It is swapped for the next one when [id] changes.
  Widget _line(double middle, Object id, Widget child, [Alignment alignment = Alignment.centerLeft]) => Positioned(
        left: fieldLeft,
        right: cardSize.width - fieldRight,
        top: middle - 13,
        height: 26,
        child: Align(alignment: alignment, child: Swap(id: id, gap: 0.45, alignment: alignment, child: child)),
      );

  List<Widget> _cardContent() {
    final code = _codeWords;
    final accepted = _step == _Step.accepted || _step == _Step.app;
    final subtitle = !code
        ? 'Log in to see your trips.'
        : accepted
            ? 'Code accepted.'
            : _refused
                ? 'That code is not right. Try again.'
                : 'Enter the 6-digit code we texted to •• 4821.';
    final title = code ? 'Two-step verification' : 'Welcome back';
    final label = code ? 'Verification code' : 'Password';
    return [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xD12E2B2B), Color(0xD10E1115), Color(0xC70A0E13), Color(0xD1242225)],
              stops: [0, 0.38, 0.62, 1],
            ),
            boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 30, offset: Offset(0, 12))],
          ),
        ),
      ),
      const Positioned(left: fieldLeft, top: 21, child: DriftwayMark(size: 18)),
      Positioned(left: 46.3, top: 23, child: Text('Driftway', style: _style(11, Colors.white, FontWeight.w500))),
      _line(66.4, title, Text(title, style: _style(19, Colors.white, FontWeight.w600))),
      _line(
        90.9,
        subtitle,
        Semantics(liveRegion: true, child: Text(subtitle, style: _style(11.2, _refused && code ? _red : _soft))),
      ),
      _line(121.2, 'Email', Text('Email', style: _style(10.8, Colors.white, FontWeight.w500))),
      Positioned(left: fieldLeft, width: fieldRight - fieldLeft, top: 134.5, height: fieldHeight, child: _emailField()),
      _line(197, label, Text(label, style: _style(10.8, Colors.white, FontWeight.w500))),
      _line(
        197,
        accepted ? 'none' : label,
        !code
            ? Text('Forgot password?', style: _style(10.8, _soft))
            : accepted
                ? const SizedBox.shrink()
                : _link('resend', 'Resend code', _soft, _resend),
        Alignment.centerRight,
      ),
      Positioned.fill(child: _field()),
      Positioned(left: fieldLeft, width: fieldRight - fieldLeft, top: 274, height: fieldHeight, child: _button()),
      _line(
        339.3,
        accepted ? 'none' : label,
        !code
            ? Text.rich(
                TextSpan(
                  text: 'New to Driftway? ',
                  style: _style(10.8, _soft),
                  children: [TextSpan(text: 'Create an account', style: _style(10.8, Colors.white, FontWeight.w500))],
                ),
              )
            : accepted
                ? const SizedBox.shrink()
                : _link('back', 'Back to password', const Color(0xFF8B8C91), _back),
        Alignment.center,
      ),
    ];
  }

  Widget _link(String key, String label, Color color, VoidCallback onTap) => Pressable(
        key: ValueKey(key),
        onTap: _step == _Step.code ? onTap : () {},
        builder: (lit) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(label, style: _style(10.8, lit ? Colors.white : color)),
        ),
      );

  Widget _emailField() {
    final asked = !_codeWords;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12.8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: Colors.white.withValues(alpha: !asked ? 0 : (_emailFocus.hasFocus ? 0.55 : 0.24)),
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: asked ? 1 : 0.65,
        child: TextField(
          key: const ValueKey('email'),
          controller: _email,
          focusNode: _emailFocus,
          enabled: _step == _Step.password,
          keyboardType: TextInputType.emailAddress,
          onSubmitted: (_) => _passwordFocus.requestFocus(),
          cursorColor: Colors.white,
          cursorWidth: 1,
          style: _style(11.4),
          decoration: const InputDecoration.collapsed(hintText: ''),
        ),
      ),
    );
  }

  Widget _button() {
    final (label, waiting) = switch (_step) {
      _Step.password => ('Log in', false),
      _ when !_codeWords => ('Checking', true),
      _Step.code => ('Verify', false),
      _Step.verifying => ('Verifying', true),
      _ => ('Verified', false),
    };
    final dark = span(_swellTime, Swell.words, Swell.words + 0.11);
    final complete = _step != _Step.code || _code.text.length == codeLength;
    return Pressable(
      key: const ValueKey('primary'),
      onTap: _primary,
      builder: (lit) => DecoratedBox(
        decoration: BoxDecoration(
          color: Color.lerp(
            lit ? Colors.white : const Color(0xFFECEDEF),
            Colors.white.withValues(alpha: lit ? 0.13 : 0.09),
            dark,
          ),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1 * dark)),
        ),
        child: Center(
          child: SwapLabel(
            label,
            waiting: waiting,
            gap: 0.45,
            style: _style(
              11.4,
              _codeWords ? Colors.white.withValues(alpha: complete ? 0.95 : 0.72) : _ink,
              FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // The field: password, boxes, tick.

  Widget _field() {
    final shaking = _shake.isAnimating ? _shake.value : 1.0;
    final shake = math.sin(shaking * math.pi * 6) * 6 * (1 - shaking);
    final swellTime = _swellTime;
    final collapsing = _step == _Step.accepted || _step == _Step.app;
    return Transform.translate(
      offset: Offset(shake, 0),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: fieldMiddle,
            height: 0,
            child: IgnorePointer(child: CustomPaint(painter: collapsing ? _tickPainter() : _swellPainter(swellTime))),
          ),
          if (swellTime >= Swell.placed && !(collapsing && _collapseTime > 0.06))
            for (var i = 0; i < codeLength; i++)
              Positioned(
                left: boxCentre(i) - boxWidth / 2,
                top: fieldMiddle - fieldHeight / 2,
                width: boxWidth,
                height: fieldHeight,
                child: IgnorePointer(child: ExcludeSemantics(child: _cell(i, swellTime))),
              ),
          if (_step == _Step.password)
            Positioned(
              key: const ValueKey('slot-password'),
              left: _dotsLeft,
              width: _dotsWidth + 9,
              top: fieldMiddle - 17,
              height: 34,
              child: _passwordField(),
            )
          else if (_step == _Step.code || _step == _Step.verifying)
            Positioned(
              // Keeps the field, and its keyboard, when the boxes join the list before it.
              key: const ValueKey('slot-code'),
              left: fieldLeft,
              width: fieldRight - fieldLeft,
              top: fieldMiddle - fieldHeight / 2,
              height: fieldHeight,
              child: _codeField(),
            ),
        ],
      ),
    );
  }

  DotsToOtpPainter _swellPainter(double t) {
    final blue = span(t, 0.4, 0.52);
    final idle = Colors.white.withValues(alpha: _passwordFocus.hasFocus ? 0.55 : 0.28);
    final border = Color.lerp(idle, _blue, blue)!;
    final fill = Color.lerp(Colors.white.withValues(alpha: 0.035), const Color(0x576FB4DC), blue)!;
    final count = _password.text.length;
    return DotsToOtpPainter(
      shapes: t < Swell.ready
          ? [for (final path in Swell.outline(t)) (path: path, border: border, fill: fill, glow: blue / 2)]
          : [for (var i = 0; i < codeLength; i++) _box(i, span(t, 1.45, 1.75))],
      flashes: [for (var i = 0; i < codeLength - 1; i++) Swell.flash(i, t)],
      dots: [
        if (t == 0)
          for (var i = 0; i < count; i++) (at: Offset(_dotAt(i), 0), stretch: 1, radius: _dotSize, color: Colors.white)
        else if (t < Swell.placed && count > 0)
          for (final (x, stretch) in Swell.dots(t, count, _dotAt))
            (
              at: Offset(x, 0),
              stretch: stretch,
              radius: ui.lerpDouble(_dotSize, dotRadius, span(t, 0.12, Swell.placed))!,
              color: Colors.white,
            ),
      ],
    );
  }

  /// A box of its own. Once things are [calm] only the box that is waiting for a digit stays blue.
  FieldShape _box(int i, double calm) {
    final waiting = _step == _Step.code && i == _code.text.length;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(boxCentre(i), 0), width: boxWidth, height: fieldHeight),
          const Radius.circular(boxRadius),
        ),
      );
    if (_refused) return (path: path, border: _red, fill: _red.withValues(alpha: 0.12), glow: 0);
    final rest = waiting ? 0.0 : calm;
    return (
      path: path,
      border: Color.lerp(_blue, _grey, rest)!,
      fill: Color.lerp(const Color(0x576FB4DC), const Color(0x386D86A6), waiting ? calm * 0.6 : calm)!,
      glow: waiting ? (1 + calm) / 2 : (1 - calm) / 2,
    );
  }

  DotsToOtpPainter _tickPainter() {
    final t = _collapseTime;
    final green = Collapse.green(t);
    final joined = Collapse.joined(t);
    return DotsToOtpPainter(
      shapes: [
        for (var i = 0; i < codeLength; i++)
          if (Collapse.solid(i, t) < 1)
            if (Collapse.box(i, t) case final size)
              (
                path: Path()
                  ..addRRect(
                    RRect.fromRectAndRadius(
                      Rect.fromCenter(center: Offset(boxCentre(i), 0), width: size.width, height: size.height),
                      Radius.circular(math.min(boxRadius, size.width / 2)),
                    ),
                  ),
                border: Color.lerp(_grey, _green, green)!,
                fill: Color.lerp(const Color(0x386D86A6), const Color(0x2E62E07E), green)!,
                glow: green * 0.5,
              ),
      ],
      dots: [
        if (joined < 1)
          for (var i = 0; i < codeLength; i++)
            if (Collapse.solid(i, t) case final solid when solid > 0)
              (at: Collapse.dot(i, t), stretch: 1, radius: 3.3 + 0.5 * solid, color: _green.withValues(alpha: solid)),
      ],
      tick: joined,
      tickColor: _green,
    );
  }

  /// What is inside box [i]: a dot until it is its turn, a caret, then the digit.
  Widget _cell(int i, double t) {
    final code = _code.text;
    final typed = i < code.length && Swell.holds(i, t);
    final caret = i == code.length && _step == _Step.code && _codeFocus.hasFocus && t >= Swell.ready;
    final checked = _step == _Step.code || _step == _Step.password
        ? 1.0
        : 1 - 0.6 * span(_verifyingTime, 0.028 * i, 0.028 * i + 0.09);
    return Opacity(
      opacity: checked * (1 - span(_collapseTime, 0, 0.05)),
      child: Center(
        child: Swap(
          id: typed ? 'digit ${code[i]}' : (caret ? 'caret' : 'dot'),
          gap: 0.45,
          child: typed
              ? Text(code[i], style: _style(18.5, Colors.white, FontWeight.w600))
              : caret
                  ? Container(width: 1.3, height: 17, color: const Color(0xFF7CC4F0))
                  : Container(
                      width: dotRadius * 2,
                      height: dotRadius * 2,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 1 - 0.35 * span(t, 1.45, 1.75)),
                        shape: BoxShape.circle,
                      ),
                    ),
        ),
      ),
    );
  }

  /// A real text field for keyboard, caret and selection. Its text is transparent: the painter draws the dots.
  Widget _passwordField() => Semantics(
        label: 'Password',
        child: TextField(
          key: const ValueKey('password'),
          controller: _password,
          focusNode: _passwordFocus,
          obscureText: true,
          obscuringCharacter: _bullet,
          enableSuggestions: false,
          autocorrect: false,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'[\uD800-\uDFFF]')),
            LengthLimitingTextInputFormatter(64),
          ],
          onSubmitted: (_) => _primary(),
          cursorColor: Colors.white,
          cursorWidth: 1,
          cursorHeight: 15,
          style: _dotStyle,
          decoration: const InputDecoration.collapsed(hintText: '').copyWith(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 9.2),
          ),
        ),
      );

  /// Takes the digits. It is invisible, the boxes show what was typed.
  Widget _codeField() => Semantics(
        label: 'Verification code',
        child: Opacity(
          opacity: 0,
          alwaysIncludeSemantics: true,
          child: TextField(
            key: const ValueKey('code'),
            controller: _code,
            focusNode: _codeFocus,
            readOnly: _step == _Step.verifying,
            onChanged: _typed,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(codeLength)],
            onSubmitted: (_) => _primary(),
            onEditingComplete: () {},
            showCursor: false,
            enableInteractiveSelection: false,
            expands: true,
            maxLines: null,
          ),
        ),
      );
}
