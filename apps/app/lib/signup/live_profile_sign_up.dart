import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../login/code_field.dart' show codeLength;
import '../login/login_parts.dart' show Pressable;
import '../login/slingshot_motion.dart' show span;
import 'form_parts.dart';
import 'panel_parts.dart';
import 'pictures.dart';
import 'profile_photo.dart';
import 'sign_up_motion.dart';

enum _Step { details, verify, photo }

enum _File { away, resting, held, flying }

enum _Upload { none, sending, done }

/// A sign-up page for a desktop browser. The coloured panel slides over from the log-in form and shows the profile
/// while it is being filled in; at the end it opens over the whole window.
class LiveProfileSignUp extends StatefulWidget {
  const LiveProfileSignUp({super.key, this.code = '482913'});

  final String code;

  @override
  State<LiveProfileSignUp> createState() => _LiveProfileSignUpState();
}

class _LiveProfileSignUpState extends State<LiveProfileSignUp> with TickerProviderStateMixin {
  static const _slot = Offset(162, 407);
  static const _slotSize = 108.0;
  static const _editorPlace = Offset(270, 162);
  static const _fileRest = Offset(93, 690);
  static const _fileOutside = Offset(-150, 676);
  static const _resendAfter = 30;

  AnimationController _timer(double seconds, [double value = 0]) =>
      AnimationController(vsync: this, duration: _length(seconds), value: value);

  static Duration _length(double seconds) => Duration(microseconds: (seconds * 1e6).round());

  late final _entrance = _timer(Entrance.end);
  late final _side = _timer(Sides.end);
  late final _turn = _timer(Turn.end, 1);
  late final _open = _timer(Opening.end);
  late final _camera = _timer(0.55, 1);
  late final _message = _timer(0.24);
  late final _accept = _timer(0.45);
  late final _slide = _timer(0.32, 1);
  late final _ring = _timer(0.32, 1);
  late final _dialog = _timer(0.24);
  late final _flight = _timer(0.36, 1);
  late final _sending = _timer(1.4);
  late final _lift = _timer(0.85, 1);
  late final _flash = _timer(0.26, 1);
  late final _checking = _timer(0.7);
  late final _clock = _timer(0.5);

  late final _motion = Listenable.merge([
    _entrance, _side, _turn, _open, _camera, _message, _accept, _slide, _ring, _dialog, _flight, _sending, _lift, _flash, //
  ]);

  final _logInEmail = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _handle = TextEditingController();
  final _code = TextEditingController();
  final _focus = {
    for (final name in const ['log-in-email', 'password', 'name', 'email', 'handle', 'code']) name: FocusNode(),
  };

  late final ui.Image _photo = takePhoto();

  var _signingUp = false;
  var _made = false;
  var _step = _Step.details;
  var _from = _Step.details;
  var _phase = Phase.idle;
  var _viewFrom = Shot.whole;
  var _view = Shot.whole;

  /// Changes whenever the page goes somewhere else, so that a sequence that is still under way knows it is over.
  var _run = 0;

  var _hidden = true;
  var _keep = true;
  String? _logInNote;
  String? _detailsNote;

  var _handleChecked = false;
  var _lastHandle = '';
  var _verified = false;
  var _refused = false;
  var _resendIn = _resendAfter;
  Timer? _countdown;

  var _file = _File.away;
  var _filePlace = _fileOutside;
  var _slideFrom = _fileOutside;
  var _slideTo = _fileOutside;
  var _editing = false;
  var _framing = const Framing();
  var _upload = _Upload.none;
  ProfilePicture? _picture;
  ProfilePicture? _shown;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    for (final text in [_name, _email]) {
      text.addListener(_refresh);
    }
    _handle.addListener(_handleTyped);
    _code.addListener(_codeTyped);
    for (final node in _focus.values) {
      node.addListener(_refresh);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _play(_entrance);
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    for (final controller in [
      _entrance, _side, _turn, _open, _camera, _message, _accept, _slide, _ring, _dialog, _flight, _sending, _lift, _flash, //
      _checking, _clock,
    ]) {
      controller.dispose();
    }
    for (final text in [_logInEmail, _password, _name, _email, _handle, _code]) {
      text.dispose();
    }
    for (final node in _focus.values) {
      node.dispose();
    }
    _photo.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  // Time.

  Future<void> _play(AnimationController controller) async {
    if (_still) {
      controller.value = 1;
    } else {
      await controller.forward(from: 0);
    }
  }

  void _undo(AnimationController controller) => _still ? controller.value = 0 : controller.reverse();

  Future<void> _wait(double seconds) {
    _clock.duration = _length(seconds);
    return _clock.forward(from: 0);
  }

  bool _over(int run) => !mounted || run != _run;

  void _look(Shot view, [double seconds = 0.55]) {
    if (view == _view) return;
    _viewFrom = _view;
    _view = view;
    _camera.duration = _length(seconds);
    _play(_camera);
  }

  // Changing sides.

  void _toSignUp() {
    if (_signingUp) return;
    _run++;
    FocusScope.of(context).unfocus();
    setState(() {
      _signingUp = true;
      _phase = Phase.idle;
      _step = _from = _Step.details;
      _logInNote = null;
    });
    _still ? _side.value = 1 : _side.forward();
  }

  void _toLogIn() {
    if (!_signingUp || _made) return;
    _run++;
    FocusScope.of(context).unfocus();
    _countdown?.cancel();
    _undo(_message);
    _look(Shot.whole);
    if (_file != _File.away) _slideFile(_fileOutside, _File.away);
    setState(() {
      _signingUp = false;
      _phase = Phase.idle;
    });
    _still ? _side.value = 0 : _side.reverse();
  }

  Future<void> _logIn(String note) async {
    if (_phase != Phase.idle) return;
    final run = ++_run;
    FocusScope.of(context).unfocus();
    setState(() => _phase = Phase.busy);
    await _wait(0.6);
    if (_over(run)) return;
    setState(() {
      _phase = Phase.idle;
      _logInNote = note;
    });
  }

  void _turnTo(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _from = _step;
      _step = step;
      _phase = Phase.idle;
    });
    _play(_turn);
  }

  // Details.

  static final _address = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s.]{2,}$');

  bool get _emailLooksRight => _address.hasMatch(_email.text.trim());

  bool get _handleFits => _handle.text.length >= 3;

  Future<void> _handleTyped() async {
    if (_handle.text == _lastHandle) return;
    _lastHandle = _handle.text;
    _checking.stop();
    setState(() => _handleChecked = false);
    if (!_handleFits) return _checking.reset();
    await _checking.forward(from: 0);
    if (mounted) setState(() => _handleChecked = true);
  }

  /// The first part of the check waits for someone to stop typing.
  bool get _handleBusy => _handleFits && !_handleChecked && _checking.value > 0.3;

  Future<void> _continue() async {
    if (_phase != Phase.idle) return;
    final (missing, note) = _name.text.trim().isEmpty
        ? ('name', 'Add your full name first.')
        : !_emailLooksRight
        ? ('email', 'Enter a full email address, like ira@studio.example.')
        : !_handleFits
        ? ('handle', 'Pick a username with at least 3 characters.')
        : (null, null);
    setState(() => _detailsNote = note);
    if (missing != null) return _focus[missing]!.requestFocus();
    final run = ++_run;
    setState(() => _phase = Phase.busy);
    await _wait(_handleChecked ? 0.55 : 0.9);
    if (_over(run)) return;
    _turnTo(_Step.verify);
    _focus['code']!.requestFocus();
    _sendCode();
  }

  // The code.

  Future<void> _sendCode() async {
    _code.clear();
    _countdown?.cancel();
    setState(() {
      _refused = false;
      _resendIn = _resendAfter;
    });
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendIn == 1) timer.cancel();
      setState(() => _resendIn--);
    });
    final run = _run;
    await _wait(0.42);
    if (_over(run)) return;
    _play(_message);
  }

  void _codeTyped() {
    if (_code.text.isNotEmpty && _refused) _refused = false;
    setState(() {});
    if (_code.text.length == codeLength && _step == _Step.verify && _phase == Phase.idle) _verify();
  }

  Future<void> _verify() async {
    if (_phase != Phase.idle) return;
    if (_code.text.length < codeLength) return _focus['code']!.requestFocus();
    final run = ++_run;
    final right = _code.text == widget.code;
    setState(() => _phase = Phase.busy);
    await _wait(0.5);
    if (_over(run)) return;
    if (!right) {
      _code.clear();
      setState(() {
        _phase = Phase.idle;
        _refused = true;
      });
      return _focus['code']!.requestFocus();
    }
    _countdown?.cancel();
    _undo(_message);
    _play(_accept);
    setState(() {
      _phase = Phase.done;
      _verified = true;
    });
    await _wait(0.72);
    if (_over(run)) return;
    _turnTo(_Step.photo);
    _look(Shot.form, 0.6);
    await _wait(0.4);
    if (_over(run)) return;
    _slideFile(_fileRest, _File.resting);
  }

  void _changeEmail() {
    if (_phase != Phase.idle) return;
    _run++;
    _countdown?.cancel();
    _undo(_message);
    _turnTo(_Step.details);
    _focus['email']!.requestFocus();
  }

  // The photo.

  Offset get _fileNow => switch (_file) {
    _File.held => _filePlace,
    _ => Offset.lerp(_slideFrom, _slideTo, Curves.easeOutCubic.transform(_slide.value))!,
  };

  bool get _overSlot => (_file == _File.held || _file == _File.flying) && (_fileNow - _slot).distance < 78;

  Future<void> _slideFile(Offset to, _File then, [double seconds = 0.32]) {
    _slideFrom = _fileNow;
    _slideTo = to;
    _slide.duration = _length(seconds);
    setState(() => _file = then);
    return _play(_slide);
  }

  void _grab() => setState(() {
    _filePlace = _fileNow;
    _file = _File.held;
  });

  void _drag(Offset delta) => setState(() => _filePlace += delta);

  void _letGo() => _overSlot ? _dropFile(0.12) : _slideFile(_fileRest, _File.resting);

  /// The file goes into the circle and the editor opens.
  Future<void> _dropFile(double seconds) async {
    final run = ++_run;
    await _slideFile(_slot, _File.flying, seconds);
    if (_over(run)) return;
    setState(() => _file = _File.away);
    _slideFrom = _slideTo = _fileOutside;
    _play(_ring);
    _look(Shot.editor, 0.5);
    await _wait(0.42);
    if (_over(run)) return;
    _edit();
  }

  void _browse() {
    if (_phase != Phase.idle || _editing || _upload == _Upload.sending || _file == _File.flying) return;
    if (_file == _File.resting) {
      _dropFile(0.34);
    } else {
      _run++;
      _look(Shot.editor, 0.5);
      _edit();
    }
  }

  void _edit() {
    FocusScope.of(context).unfocus();
    setState(() {
      _editing = true;
      _framing = _picture?.framing ?? const Framing();
    });
    _play(_dialog);
  }

  Future<void> _closeEditor() async {
    final run = ++_run;
    _look(Shot.form, 0.5);
    if (_picture?.framing == null) _slideFile(_fileRest, _File.resting);
    if (_still) {
      _dialog.value = 0;
    } else {
      await _dialog.reverse();
    }
    if (!_over(run)) setState(() => _editing = false);
  }

  Future<void> _saveEditor() async {
    if (_dialog.status == AnimationStatus.reverse) return;
    final run = ++_run;
    final picture = ProfilePicture.photo(_framing);
    setState(() {
      _picture = picture;
      _upload = _Upload.none;
    });
    _look(Shot.form, 0.5);
    _undo(_dialog);
    await _play(_flight);
    if (_over(run)) return;
    setState(() {
      _editing = false;
      _upload = _Upload.sending;
    });
    await _play(_sending);
    if (_over(run)) return;
    setState(() => _upload = _Upload.done);
    await _wait(0.3);
    if (_over(run)) return;
    await _show(picture, run);
  }

  Future<void> _pick(int avatar) async {
    if (_phase != Phase.idle || _editing || _upload == _Upload.sending || _file == _File.flying) return;
    final run = ++_run;
    final picture = ProfilePicture.avatar(avatar);
    setState(() {
      _picture = picture;
      _upload = _Upload.done;
    });
    await _wait(0.26);
    if (_over(run)) return;
    await _show(picture, run);
  }

  /// A copy of the picture flies over to the profile.
  Future<void> _show(ProfilePicture picture, int run) async {
    _look(Shot.whole, 0.6);
    await _play(_lift);
    if (_over(run)) return;
    setState(() => _shown = picture);
    _play(_flash);
  }

  // The end.

  Future<void> _create() async {
    if (_phase != Phase.idle || _editing || _upload == _Upload.sending || _file == _File.flying) return;
    final run = ++_run;
    FocusScope.of(context).unfocus();
    if (_file != _File.away) _slideFile(_fileOutside, _File.away);
    _look(Shot.whole);
    _lift.value = 1;
    setState(() {
      _shown = _picture;
      _phase = Phase.busy;
    });
    await _wait(0.65);
    if (_over(run)) return;
    setState(() => _made = true);
    await _play(_open);
  }

  Future<void> _editProfile() async {
    final run = ++_run;
    setState(() => _phase = Phase.idle);
    if (_still) {
      _open.value = 0;
    } else {
      _open.value = Opening.settled / Opening.end;
      await _open.reverse();
    }
    if (!_over(run)) setState(() => _made = false);
  }

  void _startOver() {
    _run++;
    _countdown?.cancel();
    for (final text in [_logInEmail, _password, _name, _email, _handle, _code]) {
      text.clear();
    }
    for (final controller in [_side, _open, _message, _accept, _dialog, _sending]) {
      controller.value = 0;
    }
    _slideFrom = _slideTo = _filePlace = _fileOutside;
    setState(() {
      _signingUp = _made = _verified = _refused = _editing = false;
      _step = _from = _Step.details;
      _phase = Phase.idle;
      _file = _File.away;
      _upload = _Upload.none;
      _picture = _shown = null;
      _detailsNote = _logInNote = null;
    });
    _play(_entrance);
  }

  // Layout. Everything sits at a fixed place in the window.

  @override
  Widget build(BuildContext context) => ClipRect(
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFECE8FD), Color(0xFFF1F1F9), Color(0xFFDCE8FC)],
        ),
      ),
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.fromSize(
            size: deskSize,
            child: Material(
              type: MaterialType.transparency,
              child: ListenableBuilder(listenable: _motion, builder: (context, _) => _desk()),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _desk() {
    final t = Curves.easeInOutCubic.transform(_camera.value);
    final origin = Offset.lerp(_viewFrom.origin, _view.origin, t)!;
    final scale = mix(_viewFrom.scale, _view.scale, t);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: 0,
          width: windowSize.width,
          height: windowSize.height,
          child: Transform(
            transform: Matrix4.translationValues(origin.dx, origin.dy, 0)..scaleByDouble(scale, scale, 1, 1),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: _window()),
                if (_file != _File.away || _slide.isAnimating) _fileOnDesk(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _window() {
    final dim = _dialog.value;
    final open = _open.value * Opening.end;
    final panel = open > 0 ? Opening.panel(open) : Sides.panel(_side.value * Sides.end);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x33302060), blurRadius: 60, offset: Offset(0, 28)),
          BoxShadow(color: Color(0x1F302060), blurRadius: 4, spreadRadius: 0.5),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF8F7FB), Color(0xFFF1F0F8)],
                  ),
                ),
              ),
            ),
            if (_side.value < 1) _group('log-in', active: !_signingUp, children: _logInForm()),
            if (_side.value > 0 && open < Opening.settled)
              _group('sign-up', active: _signingUp && !_made && !_editing, children: _signUpForm()),
            _group('panel', active: _made, children: _panel(panel, open)),
            if (_message.value > 0) _toast(),
            if (_lift.value < 1) _liftedCopy(),
            if (dim > 0)
              Positioned.fill(
                key: const ValueKey('dim'),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: ColoredBox(color: const Color(0xFF1B1630).withValues(alpha: 0.36 * dim)),
                ),
              ),
            if (dim > 0) _editor(dim),
            if (_editing && _flight.value < 1 && _picture != null && !_dialog.isForwardOrCompleted) _flyingPhoto(),
            const Positioned(left: 0, right: 0, top: 0, height: barHeight, child: _AddressBar()),
          ],
        ),
      ),
    );
  }

  Widget _group(String name, {required bool active, required List<Widget> children}) => Positioned.fill(
    key: ValueKey('page-$name'),
    child: IgnorePointer(
      ignoring: !active,
      child: ExcludeFocus(
        excluding: !active,
        child: ExcludeSemantics(
          excluding: !active && name != 'panel',
          child: Stack(children: children),
        ),
      ),
    ),
  );

  /// Something in the window, on its way in or out: [shown] goes from 0 to 1.
  Widget _put(Rect place, Widget child, {double shown = 1, Offset shift = Offset.zero, Key? key}) => Positioned.fromRect(
    key: key,
    rect: place.shift(shift),
    child: IgnorePointer(
      ignoring: shown < 0.5,
      child: Opacity(opacity: shown, child: child),
    ),
  );

  /// One line of the form around the height [middle].
  Rect _row(double left, double middle, [double height = 34]) => Rect.fromLTWH(left, middle - height / 2, columnWidth, height);

  /// Two things at the ends of a line. They shrink before they touch.
  Widget _ends(Widget left, Widget right) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        flex: 3,
        child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: left),
      ),
      Flexible(
        flex: 2,
        child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: right),
      ),
    ],
  );

  Widget _middle(String text, String link, String key, VoidCallback onTap) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          Text('$text ', style: words(13.5, muted)),
          LinkWords(link, key: ValueKey(key), onTap: onTap),
        ],
      ),
    ),
  );

  Widget get _brand => Row(
    children: [
      const MoonweaveMark(size: 29),
      const SizedBox(width: 10),
      Text('Moonweave', style: words(18, ink, FontWeight.w700).copyWith(letterSpacing: -0.4)),
    ],
  );

  List<Widget> _logInForm() {
    final time = _entrance.value * Entrance.end;
    var i = 0;
    Widget row(double top, double bottom, Widget child) {
      final shown = Entrance.row(i++, time);
      return _put(
        Rect.fromLTRB(logInLeft, top, logInLeft + columnWidth, bottom),
        child,
        shown: shown,
        shift: Offset(0, 14 * (1 - shown)),
      );
    }

    return [
      row(78, 110, _ends(_brand, Text('Help', style: words(13.5, muted, FontWeight.w500)))),
      row(
        148,
        190,
        Align(
          alignment: Alignment.centerLeft,
          child: Text('Welcome back', style: words(31, ink, FontWeight.w700)),
        ),
      ),
      row(
        190,
        216,
        RollText(_logInNote ?? 'Log in to pick up where you left off.', style: words(14.5, _logInNote == null ? muted : violet)),
      ),
      row(238, 280, SideSwitch(signUp: _signingUp, onChanged: (signUp) => signUp ? _toSignUp() : _toLogIn())),
      row(
        301,
        356,
        NamedField(
          key: const ValueKey('log-in-email'),
          name: 'Email',
          controller: _logInEmail,
          focus: _focus['log-in-email']!,
          keyboard: TextInputType.emailAddress,
          hints: const [AutofillHints.email],
          onDone: _focus['password']!.requestFocus,
        ),
      ),
      row(
        367,
        422,
        NamedField(
          key: const ValueKey('password'),
          name: 'Password',
          controller: _password,
          focus: _focus['password']!,
          obscure: _hidden,
          hints: const [AutofillHints.password],
          onDone: _checkLogIn,
          trailing: Semantics(
            label: _hidden ? 'Show password' : 'Hide password',
            child: Pressable(
              onTap: () => setState(() => _hidden = !_hidden),
              builder: (lit) =>
                  Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19, color: lit ? ink : faint),
            ),
          ),
        ),
      ),
      row(
        433,
        461,
        _ends(
          Semantics(
            checked: _keep,
            child: Pressable(
              onTap: () => setState(() => _keep = !_keep),
              builder: (lit) => Row(
                children: [
                  AnimatedContainer(
                    duration: paced(context, 120),
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _keep ? violet : Colors.white,
                      borderRadius: BorderRadius.circular(5.5),
                      border: Border.all(color: _keep || lit ? violet : const Color(0xFFCFCCDB)),
                    ),
                    child: _keep ? const CustomPaint(size: Size.square(10), painter: TickPainter(1, Colors.white, 1.9)) : null,
                  ),
                  const SizedBox(width: 9),
                  Text('Keep me logged in', style: words(13.5, muted)),
                ],
              ),
            ),
          ),
          Text('Forgot password?', style: words(13.5, violet, FontWeight.w600)),
        ),
      ),
      row(
        477,
        528,
        SizedBox.expand(
          child: MainButton('Log in', key: const ValueKey('log-in'), phase: _signingUp ? Phase.idle : _phase, onTap: _checkLogIn),
        ),
      ),
      row(
        544,
        568,
        Row(
          children: [
            const Expanded(child: Divider(color: line, height: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Text('or', style: words(13, faint)),
            ),
            const Expanded(child: Divider(color: line, height: 1)),
          ],
        ),
      ),
      row(
        586,
        632,
        QuietButton(
          'Log in with a passkey',
          key: const ValueKey('passkey'),
          icon: Icons.key_outlined,
          radius: 14,
          size: 14.5,
          onTap: () => _logIn('No passkey on this device yet. Sign up first.'),
        ),
      ),
      row(718, 746, _middle('New to Moonweave?', 'Create an account', 'create-an-account', _toSignUp)),
    ];
  }

  void _checkLogIn() {
    if (!_address.hasMatch(_logInEmail.text.trim())) {
      setState(() => _logInNote = 'Enter your email address first.');
      return _focus['log-in-email']!.requestFocus();
    }
    if (_password.text.isEmpty) {
      setState(() => _logInNote = 'Enter your password too.');
      return _focus['password']!.requestFocus();
    }
    _logIn('No account with that email yet. Sign up first.');
  }

  // The sign-up form.

  /// How row [i] of [step] stands: how much of it is there, and how far it is from its place.
  (double, Offset) _standing(_Step step, int i) {
    if (step == _step && _side.value < 1 && _step == _Step.details) {
      final shown = Sides.row(i + 5, _side.value * Sides.end);
      return (shown, Offset(0, 14 * (1 - shown)));
    }
    if (_turn.value == 1) return (1, Offset.zero);
    final time = _turn.value * Turn.end;
    final way = _step.index > _from.index ? 1.0 : -1.0;
    if (step == _step) {
      final shown = Turn.row(i, time);
      return (shown, Offset(way * 54 * (1 - shown), 0));
    }
    final gone = Turn.leaving(time);
    return (1 - gone, Offset(way * -48 * gone, 0));
  }

  Widget _item(_Step step, int i, Rect place, Widget child, {Key? key}) {
    final (shown, shift) = _standing(step, i);
    return _put(place, child, shown: shown, shift: shift, key: key);
  }

  List<Widget> _signUpForm() {
    final time = _side.value * Sides.end;
    var i = 0;
    Widget row(Rect place, Widget child) {
      final shown = Sides.row(i++, time);
      return _put(place, child, shown: shown, shift: Offset(0, 14 * (1 - shown)));
    }

    final (title, subtitle, count) = switch (_step) {
      _Step.details => ('Create your account', 'Join 2.4M creators sharing their best work.', 'Step 1 of 3'),
      _Step.verify => ('Verify your email', 'Enter the code we sent to ${_email.text.trim()}', 'Step 2 of 3'),
      _Step.photo => ('Add a profile photo', 'Drag a photo onto the circle, or upload one.', 'Last step'),
    };
    return [
      row(
        _row(signUpLeft, 94),
        _ends(_brand, RollText(count, style: words(13.5, faint, FontWeight.w500), alignment: Alignment.centerRight)),
      ),
      row(_row(signUpLeft, 167, 40), RollText(title, style: words(31, ink, FontWeight.w700))),
      row(_row(signUpLeft, 201, 24), RollText(subtitle, style: words(14.5, muted))),
      row(_row(signUpLeft, 257, 42), SideSwitch(signUp: _signingUp, onChanged: (signUp) => signUp ? _toSignUp() : _toLogIn())),
      row(const Rect.fromLTWH(signUpLeft, 298, columnWidth, 34), StepBars(step: _step.index)),
      for (final step in _Step.values)
        if (step == _step || (step == _from && _turn.value < 1))
          Positioned.fill(
            key: ValueKey(step),
            child: IgnorePointer(
              ignoring: step != _step,
              child: ExcludeFocus(
                excluding: step != _step,
                child: Stack(
                  children: switch (step) {
                    _Step.details => _details(),
                    _Step.verify => _codeForm(),
                    _Step.photo => _photoForm(),
                  },
                ),
              ),
            ),
          ),
      _put(
        _row(signUpLeft, 731, 28),
        _middle('Already have an account?', 'Log in', 'have-account', _toLogIn),
        shown: Sides.row(11, time),
      ),
    ];
  }

  Phase _phaseOf(_Step step) => step == _step ? _phase : Phase.idle;

  List<Widget> _details() {
    const step = _Step.details;
    final handle = _handle.text;
    return [
      _item(
        step,
        0,
        const Rect.fromLTWH(signUpLeft, 353, columnWidth, NamedField.height),
        NamedField(
          key: const ValueKey('name'),
          name: 'Full name',
          controller: _name,
          focus: _focus['name']!,
          keyboard: TextInputType.name,
          hints: const [AutofillHints.name],
          formatters: [LengthLimitingTextInputFormatter(40)],
          onDone: _focus['email']!.requestFocus,
        ),
      ),
      _item(
        step,
        1,
        const Rect.fromLTWH(signUpLeft, 418, columnWidth, NamedField.height),
        NamedField(
          key: const ValueKey('email'),
          name: 'Email',
          controller: _email,
          focus: _focus['email']!,
          keyboard: TextInputType.emailAddress,
          hints: const [AutofillHints.email],
          formatters: [LengthLimitingTextInputFormatter(60)],
          onDone: _focus['handle']!.requestFocus,
        ),
      ),
      _item(
        step,
        2,
        const Rect.fromLTWH(signUpLeft, 483, columnWidth, NamedField.height),
        ListenableBuilder(
          listenable: _checking,
          builder: (context, _) => NamedField(
            key: const ValueKey('handle'),
            name: 'Username',
            prefix: '@',
            controller: _handle,
            focus: _focus['handle']!,
            hints: const [AutofillHints.newUsername],
            formatters: [
              TextInputFormatter.withFunction((_, next) => next.copyWith(text: next.text.toLowerCase())),
              FilteringTextInputFormatter.allow(RegExp('[a-z0-9._]')),
              LengthLimitingTextInputFormatter(20),
            ],
            onDone: _continue,
            trailing: SizedBox.square(
              dimension: 21,
              child: Center(
                child: _handleChecked
                    ? Ease(
                        key: ValueKey(handle),
                        milliseconds: 220,
                        curve: Curves.easeOutBack,
                        builder: (t, child) => Transform.scale(scale: t, child: child),
                        child: const TickBadge(size: 20),
                      )
                    : _handleBusy
                    ? const Spinner(color: violet, size: 14)
                    : null,
              ),
            ),
          ),
        ),
      ),
      _item(
        step,
        3,
        _row(signUpLeft, 554, 22),
        ListenableBuilder(listenable: _checking, builder: (context, _) => _handleHint(handle)),
      ),
      _item(
        step,
        4,
        const Rect.fromLTWH(signUpLeft, 579, columnWidth, 51),
        MainButton(
          'Continue',
          key: const ValueKey('continue'),
          icon: Icons.arrow_forward,
          phase: _phaseOf(step),
          onTap: _continue,
        ),
      ),
      _item(
        step,
        5,
        _row(signUpLeft, 650, 22),
        RollText(
          _detailsNote ?? 'We’ll email you a 6-digit code to confirm it’s you.',
          alignment: Alignment.center,
          style: words(12.8, _detailsNote == null ? faint : alarm),
        ),
      ),
    ];
  }

  Widget _handleHint(String handle) {
    final (hint, tone) = _handleChecked
        ? ('Nice, @$handle is yours.', leafInk)
        : _handleBusy
        ? ('Checking @$handle…', muted)
        : ('3–20 characters: letters, numbers, dots, underscores', faint);
    return RollText(hint, style: words(12.8, tone));
  }

  List<Widget> _codeForm() {
    const step = _Step.verify;
    return [
      _item(
        step,
        0,
        const Rect.fromLTWH(signUpLeft, 352, columnWidth, 46),
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFEFECFE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDD6FC)),
              ),
              child: const Icon(Icons.mark_email_read_outlined, size: 21, color: violet),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'We just emailed you a 6-digit code. It expires in 10 minutes.',
                style: words(13.8, muted).copyWith(height: 1.4),
              ),
            ),
          ],
        ),
      ),
      for (var i = 0; i < codeLength; i++)
        _item(
          step,
          1 + i,
          Rect.fromLTWH(signUpLeft + i * (_boxWidth + _boxGap), 419, _boxWidth, 59),
          _codeBox(i),
          key: ValueKey('box-$i'),
        ),
      Positioned(
        key: const ValueKey('code-field'),
        left: signUpLeft,
        top: 419,
        width: columnWidth,
        height: 59,
        child: Semantics(
          label: 'Verification code',
          child: TextField(
            key: const ValueKey('code'),
            controller: _code,
            focusNode: _focus['code'],
            readOnly: _phaseOf(step) != Phase.idle,
            showCursor: false,
            enableInteractiveSelection: false,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(codeLength)],
            onSubmitted: (_) => _verify(),
            onEditingComplete: () {},
            expands: true,
            maxLines: null,
            style: const TextStyle(color: Colors.transparent, fontSize: 16),
            decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
          ),
        ),
      ),
      _item(
        step,
        4,
        _row(signUpLeft, 499, 22),
        _ends(
          RollText(
            _refused ? 'That code is not right. Try again.' : 'Didn’t get it?',
            style: words(13, _refused ? alarm : muted),
          ),
          _resendIn > 0
              ? Text('Resend in 0:${'$_resendIn'.padLeft(2, '0')}', style: words(13, faint, FontWeight.w500))
              : LinkWords('Resend code', key: const ValueKey('resend'), size: 13, onTap: _resend),
        ),
      ),
      _item(
        step,
        5,
        const Rect.fromLTWH(signUpLeft, 532, columnWidth, 51),
        MainButton('Verify email', key: const ValueKey('verify'), phase: _phaseOf(step), onTap: _verify),
      ),
      _item(step, 6, _row(signUpLeft, 607, 28), _middle('Wrong address?', 'Change email', 'change-email', _changeEmail)),
    ];
  }

  void _resend() {
    if (_phase != Phase.idle) return;
    _run++;
    _message.value = 0;
    _sendCode();
    _focus['code']!.requestFocus();
  }

  static const _boxWidth = 53.5;
  static const _boxGap = (columnWidth - codeLength * _boxWidth) / (codeLength - 1);

  Widget _codeBox(int i) {
    final text = _code.text;
    final digit = i < text.length ? text[i] : null;
    final current = i == text.length.clamp(0, codeLength - 1) && _focus['code']!.hasFocus && !_verified;
    final green = _verified ? Curves.easeOut.transform(span(_accept.value, i * 0.13, i * 0.13 + 0.2)) : 0.0;
    final pop = _verified
        ? span(_accept.value, i * 0.13, i * 0.13 + 0.16) - span(_accept.value, i * 0.13 + 0.16, i * 0.13 + 0.34)
        : 0.0;
    final border = _refused
        ? alarm
        : current
        ? violet
        : line;
    return Transform.scale(
      scale: 1 + 0.09 * pop,
      child: AnimatedContainer(
        duration: paced(context, 110),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Color.lerp(digit != null || current ? Colors.white : const Color(0x8CFAF9FD), const Color(0xFFE2F4E6), green),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Color.lerp(border, const Color(0xFF49A85D), green)!,
            width: mix(current ? 1.8 : 1.1, 1.8, green),
          ),
          boxShadow: [BoxShadow(color: violet.withValues(alpha: current ? 0.16 : 0), spreadRadius: 3.4)],
        ),
        child: digit != null
            ? ClipRect(
                child: Ease(
                  key: ValueKey(digit),
                  milliseconds: 130,
                  curve: Curves.easeOutCubic,
                  builder: (t, child) => Opacity(
                    opacity: t,
                    child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
                  ),
                  child: Text(digit, style: words(25, Color.lerp(ink, leafInk, green)!, FontWeight.w700)),
                ),
              )
            : current
            ? const _Caret()
            : null,
      ),
    );
  }

  List<Widget> _photoForm() {
    const step = _Step.photo;
    final over = _overSlot;
    final sending = _upload == _Upload.sending;
    final own = _picture?.framing != null;
    final sent = uploaded(_sending.value);
    final (note, tone) = over
        ? ('Drop to upload', violet)
        : switch (_upload) {
            _Upload.none => ('Drag it here, or browse · JPG or PNG', faint),
            _Upload.sending => ('Uploading… ${sent.toStringAsFixed(1)} of 1.0 MB', muted),
            _Upload.done => (own ? 'Uploaded · looking great' : 'Avatar picked · looking great', leafInk),
          };
    final title = _upload != _Upload.done ? 'Upload a photo' : (own ? 'Your photo' : 'Your avatar');
    // Changing numbers should not roll on every step.
    final noteStyle = words(13.2, tone);
    return [
      _item(
        step,
        0,
        Rect.fromCircle(center: _slot, radius: _slotSize / 2 + 16),
        _circle(over, sent),
        key: const ValueKey('slot'),
      ),
      _item(step, 1, const Rect.fromLTWH(239, 362, 244, 22), RollText(title, style: words(15, ink, FontWeight.w600))),
      _item(
        step,
        2,
        const Rect.fromLTWH(239, 384, 244, 20),
        sending
            ? Align(
                alignment: Alignment.centerLeft,
                child: Text(note, style: noteStyle),
              )
            : RollText(note, style: noteStyle),
      ),
      _item(
        step,
        3,
        const Rect.fromLTWH(239, 415, 146, 36),
        QuietButton(
          _picture == null ? 'Upload photo' : 'Change photo',
          key: const ValueKey('upload'),
          icon: Icons.add_photo_alternate_outlined,
          size: 13.5,
          onTap: _browse,
        ),
      ),
      _item(
        step,
        4,
        _row(signUpLeft, 494, 20),
        Align(
          alignment: Alignment.centerLeft,
          child: Text('OR PICK AN AVATAR', style: words(11, faint, FontWeight.w600).copyWith(letterSpacing: 1.1)),
        ),
      ),
      for (final (i, person) in avatars.indexed)
        _item(
          step,
          4 + i ~/ 2,
          Rect.fromCircle(center: Offset(133.5 + i * 64.9, 536), radius: 28),
          Semantics(
            label: 'Avatar ${i + 1}',
            selected: _picture?.avatar == i,
            child: Pressable(
              key: ValueKey('avatar-$i'),
              onTap: () => _pick(i),
              builder: (lit) => AnimatedContainer(
                duration: paced(context, 130),
                padding: EdgeInsets.all(lit || _picture?.avatar == i ? 2.4 : 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _picture?.avatar == i ? violet : violet.withValues(alpha: lit ? 0.4 : 0), width: 2),
                ),
                child: RepaintBoundary(
                  child: CustomPaint(size: const Size.square(50), painter: PersonPainter(person)),
                ),
              ),
            ),
          ),
        ),
      _item(
        step,
        6,
        const Rect.fromLTWH(signUpLeft, 585, columnWidth, 51),
        MainButton('Create account', key: const ValueKey('create'), phase: _phaseOf(step), onTap: _create),
      ),
    ];
  }

  Widget _circle(bool over, double sent) {
    final landed = _picture != null && !(_editing && _flight.value < 1);
    final sending = _upload == _Upload.sending;
    final ring = _ring.value;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (ring < 1)
          Transform.scale(
            scale: 1.06 + 0.3 * Curves.easeOut.transform(ring),
            child: Opacity(
              opacity: 1 - ring,
              child: const SizedBox.square(
                dimension: _slotSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(BorderSide(color: Color(0xFFA99BFA), width: 2)),
                  ),
                ),
              ),
            ),
          ),
        Ease(
          value: over ? 1 : 0,
          milliseconds: 160,
          builder: (t, _) => Container(
            width: _slotSize + 12 * t,
            height: _slotSize + 12 * t,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(const Color(0x00F0EDFF), const Color(0xFFF0EDFF), t),
              border: Border.all(color: violet.withValues(alpha: t), width: 2),
              boxShadow: [
                BoxShadow(
                  color: violet.withValues(alpha: 0.18 * t),
                  spreadRadius: 6 * t,
                ),
              ],
            ),
          ),
        ),
        Semantics(
          label: _picture == null ? 'Add photo' : 'Change photo',
          child: Pressable(
            key: const ValueKey('circle'),
            onTap: _browse,
            builder: (lit) => SizedBox.square(
              dimension: _slotSize,
              child: landed
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Ease(
                          key: ValueKey(_picture!.avatar),
                          from: _picture!.avatar == null ? 1 : 0.7,
                          curve: Curves.easeOutBack,
                          milliseconds: 240,
                          builder: (t, child) => Transform.scale(scale: t, child: child),
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Color(0x331B1440), blurRadius: 14, offset: Offset(0, 6))],
                            ),
                            child: RoundPicture(_picture!, photo: _photo, size: _slotSize),
                          ),
                        ),
                        if (sending)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(
                                0xFF17101E,
                              ).withValues(alpha: 0.55 * span(_sending.value, 0, 0.06) * (1 - span(_sending.value, 0.94, 1))),
                            ),
                            child: Center(
                              child: Text('${(sent * 100).round()}%', style: words(20, Colors.white, FontWeight.w700)),
                            ),
                          ),
                      ],
                    )
                  : CustomPaint(
                      painter: DashedCirclePainter(over ? const Color(0x00000000) : (lit ? violet : const Color(0xFFCBC8D8))),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_camera_outlined, size: 23, color: over ? violet : const Color(0xFF8B8899)),
                          const SizedBox(height: 5),
                          Text('Add photo', style: words(12.5, over ? violet : const Color(0xFF8B8899), FontWeight.w500)),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        if (landed && _upload == _Upload.done)
          Positioned(
            left: 16 + 85,
            top: 16 + 77,
            child: Ease(
              milliseconds: 240,
              curve: Curves.easeOutBack,
              builder: (t, child) => Transform.scale(scale: t, child: child),
              child: Container(
                padding: const EdgeInsets.all(2.4),
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                child: const TickBadge(size: 22),
              ),
            ),
          ),
      ],
    );
  }

  /// The photo file, which can be picked up and dropped on the circle.
  Widget _fileOnDesk() {
    const size = Size(134, 104);
    final gone = _file == _File.flying ? span(_slide.value, 0.35, 1) : 0.0;
    final held = _file == _File.held;
    final place = _fileNow;
    return Positioned(
      left: place.dx - size.width / 2,
      top: place.dy - 38,
      width: size.width,
      height: size.height,
      child: Opacity(
        opacity: 1 - gone,
        child: Semantics(
          label: 'Photo file $photoName. Drag it onto the circle.',
          child: MouseRegion(
            cursor: held ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
            child: GestureDetector(
              key: const ValueKey('file'),
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => _grab(),
              onPanUpdate: (details) => _drag(details.delta),
              onPanEnd: (_) => _letGo(),
              onPanCancel: () {
                if (_file == _File.held) _letGo();
              },
              child: Transform.scale(
                scale: 1 - 0.45 * gone,
                child: Ease(
                  value: held ? 0.4 : 1,
                  from: 1,
                  milliseconds: 160,
                  builder: (t, child) => Transform.rotate(angle: 0.13 * t, child: child),
                  child: Column(
                    children: [
                      Container(
                        width: 132,
                        height: 76,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: const [BoxShadow(color: Color(0x3D1B1440), blurRadius: 18, offset: Offset(0, 8))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: RawImage(image: _photo, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.fromLTRB(8, 2, 8, 3),
                        decoration: BoxDecoration(color: const Color(0xFF3B6CF0), borderRadius: BorderRadius.circular(5)),
                        child: Text(photoName, maxLines: 1, softWrap: false, style: words(11.5, Colors.white, FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Above the page.

  Widget _editor(double shown) => Positioned(
    key: const ValueKey('editor'),
    left: _editorPlace.dx,
    top: _editorPlace.dy + 12 * (1 - Curves.easeOut.transform(shown)),
    width: PhotoEditor.size.width,
    height: PhotoEditor.size.height,
    child: IgnorePointer(
      ignoring: _dialog.status == AnimationStatus.reverse,
      child: Opacity(
        opacity: shown,
        child: Transform.scale(
          scale: 0.96 + 0.04 * Curves.easeOut.transform(shown),
          child: PhotoEditor(
            photo: _photo,
            framing: _framing,
            onChanged: (framing) => setState(() => _framing = framing),
            onCancel: _closeEditor,
            onSave: _saveEditor,
          ),
        ),
      ),
    ),
  );

  Widget _travelling(ProfilePicture picture, Offset place, double size, {double edge = 2.6}) => Positioned(
    left: place.dx - size / 2,
    top: place.dy - size / 2,
    width: size,
    height: size,
    child: IgnorePointer(
      child: Container(
        padding: EdgeInsets.all(edge),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x47130B33), blurRadius: 22, offset: Offset(0, 10))],
        ),
        child: RoundPicture(picture, photo: _photo, size: size - 2 * edge),
      ),
    ),
  );

  /// The saved photo stays when the editor goes, and flies to its place in the form.
  Widget _flyingPhoto() {
    final t = Curves.easeInOutCubic.transform(_flight.value);
    return _travelling(
      _picture!,
      Offset.lerp(_editorPlace + PhotoEditor.hole, _slot, t)!,
      mix(PhotoEditor.holeSize, _slotSize, t),
    );
  }

  Widget _liftedCopy() {
    final t = Curves.easeInOutCubic.transform(_lift.value);
    final size = mix(_slotSize, ProfileCard.faceSize, t) * (1 + 0.12 * (4 * t * (1 - t)));
    return _travelling(_picture!, bow(_slot, const Offset(696, 263) + ProfileCard.face, t, 90), size, edge: 3.4);
  }

  Widget _toast() {
    final t = Curves.easeOutCubic.transform(_message.value);
    return Positioned(
      key: const ValueKey('message'),
      left: 828,
      top: 60 - 44 * (1 - t),
      width: 330,
      height: 60,
      child: IgnorePointer(
        child: Opacity(
          opacity: t,
          child: CodeMessage(code: widget.code),
        ),
      ),
    );
  }

  // The panel.

  List<Widget> _panel(Rect panel, double open) {
    final side = _side.value * Sides.end;
    final time = _entrance.value * Entrance.end;
    return [
      Positioned.fromRect(
        rect: panel,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: GlowPainter(
                    side: Curves.easeInOut.transform(span(side, 0.1, 0.8)),
                    open: Curves.easeInOut.transform(span(open, 0, 0.75)),
                    dawn: Entrance.glow(time),
                  ),
                ),
              ),
              if (Sides.words(side) > 0) ..._logInWords(Sides.words(side), time),
              ExcludeSemantics(child: _pictures(panel, side, open, time)),
              if (side > 0.4) ..._preview(panel, side, open),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _pictures(Rect panel, double side, double open, double time) {
    Widget card(Post post, Pose pose, int order, [double shown = 1]) {
      final risen = Entrance.picture(order, time);
      final scale = pose.width / PostCard.size.width;
      return Positioned(
        left: panel.width / 2 + pose.place.dx - PostCard.size.width / 2,
        top: pose.place.dy - panel.top - PostCard.size.height / 2 + 24 * (1 - risen),
        child: Opacity(
          opacity: risen * shown,
          child: Transform.rotate(
            angle: pose.angle,
            child: Transform.scale(scale: scale, child: PostCard(post)),
          ),
        ),
      );
    }

    final mug = 1 - span(side, 0.35, 0.72);
    return SizedBox.fromSize(
      size: panel.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          card(Post.lake, lakeRoute.at(side, open), 0),
          card(Post.ribbons, ribbonRoute.at(side, open), 1),
          if (mug > 0) card(Post.mug, mugFan, 4, mug),
          card(Post.villa, villaRoute.at(side, open), 3),
          card(Post.reader, readerRoute.at(side, open), 2),
        ],
      ),
    );
  }

  List<Widget> _logInWords(double shown, double time) {
    Widget put(int order, double left, double middle, Widget child, [double height = 40]) {
      final risen = Entrance.row(order, time);
      return Positioned(
        left: left - 14,
        top: middle - 54 - height / 2 + 14 * (1 - risen),
        height: height,
        child: Opacity(
          opacity: shown * risen,
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      );
    }

    final headline = words(33, Colors.white, FontWeight.w700);
    return [
      put(
        1,
        42,
        96.8,
        const GlassChip('Featured this week', sign: Icon(Icons.auto_awesome_outlined, size: 14, color: Colors.white)),
        30.5,
      ),
      put(2, 54, 532, Text('Where creators share', style: headline), 44),
      put(3, 54, 571, Text('their best work.', style: headline), 44),
      for (final (i, post) in Post.values.indexed)
        put(
          4,
          51.5 + i * 20.6,
          620,
          Container(
            padding: const EdgeInsets.all(1.8),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
            child: ExcludeSemantics(
              child: CustomPaint(size: const Size.square(29.4), painter: PersonPainter(authors[post]!)),
            ),
          ),
        ),
      put(4, 178, 620, Text('Join 2.4M creators', style: words(14.5, Colors.white, FontWeight.w500))),
      put(5, 54, 655, const SizedBox(width: 482, height: 1, child: ColoredBox(color: Color(0x47FFFFFF))), 1),
      for (final (x, number, label) in const [
        (54.0, '2.4M', 'creators'),
        (127.0, '18M', 'posts shared'),
        (227.0, '140', 'countries'),
      ]) ...[
        put(6, x, 685, Text(number, style: words(18, Colors.white, FontWeight.w700)), 26),
        put(6, x, 708, Text(label, style: words(13, const Color(0xD9FFFFFF))), 22),
      ],
    ];
  }

  List<Widget> _preview(Rect panel, double side, double open) {
    final shown = Sides.profile(side);
    final grow = Opening.grow(open);
    final before = shown * (1 - span(open, 0, 0.3));
    final centre = panel.width / 2;
    final title = Opening.title(open), subtitle = Opening.subtitle(open);
    Widget across(double middle, double shown, Widget child, [double height = 40]) => Positioned(
      left: 0,
      right: 0,
      top: middle - panel.top - height / 2 + 12 * (1 - shown),
      height: height,
      child: IgnorePointer(
        child: Opacity(
          opacity: shown,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
          ),
        ),
      ),
    );

    final scale = mix(1, 1.08, grow);
    final first = _name.text.trim().split(RegExp(r'\s+')).first;
    return [
      if (before > 0) ...[
        across(
          96.8,
          before,
          GlassChip(
            'Live preview',
            sign: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF6BE59A)),
            ),
          ),
          30.5,
        ),
        across(615, before, Text('Your profile builds as you type.', style: words(13.8, const Color(0xE6FFFFFF)))),
      ],
      if (title > 0)
        across(
          168,
          title,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Welcome to Moonweave, $first', style: words(36, Colors.white, FontWeight.w700)),
              const SizedBox(width: 12),
              const CustomPaint(size: Size.square(36), painter: PopperPainter()),
            ],
          ),
          52,
        ),
      if (subtitle > 0)
        across(
          207,
          subtitle,
          Text('Your account is ready · moonweave.example/@${_handle.text}', style: words(15, const Color(0xE6FFFFFF))),
        ),
      Positioned(
        key: const ValueKey('profile'),
        left: centre - ProfileCard.width / 2,
        top: 263 - panel.top + 26 * (1 - shown),
        child: IgnorePointer(
          ignoring: open < Opening.settled,
          child: Opacity(
            opacity: shown,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: ProfileCard(
                name: _name.text,
                handle: _handle.text,
                email: _email.text.trim(),
                handleFree: _handleChecked,
                emailVerified: _verified,
                picture: _shown,
                photo: _photo,
                flash: 1 - _flash.value,
                open: open,
                today: DateTime.now(),
                onStudio: _startOver,
                onEdit: _editProfile,
              ),
            ),
          ),
        ),
      ),
      if (open > Opening.burst && open < Opening.burst + Flake.life)
        Positioned(
          left: centre,
          top: 306 - panel.top,
          child: IgnorePointer(child: CustomPaint(painter: ConfettiPainter(open - Opening.burst))),
        ),
    ];
  }
}

/// The blinking line in the empty box of the code.
class _Caret extends StatefulWidget {
  const _Caret();

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> {
  var _on = true;
  late final _blink = Timer.periodic(const Duration(milliseconds: 530), (_) => setState(() => _on = !_on));

  @override
  void initState() {
    super.initState();
    _blink;
  }

  @override
  void dispose() {
    _blink.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(width: 1.7, height: 23, child: _on ? const ColoredBox(color: violet) : null);
}

class _AddressBar extends StatelessWidget {
  const _AddressBar();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFFF4F3F8),
        border: Border(bottom: BorderSide(color: Color(0xFFE5E3EC))),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 18,
            child: Row(
              children: [
                for (final color in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)])
                  Container(
                    width: 11.5,
                    height: 11.5,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                  ),
              ],
            ),
          ),
          Container(
            width: 414,
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE9E7F0)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline, size: 12, color: faint),
                      const SizedBox(width: 5),
                      Text('moonweave.example/join', style: words(12.5, muted)),
                    ],
                  ),
                ),
                const Icon(Icons.refresh, size: 14, color: faint),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
