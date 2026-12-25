import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'form_parts.dart';
import 'pictures.dart';
import 'profile_photo.dart';
import 'sign_up_motion.dart';

/// The colours of the panel. The warm glow and the cold one change sides with it.
class GlowPainter extends CustomPainter {
  const GlowPainter({required this.side, required this.open, required this.dawn});

  final double side;
  final double open;

  /// A white glow in the middle while the page comes up.
  final double dawn;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    double place(double first, double second) => mix(mix(first, second, side), 0.5, open);
    final lean = mix(mix(0.34, -0.34, side), 0, open);
    void glow(Offset centre, double radius, Color color) => canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          centre,
          radius,
          [color, color.withValues(alpha: color.a * 0.45), color.withValues(alpha: 0)],
          const [0, 0.45, 1],
        ),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment(-lean, -1),
          end: Alignment(lean, 1),
          colors: const [Color(0xFF7B61FF), Color(0xFFA267F8), Color(0xFFC56CEC), Color(0xFFF778BA)],
          stops: const [0, 0.4, 0.62, 1],
        ).createShader(rect),
    );
    glow(
      Offset(size.width * place(0.86, 0.14), size.height * 0.02),
      size.height * mix(0.46, 0.52, open),
      const Color(0xE6F2B78E),
    );
    glow(
      Offset(size.width * place(0.06, 0.92), size.height * 0.98),
      size.height * mix(0.62, 0.66, open),
      Color.lerp(const Color(0xF25D44E0), const Color(0x405D44E0), open)!,
    );
    if (open > 0) {
      for (final x in const [0.0, 1.0]) {
        glow(
          Offset(size.width * x, size.height * 0.25),
          size.height * 0.6,
          const Color(0xFF7B61FF).withValues(alpha: 0.55 * open),
        );
      }
    }
    if (dawn > 0) glow(size.center(Offset.zero), size.height * 0.6, Colors.white.withValues(alpha: 0.5 * dawn));
  }

  @override
  bool shouldRepaint(GlowPainter old) => old.side != side || old.open != open || old.dawn != dawn;
}

/// A post on a white card, drawn at [size] and scaled to where it is needed.
class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key});

  static const size = Size(215, 233);

  final Post post;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: const Color(0xF7FFFFFF),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x3D25104F), blurRadius: 30, offset: Offset(0, 16))],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 10,
            width: 195,
            height: 134,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(painter: PostPainter(post)),
            ),
          ),
          Positioned(left: 14, top: 155, child: Text(post.title, style: words(14.8, ink, FontWeight.w700))),
          Positioned(
            left: 14,
            top: 181,
            child: Row(
              children: [
                CustomPaint(size: const Size.square(21), painter: PersonPainter(authors[post]!)),
                const SizedBox(width: 7),
                Text(post.author, style: words(11.8, muted)),
              ],
            ),
          ),
          Positioned(
            right: 14,
            top: 183,
            child: Row(
              children: [
                const Icon(Icons.favorite, size: 13, color: Color(0xFFEB4B63)),
                const SizedBox(width: 4),
                Text(post.likes, style: words(11.8, muted, FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Small white words on a see-through pill.
class GlassChip extends StatelessWidget {
  const GlassChip(this.label, {super.key, required this.sign, this.size = 13});

  final String label;
  final Widget sign;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: size * 0.95),
    decoration: BoxDecoration(
      color: const Color(0x38FFFFFF),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: const Color(0x4DFFFFFF)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        sign,
        SizedBox(width: size * 0.5),
        Text(label, style: words(size, Colors.white, FontWeight.w600)),
      ],
    ),
  );
}

/// What the new profile will look like. It is drawn from what has been typed so far.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.name,
    required this.handle,
    required this.email,
    required this.handleFree,
    required this.emailVerified,
    required this.picture,
    required this.photo,
    required this.flash,
    required this.open,
    required this.today,
    required this.onStudio,
    required this.onEdit,
  });

  static const width = 379.0;
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];

  /// The middle of the round picture.
  static const face = Offset(67, 87);
  static const faceSize = 94.0;

  static double height(double grow) => mix(312, 410, grow);

  final String name;
  final String handle;
  final String email;
  final bool handleFree;
  final bool emailVerified;
  final ProfilePicture? picture;
  final ui.Image photo;
  final double flash;

  /// Seconds since the account was made, or 0 before that.
  final double open;
  final DateTime today;
  final VoidCallback onStudio;
  final VoidCallback onEdit;

  String get _initials =>
      name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w.characters.first.toUpperCase()).join();

  Widget _line(double middle, Widget child) => Positioned(
    key: ValueKey(middle),
    left: 25,
    top: middle - 15,
    width: 329,
    height: 30,
    child: Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final buttons = Opening.buttons(open);
    final badge = Opening.badge(open);
    final shine = Opening.shine(open);
    return Container(
      width: width,
      height: height(Opening.grow(open)),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x4025104F), blurRadius: 44, offset: Offset(0, 22))],
      ),
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 87,
            child: RepaintBoundary(child: CustomPaint(painter: _CoverPainter())),
          ),
          Positioned(
            right: 15,
            top: 15,
            height: 25,
            child: AnimatedSwitcher(
              duration: paced(context, 160),
              child: GlassChip(
                open > 0 ? 'New creator' : 'Preview',
                key: ValueKey(open > 0),
                size: 11.5,
                sign: const Icon(Icons.auto_awesome_outlined, size: 12, color: Colors.white),
              ),
            ),
          ),
          Positioned(
            left: face.dx - faceSize / 2,
            top: face.dy - faceSize / 2,
            width: faceSize,
            height: faceSize,
            child: _face(),
          ),
          if (badge > 0)
            Positioned(
              left: face.dx + 37 - 12,
              top: face.dy + 32.4 - 12,
              child: Transform.scale(
                scale: badge,
                child: const CustomPaint(size: Size.square(24), painter: SealPainter()),
              ),
            ),
          _line(
            153,
            Waiting(
              filled: name.isNotEmpty,
              width: 168,
              thickness: 15,
              child: RisingLetters(name, style: words(20.5, ink, FontWeight.w700)),
            ),
          ),
          _line(
            180,
            Waiting(
              filled: handle.isNotEmpty,
              width: 108,
              thickness: 11,
              child: Row(
                children: [
                  if (handle.isNotEmpty) RisingLetters('@$handle', style: words(14, const Color(0xFF3E3B4D), FontWeight.w500)),
                  if (handle.isNotEmpty && handleFree)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Ease(
                        milliseconds: 220,
                        curve: Curves.easeOutBack,
                        builder: (t, child) => Transform.scale(scale: t, child: child),
                        child: Semantics(label: 'Username is free', child: const TickBadge(size: 14)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _line(
            208,
            Waiting(
              filled: email.isNotEmpty,
              width: 187,
              thickness: 10,
              child: email.isEmpty
                  ? const SizedBox()
                  : Row(
                      children: [
                        AnimatedSwitcher(
                          duration: paced(context, 180),
                          transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                          child: emailVerified
                              ? const TickBadge(key: ValueKey('verified'), size: 14)
                              : const Icon(Icons.lock_outline, key: ValueKey('private'), size: 14, color: faint),
                        ),
                        const SizedBox(width: 6),
                        RisingLetters(email, style: words(13, muted)),
                        Text(
                          emailVerified ? ' · verified' : ' · only you',
                          style: emailVerified ? words(13, leafInk, FontWeight.w600) : words(13, faint),
                        ),
                      ],
                    ),
            ),
          ),
          const Positioned(left: 25, right: 25, top: 233, height: 1, child: ColoredBox(color: Color(0xFFECEAF1))),
          for (final (x, label) in const [(25.0, 'Posts'), (135.0, 'Followers'), (245.0, 'Following')]) ...[
            Positioned(
              left: x,
              top: 250,
              child: Text('0', style: words(17, ink, FontWeight.w700)),
            ),
            Positioned(
              left: x,
              top: 274,
              child: Text(label, style: words(12.5, muted)),
            ),
          ],
          if (buttons > 0) ...[
            _late(
              buttons,
              24,
              306,
              221,
              39,
              MainButton('Go to your studio', key: const ValueKey('studio'), radius: 12, size: 13.5, onTap: onStudio),
            ),
            _late(
              buttons,
              254,
              306,
              100,
              39,
              QuietButton('Edit profile', key: const ValueKey('edit-profile'), size: 12.5, onTap: onEdit),
            ),
            _late(
              buttons,
              25,
              357,
              329,
              34,
              Text(
                'Joined ${_months[today.month - 1]} ${today.year} · profile live at\nmoonweave.example/@$handle',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: words(11.5, faint).copyWith(height: 1.42),
              ),
            ),
          ],
          if (shine > 0 && shine < 1)
            Positioned(
              left: mix(-260, width + 60, shine),
              top: 0,
              bottom: 0,
              width: 200,
              child: IgnorePointer(
                child: Transform(
                  transform: Matrix4.skewX(-0.3),
                  alignment: Alignment.center,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0x00FFFFFF), Color(0x8CFFFFFF), Color(0x00FFFFFF)]),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _late(double shown, double left, double top, double width, double height, Widget child) => Positioned(
    left: left,
    top: top + 8 * (1 - shown),
    width: width,
    height: height,
    child: IgnorePointer(
      ignoring: shown < 1,
      child: Opacity(opacity: shown, child: child),
    ),
  );

  Widget _face() => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      boxShadow: [BoxShadow(color: Color(0x2E1B1440), blurRadius: 12, offset: Offset(0, 5))],
    ),
    child: Padding(
      padding: const EdgeInsets.all(3.6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF6F5FA)),
            child: CustomPaint(
              painter: DashedCirclePainter(Color(0xFFD9D6E4)),
              child: Icon(Icons.photo_camera_outlined, size: 23, color: faint),
            ),
          ),
          Ease(
            value: _initials.isEmpty ? 0 : 1,
            milliseconds: 200,
            builder: (t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment(-0.5, -1),
                  end: Alignment(0.6, 1),
                  colors: [Color(0xFF7A5CF0), Color(0xFFA860DC), Color(0xFFE968B0)],
                ),
              ),
              child: Center(
                child: ExcludeSemantics(child: Text(_initials, style: words(28, Colors.white, FontWeight.w700))),
              ),
            ),
          ),
          if (picture != null) ...[
            RoundPicture(picture!, photo: photo, size: faceSize - 7.2),
            if (flash > 0)
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.85 * flash),
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

/// The coloured strip on top of the profile, with rows of dots.
class _CoverPainter extends CustomPainter {
  const _CoverPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1, -0.6),
          end: Alignment(1, 0.8),
          colors: [Color(0xFF705DF6), Color(0xFFA66CDC), Color(0xFFEA78B4), Color(0xFFF0B089)],
          stops: [0, 0.34, 0.72, 1],
        ).createShader(rect),
    );
    for (var x = 7.0; x < size.width; x += 14) {
      for (var y = 7.0; y < size.height; y += 14) {
        final strength = math.sin(math.pi * (x / size.width).clamp(0.0, 1.0));
        canvas.drawCircle(Offset(x, y), 0.95, Paint()..color = Colors.white.withValues(alpha: 0.42 * strength));
      }
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) => false;
}

/// The message with the code, on top of the panel.
class CodeMessage extends StatelessWidget {
  const CodeMessage({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(13, 0, 15, 0),
      decoration: BoxDecoration(
        color: const Color(0xEBFBFAFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x80FFFFFF)),
        boxShadow: const [BoxShadow(color: Color(0x3325104F), blurRadius: 26, offset: Offset(0, 12))],
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF0E0C16)),
            alignment: Alignment.center,
            child: const MoonweaveMark(size: 21, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Moonweave', style: words(13.5, ink, FontWeight.w700))),
                    Text('now', style: words(11.5, faint)),
                  ],
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    text: 'Your verification code is ',
                    children: [
                      TextSpan(text: '${code.substring(0, 3)} ${code.substring(3)}', style: words(13.2, ink, FontWeight.w700)),
                    ],
                  ),
                  style: words(13.2, const Color(0xFF55526A)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Confetti from the middle of its box.
class ConfettiPainter extends CustomPainter {
  ConfettiPainter(this.t);

  static final _flakes = () {
    final random = math.Random(7);
    return [for (var i = 0; i < 64; i++) Flake(random)];
  }();

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final flake in _flakes) {
      final opacity = flake.opacity(t);
      if (opacity <= 0) continue;
      final place = size.center(flake.place(t));
      canvas
        ..save()
        ..translate(place.dx, place.dy)
        ..rotate(flake.angle(t));
      final brush = Paint()..color = flake.color.withValues(alpha: opacity);
      if (flake.round) {
        canvas.drawCircle(Offset.zero, flake.size * 0.45, brush);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: flake.size, height: flake.size * 1.35),
            const Radius.circular(1.5),
          ),
          brush,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.t != t;
}
