import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'slingshot_motion.dart';
import 'slingshot_painters.dart';
import 'topspin_app.dart';

enum _Step { form, entering, app }

class SlingshotPassword extends StatefulWidget {
  const SlingshotPassword({super.key});

  @override
  State<SlingshotPassword> createState() => _SlingshotPasswordState();
}

class _SlingshotPasswordState extends State<SlingshotPassword> with TickerProviderStateMixin {
  static const _lime = Color(0xFFC9E24A);
  static const _ink = Color(0xFF10180A);
  static const _soft = Color(0xFF9FB8D6);
  static const _red = Color(0xFFE88E88);
  static const _green = Color(0xFF63E072);

  static const _textLeft = 60.6;
  static const _textWidth = 225.0;
  static const _pitch = 10.77;
  static const _bullet = '•';

  final _email = TextEditingController(text: 'mina@example.com');
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  var _step = _Step.form;
  var _hidden = true;
  String? _refusal;

  /// The characters on the line, kept apart from the text field so they can outlive it.
  var _text = '';
  var _maskedFrom = <double>[];
  int? _newest;
  var _strength = Strength.empty;
  Throw? _thrown;

  /// The refused password is still in the field, waiting for the line to let go.
  var _loaded = false;

  late final _sag = AnimationController.unbounded(vsync: this);
  late final _typed = _controller(1100);
  late final _throw = _controller((Throw.end * 1000).round());
  late final _enter = _controller((Curl.end * 1000).round());
  late final _return = _controller(320)..value = 1;

  AnimationController _controller(int milliseconds) =>
      AnimationController(vsync: this, duration: Duration(milliseconds: milliseconds));

  @override
  void initState() {
    super.initState();
    _password.addListener(_passwordChanged);
    _throw.addListener(_throwing);
    _enter.addStatusListener((status) {
      if (status == AnimationStatus.completed) _arrive();
    });
  }

  @override
  void dispose() {
    for (final c in [_sag, _typed, _throw, _enter, _return]) {
      c.dispose();
    }
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  double get _throwTime => _throw.value * Throw.end;
  double get _enterTime => _enter.value * Curl.end;

  /// From the press until the field is ready for another password.
  bool get _pulling => _thrown != null && _throwTime < Throw.ready;
  bool get _busy => _pulling || _step != _Step.form;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  // Typing.

  double _maskedAt(int i) {
    final since = _typed.value * 1.1;
    final wait = i == _newest ? 0.9 : 0.0;
    return (_maskedFrom[i] + math.max(0, since - wait) / 0.07).clamp(0.0, 1.0);
  }

  void _passwordChanged() {
    final next = _password.text;
    if (next == _text) return;
    final masked = [for (var i = 0; i < _text.length; i++) _maskedAt(i)];
    final shorter = math.min(_text.length, next.length);
    var head = 0;
    while (head < shorter && _text[head] == next[head]) {
      head++;
    }
    var tail = 0;
    while (tail < shorter - head && _text[_text.length - 1 - tail] == next[next.length - 1 - tail]) {
      tail++;
    }
    final added = next.length - head - tail;
    setState(() {
      _maskedFrom = [...masked.take(head), for (var i = 0; i < added; i++) 0, ...masked.skip(_text.length - tail)];
      _newest = added > 0 ? head + added - 1 : null;
      _text = next;
      _strength = judge(next).$1;
      if (next.isNotEmpty) _refusal = null;
    });
    _typed.forward(from: 0);
    _settle(restingSag(_strength, next.length));
  }

  /// Turns whatever is still readable into dots, starting from how each character looks now.
  void _maskAll() {
    _maskedFrom = [for (var i = 0; i < _text.length; i++) _hidden ? _maskedAt(i) : 0];
    _newest = null;
    _typed.forward(from: 0);
  }

  void _settle(double sag) {
    if (_still) {
      _sag.value = sag;
    } else {
      _sag.animateWith(
        SpringSimulation(const SpringDescription(mass: 1, stiffness: 520, damping: 26), _sag.value, sag, _sag.velocity),
      );
    }
  }

  // Create account.

  void _submit() {
    if (_busy) return;
    if (_text.isEmpty) return _passwordFocus.requestFocus();
    if (_email.text.trim().isEmpty) return _emailFocus.requestFocus();
    if (_strength == Strength.strong) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (_still) return _arrive();
      _maskAll();
      setState(() => _step = _Step.entering);
      _enter.forward(from: 0);
      return;
    }
    final refusal = _strength == Strength.common
        ? 'Thrown out: too common. Try 3 or 4 words.'
        : 'Thrown out: too short. Try 3 or 4 words.';
    if (_still) {
      _password.clear();
      setState(() => _refusal = refusal);
      return;
    }
    _sag.stop();
    _maskAll();
    setState(() {
      _refusal = refusal;
      _loaded = true;
      _thrown = Throw(from: [for (var i = 0; i < _text.length; i++) _xOf(i)], startSag: _sag.value);
    });
    _throw.forward(from: 0);
  }

  void _throwing() {
    if (_loaded && _throwTime >= Throw.release) {
      _loaded = false;
      _password.clear();
      _sag
        ..stop()
        ..value = 0;
    }
    if (_throwTime >= Throw.ready && !_passwordFocus.hasFocus && !_emailFocus.hasFocus) _passwordFocus.requestFocus();
    if (_throw.isCompleted) setState(() => _thrown = null);
  }

  void _arrive() => setState(() {
        _step = _Step.app;
        _return.value = 0;
      });

  void _logOut() {
    _password.clear();
    _sag
      ..stop()
      ..value = 0;
    _enter.reset();
    setState(() {
      _step = _Step.form;
      _hidden = true;
      _refusal = null;
    });
    if (_still) {
      _return.value = 1;
    } else {
      _return.forward(from: 0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _passwordFocus.requestFocus();
    });
  }

  String get _name {
    final first = _email.text.trim().split(RegExp(r'[@._+-]')).first;
    return first.isEmpty ? 'player' : first[0].toUpperCase() + first.substring(1);
  }

  // Text metrics. The text field is invisible but drives the caret, so both use the same spacing.

  TextStyle get _base => Theme.of(context)
      .textTheme
      .bodyLarge!
      .merge(const TextStyle(fontSize: 12.5, height: 1.2, letterSpacing: 0, fontWeight: FontWeight.w400));

  static double _widthOf(String text, TextStyle style) {
    final painter = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  double get _slot => _text.isEmpty ? _pitch : math.min(_pitch, (_textWidth - 8) / _text.length);

  double get _spacing {
    if (_hidden) return _slot - _widthOf(_bullet, _base);
    if (_text.isEmpty) return 0;
    return math.min(0, (_textWidth - 8 - _widthOf(_text, _base)) / _text.length);
  }

  /// Centre of character [i] on the line.
  double _xOf(int i) {
    if (_hidden) return _textLeft + (i + 0.5) * _slot;
    final style = _base;
    final before = _widthOf(_text.substring(0, i), style);
    final after = _widthOf(_text.substring(0, i + 1), style);
    return _textLeft + (before + after) / 2 + (i + 0.5) * _spacing;
  }

  double get _dotRadius => math.min(3.5, _slot * 0.33);

  List<SlingChar> _typedChars(SlingLine line) => [
        for (var i = 0; i < _text.length; i++)
          if (_xOf(i) case final x)
            SlingChar(
              Offset(x, line.yAt(x) - typedLift),
              glyph: _text[i],
              masked: _hidden || _busy ? _maskedAt(i) : 0,
              radius: _dotRadius,
            ),
      ];

  List<SlingChar> _thrownChars(double t) => [
        for (var i = 0; i < _thrown!.from.length; i++)
          if (_thrown!.dot(i, t) case (final at, final opacity))
            SlingChar(
              at,
              glyph: i < _text.length ? _text[i] : '',
              masked: i < _text.length ? _maskedAt(i) : 1,
              radius: t < Throw.release ? _dotRadius : 3.5,
              opacity: opacity,
            ),
      ];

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
                listenable: Listenable.merge([_sag, _typed, _throw, _enter, _return, _emailFocus, _passwordFocus, _password]),
                builder: (context, _) => Stack(children: _layers()),
              ),
            ),
          ),
        ),
      );

  List<Widget> _layers() {
    final veil = _step == _Step.app ? 0.0 : _return.value;
    final t = _enterTime;
    return [
      Positioned.fill(
        child: IgnorePointer(
          ignoring: veil > 0,
          child: ExcludeFocus(
            excluding: veil > 0,
            child: ExcludeSemantics(
              excluding: veil > 0,
              child: ImageFiltered(
                enabled: veil > 0,
                imageFilter: ui.ImageFilter.blur(sigmaX: 9 * veil, sigmaY: 9 * veil, tileMode: TileMode.clamp),
                child: RepaintBoundary(child: TopspinApp(name: _name, onLogOut: _logOut)),
              ),
            ),
          ),
        ),
      ),
      if (veil > 0) ...[
        Positioned.fill(child: ColoredBox(color: const Color(0xFF020B18).withValues(alpha: 0.24 * veil))),
        Positioned.fill(
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - Curves.easeOut.transform(veil))),
            child: Opacity(opacity: veil, child: _card()),
          ),
        ),
      ],
      if (_step == _Step.entering && t > 1.62) ...[
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _RingClipper(Curl.radius(t)),
                child: Opacity(
                  opacity: span(t, 1.62, Curl.opens),
                  child: RepaintBoundary(child: TopspinApp(name: _name, onLogOut: _logOut)),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: CurlPainter(t: t, tone: _green, chars: const [])))),
      ],
      if (_thrown != null && _throwTime >= Throw.release)
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: FlightPainter(_thrownChars(_throwTime))))),
    ];
  }

  Widget _card() {
    final entering = _step == _Step.entering;
    final line = switch (_thrown) {
      final thrown? when _pulling => thrown.line(_throwTime),
      _ when entering => Curl.line(_enterTime),
      _ => SlingLine(_sag.value),
    };
    final deepest = line.yAt((lineLeft + lineRight) / 2);
    final form = entering ? Curl.formOpacity(_enterTime) : 1.0;
    return Stack(
      children: [
        Positioned.fromRect(
          rect: const Rect.fromLTRB(32.5, 158.5, 327.5, 481),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              gradient: const LinearGradient(
                begin: Alignment(-0.3, -1),
                end: Alignment(0.3, 1),
                colors: [Color(0xF0245C93), Color(0xF01A4588), Color(0xF5092149), Color(0xF8051430)],
                stops: [0, 0.4, 0.74, 1],
              ),
              boxShadow: const [BoxShadow(color: Color(0x66000814), blurRadius: 30, offset: Offset(0, 10))],
            ),
          ),
        ),
        if (form > 0) Positioned.fill(child: Opacity(opacity: form, child: Stack(children: _form(line)))),
        Positioned.fill(child: IgnorePointer(child: _line(line))),
        Positioned(
          left: lineLeft,
          top: math.max(398, deepest + 1.4),
          width: lineWidth,
          height: 33.4,
          child: _button(),
        ),
      ],
    );
  }

  TextStyle _style(double size, [Color color = Colors.white, FontWeight weight = FontWeight.w400]) =>
      topspinStyle(size, color, weight);

  List<Widget> _form(SlingLine line) {
    final focused = _passwordFocus.hasFocus && !_busy;
    return [
      const Positioned(left: 51.6, top: 179.8, child: TopspinMark(size: 31)),
      Positioned(left: 93.9, top: 178.5, child: Text('Join Topspin', style: _style(13.5, Colors.white, FontWeight.w600))),
      Positioned(left: 93.9, top: 199, child: Text('Find a free court and play tonight.', style: _style(11, _soft))),
      Positioned(left: 52, top: 233.5, child: Text('Email', style: _style(10.8, Colors.white, FontWeight.w500))),
      Positioned(
        left: lineLeft,
        top: 253.3,
        width: lineWidth,
        height: 33.4,
        child: _emailField(),
      ),
      Positioned(left: 52, top: 301, child: Text('Password', style: _style(10.8, Colors.white, FontWeight.w500))),
      Positioned.fill(
        child: IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: focused ? 1 : 0),
            duration: const Duration(milliseconds: 150),
            builder: (context, focus, _) => CustomPaint(
              painter: FieldPainter(line: line, focus: focus, gap: _pulling ? Throw.gap(_throwTime) : 0),
            ),
          ),
        ),
      ),
      Positioned(left: _textLeft, top: 321, width: _textWidth, height: 34, child: _passwordField(line)),
      Positioned(
        left: 280,
        top: 324.5,
        width: 27,
        height: 27,
        child: IconButton(
          key: const ValueKey('eye'),
          padding: EdgeInsets.zero,
          tooltip: _hidden ? 'Show password' : 'Hide password',
          onPressed: _busy ? null : () => setState(() => _hidden = !_hidden),
          icon: Icon(
            _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 13,
            color: const Color(0xFFB4C6DC),
          ),
        ),
      ),
      Positioned(left: 52, right: 40, top: 374.5, child: _message()),
      Positioned(
        left: 0,
        right: 0,
        top: 448.5,
        child: Text.rich(
          TextSpan(
            text: 'Already have an account? ',
            style: _style(10.8, const Color(0xFF9DB0C9)),
            children: [TextSpan(text: 'Log in', style: _style(10.8, Colors.white, FontWeight.w600))],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ];
  }

  Widget _emailField() {
    OutlineInputBorder border(Color color) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: BorderSide(color: color));
    final idle = border(Colors.white.withValues(alpha: 0.18));
    return TextField(
      key: const ValueKey('email'),
      controller: _email,
      focusNode: _emailFocus,
      readOnly: _busy,
      keyboardType: TextInputType.emailAddress,
      onSubmitted: (_) => _passwordFocus.requestFocus(),
      cursorColor: Colors.white,
      cursorWidth: 1,
      style: _style(12.3),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFF0C2850),
        contentPadding: const EdgeInsets.symmetric(horizontal: 6.3, vertical: 10),
        enabledBorder: idle,
        focusedBorder: border(const Color(0xFF78BBF5)),
      ),
    );
  }

  /// A real text field for keyboard, caret and selection. Its text is transparent: [LinePainter] draws the characters.
  Widget _passwordField(SlingLine line) {
    final caret = _password.selection.extentOffset.clamp(0, _text.length);
    final x = caret == 0 ? _textLeft : _xOf(caret - 1);
    return Transform.translate(
      offset: Offset(0, line.yAt(x) - lineRest),
      child: Semantics(
        label: 'Password',
        child: TextField(
          key: const ValueKey('password'),
          controller: _password,
          focusNode: _passwordFocus,
          autofocus: true,
          readOnly: _busy,
          showCursor: !_busy,
          obscureText: _hidden,
          obscuringCharacter: _bullet,
          enableSuggestions: false,
          autocorrect: false,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'[\uD800-\uDFFF]')),
            LengthLimitingTextInputFormatter(64),
          ],
          onSubmitted: (_) => _submit(),
          onEditingComplete: () {},
          cursorColor: const Color(0xFFD5E6F8),
          cursorWidth: 1,
          cursorHeight: 13,
          textAlignVertical: TextAlignVertical.center,
          expands: false,
          style: _base.copyWith(color: Colors.transparent, letterSpacing: _spacing),
          decoration: const InputDecoration.collapsed(hintText: '').copyWith(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 9.5),
          ),
        ),
      ),
    );
  }

  Widget _line(SlingLine line) {
    final entering = _step == _Step.entering;
    final t = _enterTime;
    if (entering && t >= Curl.created) {
      return CustomPaint(
        painter: CurlPainter(
          t: t,
          tone: _green,
          chars: [
            for (var i = 0; i < _text.length; i++)
              SlingChar(
                Curl.dot(t, _xOf(i), _text.length < 2 ? 0 : i / (_text.length - 1)),
                radius: ui.lerpDouble(_dotRadius, 2.6, span(t, 0.86, 1.09))!,
              ),
          ],
        ),
      );
    }
    final tone = _pulling
        ? const Color(0xFFE4655C)
        : switch (_strength) {
            Strength.empty => const Color(0xFF6E93BC),
            Strength.weak => const Color(0xFFBE9AA2),
            Strength.common => const Color(0xFFE07F78),
            Strength.strong => _green,
          };
    final released = _pulling && _throwTime >= Throw.release;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: tone),
      duration: const Duration(milliseconds: 200),
      builder: (context, color, _) => CustomPaint(
        painter: LinePainter(
          line: line,
          tone: color!,
          style: _base,
          chars: released
              ? const []
              : _pulling
                  ? _thrownChars(_throwTime)
                  : _typedChars(line),
        ),
      ),
    );
  }

  Widget _message() {
    final refused = _refusal != null && _text.isEmpty;
    final text = refused ? _refusal! : judge(_text).$2;
    final color = refused ? _red : switch (_strength) { Strength.common => _red, Strength.strong => _green, _ => _soft };
    return AnimatedOpacity(
      opacity: _pulling ? 0 : 1,
      duration: Duration(milliseconds: _pulling ? 80 : 160),
      child: Semantics(
        liveRegion: true,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: color),
          duration: const Duration(milliseconds: 200),
          builder: (context, color, _) =>
              Text(_pulling ? '' : text, maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(10.8, color!)),
        ),
      ),
    );
  }

  Widget _button() {
    final (label, waiting) = switch (_step) {
      _Step.form => ('Create account', false),
      _ when _enterTime < Curl.created => ('Creating account', true),
      _ => ('Account created', false),
    };
    return Semantics(
      button: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            _submit();
            return null;
          }),
        },
        child: GestureDetector(
          key: const ValueKey('create'),
          onTap: _submit,
          child: DecoratedBox(
            decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                transitionBuilder: (child, animation) => _swap(child, animation, leaving: child.key != ValueKey(label)),
                child: Row(
                  key: ValueKey(label),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (waiting) ...[
                      const SizedBox.square(
                        dimension: 9,
                        child: CircularProgressIndicator(strokeWidth: 1.3, color: _ink),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(label, style: _style(11.2, _ink, FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The old label leaves upwards and the new one comes from below, both out of focus on the way.
  static Widget _swap(Widget child, Animation<double> animation, {required bool leaving}) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final away = 1 - animation.value;
          return Transform.translate(
            offset: Offset(0, (leaving ? -7 : 7) * away),
            child: Opacity(
              opacity: animation.value,
              child: ImageFiltered(
                enabled: away > 0,
                imageFilter: ui.ImageFilter.blur(sigmaX: 2.5 * away, sigmaY: 2.5 * away, tileMode: TileMode.decal),
                child: child,
              ),
            ),
          );
        },
      );
}

class _RingClipper extends CustomClipper<Path> {
  const _RingClipper(this.radius);

  final double radius;

  @override
  Path getClip(Size size) => Path()..addOval(Rect.fromCircle(center: Curl.centre, radius: radius));

  @override
  bool shouldReclip(_RingClipper old) => old.radius != radius;
}
