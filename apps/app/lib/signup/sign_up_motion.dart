import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../login/slingshot_motion.dart' show span;

/// Everything is placed in the pixels of a browser window that lies on a slightly larger desk.
const deskSize = Size(1254, 893);
const windowSize = Size(1180, 768);
const barHeight = 40.0;

const columnWidth = 374.0;
const logInLeft = 698.5;
const signUpLeft = 109.0;

/// Slow to leave, quick in the middle, long to settle.
const glide = Cubic(0.7, 0, 0.32, 1);

double mix(double a, double b, double t) => lerpDouble(a, b, t)!;

/// Changing sides, in seconds since the press. The panel stretches across the form it covers.
abstract final class Sides {
  static const end = 1.0;

  static Rect panel(double t) => Rect.fromLTRB(
    mix(14, 604, glide.transform(span(t, 0.08, 0.83))),
    54,
    mix(576, 1166, glide.transform(span(t, 0, 0.75))),
    754,
  );

  /// The words on the first panel.
  static double words(double t) => 1 - span(t, 0.29, 0.43);

  /// The profile card on the second panel.
  static double profile(double t) => Curves.easeOut.transform(span(t, 0.46, 0.72));

  /// Row [i] of the sign-up form.
  static double row(int i, double t) => Curves.easeOut.transform(span(t, 0.36 + 0.04 * i, 0.58 + 0.04 * i));
}

/// The first look at the page, in seconds.
abstract final class Entrance {
  static const end = 0.85;

  static double row(int i, double t) => Curves.easeOut.transform(span(t, 0.05 + 0.045 * i, 0.29 + 0.045 * i));

  static double picture(int i, double t) => Curves.easeOut.transform(span(t, 0.08 + 0.06 * i, 0.4 + 0.06 * i));

  static double glow(double t) => 1 - span(t, 0, 0.5);
}

/// From one step of the form to the next, in seconds: the old rows leave to the left, the new ones follow.
abstract final class Turn {
  static const end = 0.62;

  static double leaving(double t) => Curves.easeIn.transform(span(t, 0.08, 0.28));

  static double row(int i, double t) => Curves.easeOut.transform(span(t, 0.2 + 0.035 * i, 0.4 + 0.035 * i));
}

/// The end, in seconds: the panel fills the window, then the confetti.
abstract final class Opening {
  static const settled = 0.85;
  static const burst = 0.97;
  static const end = 2.6;

  static Rect panel(double t) => Rect.fromLTRB(mix(604, 14, glide.transform(span(t, 0, 0.75))), 54, 1166, 754);

  static double pictures(double t) => Curves.easeInOutCubic.transform(span(t, 0.1, 0.68));

  /// The profile card grows a little and gets room for two buttons.
  static double grow(double t) => Curves.easeInOutCubic.transform(span(t, 0.05, 0.6));
  static double buttons(double t) => Curves.easeOut.transform(span(t, 0.5, 0.72));

  static double title(double t) => Curves.easeOut.transform(span(t, 0.55, 0.78));
  static double subtitle(double t) => Curves.easeOut.transform(span(t, 0.62, 0.85));

  static double badge(double t) => Curves.easeOutBack.transform(span(t, burst, burst + 0.2));
  static double shine(double t) => span(t, 1.18, 1.6);
}

/// Where the camera looks: the place of the window on the desk and its size.
enum Shot {
  whole(Offset(36, 61), 1),
  form(Offset(-22.8, -9.6), 1.16),
  editor(Offset(-117, -38.8), 1.256);

  const Shot(this.origin, this.scale);

  final Offset origin;
  final double scale;
}

/// A picture lying on the panel. [place] counts from the middle of the panel's width and the top of the window.
class Pose {
  const Pose(this.place, this.width, this.degrees);

  final Offset place;
  final double width;
  final double degrees;

  double get angle => degrees * math.pi / 180;

  static Pose lerp(Pose a, Pose b, double t) =>
      Pose(Offset.lerp(a.place, b.place, t)!, mix(a.width, b.width, t), mix(a.degrees, b.degrees, t));
}

/// The three places of one picture: fanned out, in the corners, and spread over the whole window.
class Route {
  const Route(this.fan, this.corner, this.spread, this.leaves);

  final Pose fan;
  final Pose corner;
  final Pose spread;

  /// Seconds between the press and the moment this picture sets off.
  final double leaves;

  Pose at(double side, double open) => open > 0
      ? Pose.lerp(corner, spread, Opening.pictures(open))
      : Pose.lerp(fan, corner, Curves.easeInOutCubic.transform(span(side, leaves, leaves + 0.52)));
}

const lakeRoute = Route(
  Pose(Offset(-131, 237.7), 202, -6.6),
  Pose(Offset(-186.3, 180.7), 130, -10),
  Pose(Offset(-428, 250.6), 157, -10.5),
  0.18,
);
const ribbonRoute = Route(
  Pose(Offset(132.9, 210.8), 193, 5.5),
  Pose(Offset(197.3, 170.7), 123, 9),
  Pose(Offset(427.5, 242), 154, 10),
  0.225,
);
const villaRoute = Route(
  Pose(Offset(186.8, 368), 154, 7.7),
  Pose(Offset(-182.5, 662), 120.5, 6.6),
  Pose(Offset(-468, 565.6), 143, 7.5),
  0.31,
);
const readerRoute = Route(
  Pose(Offset(11.3, 332), 212, -2),
  Pose(Offset(185.4, 650), 123.5, -6.8),
  Pose(Offset(466, 565), 142.5, -8),
  0.275,
);
const mugFan = Pose(Offset(-183.7, 380.6), 152, -11);

/// How much of a photo has been sent after the share [t] of the time.
double uploaded(double t) => 1 - math.pow(1 - t.clamp(0.0, 1.0), 2.3).toDouble();

/// A part of the way from [a] to [b] on a bow that rises [height] above the straight line.
Offset bow(Offset a, Offset b, double t, double height) => Offset.lerp(a, b, t)! - Offset(0, height * math.sin(math.pi * t));

/// How a photo sits behind the round window of the editor.
class Framing {
  const Framing({this.zoom = 1, this.shift = Offset.zero});

  static const photo = Size(473.3, 266.2);
  static const radius = 110.4;
  static const maxZoom = 3.0;

  final double zoom;

  /// The middle of the photo, measured from the middle of the round window.
  final Offset shift;

  /// The nearest framing that leaves no empty edge in the round window.
  Framing get inside {
    final scale = zoom.clamp(1.0, maxZoom);
    final x = photo.width / 2 * scale - radius;
    final y = photo.height / 2 * scale - radius;
    return Framing(zoom: scale, shift: Offset(shift.dx.clamp(-x, x), shift.dy.clamp(-y, y)));
  }

  /// Zooms around the middle of the round window.
  Framing zoomedTo(double value) {
    final next = value.clamp(1.0, maxZoom);
    return Framing(zoom: next, shift: shift * (next / zoom)).inside;
  }

  Framing movedBy(Offset delta) => Framing(zoom: zoom, shift: shift + delta).inside;
}

/// One piece of confetti, [t] seconds after the burst.
class Flake {
  Flake(math.Random random)
    : _angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 2.5,
      _speed = 420 + random.nextDouble() * 1050,
      _turn = (random.nextDouble() - 0.5) * 14,
      color = colors[random.nextInt(colors.length)],
      round = random.nextInt(4) == 0,
      size = 5 + random.nextDouble() * 5;

  static const colors = [
    Color(0xFFFFFFFF),
    Color(0xFF6F5BF5),
    Color(0xFFF2845C),
    Color(0xFF6BD98B),
    Color(0xFFF7C948),
    Color(0xFF5EC4F2),
    Color(0xFFEE6CB4),
  ];
  static const life = 1.3;

  final double _angle;
  final double _speed;
  final double _turn;
  final Color color;
  final bool round;
  final double size;

  Offset place(double t) {
    final travelled = _speed * (1 - math.exp(-3.6 * t)) / 3.6;
    return Offset(math.cos(_angle) * travelled, math.sin(_angle) * travelled + 190 * t * t);
  }

  double angle(double t) => _angle + _turn * t;

  double opacity(double t) => 1 - span(t, 0.7, life);
}
