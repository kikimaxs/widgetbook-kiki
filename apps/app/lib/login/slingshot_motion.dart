import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';

/// All positions are in the 360 x 640 screen, all times in seconds.
const lineLeft = 52.0;
const lineRight = 308.0;
const lineRest = 354.6;
const lineWidth = lineRight - lineLeft;

/// Height of a character above the line while typing, and once it has dropped onto the line.
const typedLift = 16.6;
const seatedLift = 5.0;

const minLength = 15;

enum Strength { empty, weak, common, strong }

const _famous = {'password', 'qwerty', 'qwertyuiop', 'letmein', 'iloveyou', 'welcome', 'football', 'dragon', 'monkey'};
final _wordThenDigits = RegExp(r'^[a-z]{1,12}\d[^a-z\s]*$');
final _onlyDigits = RegExp(r'^\d{4,}$');

(Strength, String) judge(String password) {
  if (password.isEmpty) return (Strength.empty, '$minLength+ characters, like 3 words.');
  final lower = password.toLowerCase();
  final distinct = lower.split('').toSet().length;
  final long = password.trim().length >= minLength;
  if (_famous.contains(lower) ||
      _wordThenDigits.hasMatch(lower) ||
      _onlyDigits.hasMatch(lower) ||
      (password.length >= 4 && distinct < 3) ||
      (long && distinct < 5)) {
    return (Strength.common, 'Common pattern. Length beats symbols.');
  }
  if (long) return (Strength.strong, 'Strong. Long beats clever.');
  final words = math.max(1, ((minLength - password.length) / 5).ceil());
  return (Strength.weak, 'Weak. Add $words more ${words == 1 ? 'word' : 'words'}.');
}

/// How far the line hangs while typing: a weak password is heavy, a strong one weighs nothing.
double restingSag(Strength strength, int length) => switch (strength) {
      Strength.empty || Strength.strong => 0,
      Strength.common => 13.6,
      Strength.weak => ((minLength - length) * 1.6).clamp(1.6, 8.3),
    };

double span(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);

double _mix(double a, double b, double t) => a + (b - a) * t;

/// The bottom edge of the password field. [vee] turns the soft curve into a pulled slingshot.
class SlingLine {
  const SlingLine(this.sag, [this.vee = 0]);

  final double sag;
  final double vee;

  double yAt(double x) {
    const e = 0.008;
    final u = ((x - lineLeft) / lineWidth * 2 - 1).clamp(-1.0, 1.0);
    final curve = 1 - u * u;
    final pulled = (math.sqrt(1 + e) - math.sqrt(u * u + e)) / (math.sqrt(1 + e) - math.sqrt(e));
    return lineRest + sag * _mix(curve, pulled, vee);
  }
}

/// A weak password: the line is pulled down, let go, and the characters fly off the screen.
class Throw {
  const Throw({required this.from, required this.startSag});

  /// Horizontal centre of each character when the button was pressed.
  final List<double> from;
  final double startSag;

  static const release = 0.55;
  static const _launch = release + 0.05;
  static const ready = release + 0.47;
  static const end = 2.4;

  static const _pull = 47.0;
  static const _gravity = 1750.0;
  static const _floor = 632.0;

  SlingLine line(double t) {
    if (t < release) {
      return SlingLine(
        _mix(startSag, _pull, Curves.easeOutCubic.transform(span(t, 0, 0.38))),
        Curves.easeInOut.transform(span(t, 0.08, 0.3)),
      );
    }
    final since = t - release;
    if (since > 0.55) return const SlingLine(0);
    return SlingLine(_pull * math.exp(-since / 0.094) * math.cos(since * math.pi * 20), 1 - span(since, 0, 0.04));
  }

  /// Half the width of the opening in the top border that lets the characters out.
  static double gap(double t) => t < release
      ? 0
      : Curves.easeOut.transform(span(t, release, release + 0.09)) *
          (1 - Curves.easeInOut.transform(span(t, release + 0.25, ready)));

  double _side(int i) => from.length < 2 ? 0 : i / (from.length - 1) * 2 - 1;

  double _gathered(int i) => 167 + _side(i) * math.min(37, (from.length - 1) * 3.6);

  Offset _onLine(int i, double t) {
    final slide = math.pow(span(t, 0.08, release), 1.5).toDouble();
    final x = _mix(from[i], _gathered(i), slide);
    return Offset(x, line(t).yAt(x) - seatedLift);
  }

  /// Position and opacity of character [i].
  (Offset, double) dot(int i, double t) {
    if (t < _launch) {
      final seat = _onLine(i, t);
      if (t >= release) return (seat, 1);
      final falling = SlingLine(startSag).yAt(from[i]) - typedLift + 1700 * t * t;
      return (Offset(seat.dx, math.min(seat.dy, falling)), 1);
    }
    final k = _side(i);
    final start = _onLine(i, _launch);
    final since = t - _launch;
    final up = 905 - 185 * k * k;
    final landing = (up + math.sqrt(up * up + 2 * _gravity * (_floor - start.dy))) / _gravity;
    final x = _betweenWalls(start.dx + k * 165 * since);
    if (since < landing) return (Offset(x, start.dy - up * since + _gravity * since * since / 2), 1);
    final after = since - landing;
    final rebound = (_gravity * landing - up) * 0.4;
    final y = _floor - rebound * after + _gravity * after * after / 2;
    return (Offset(x, math.min(y, _floor)), 1 - span(after, 0.05, 0.35));
  }

  static double _betweenWalls(double x) {
    const left = 8.0, width = 344.0;
    final u = (x - left) % (width * 2);
    return left + (u > width ? width * 2 - u : u);
  }
}

/// A strong password: the line curls into a ring, the characters become a tick, and the ring opens the app.
abstract final class Curl {
  static const created = 0.38;
  static const _start = 0.47;
  static const closed = 0.92;
  static const opens = 1.70;
  static const end = 2.08;
  static const centre = Offset(180, 280);
  static const _ring = 53.0;

  static SlingLine line(double t) => SlingLine(6 * math.sin(math.pi * span(t, created, _start)));

  static double formOpacity(double t) => 1 - span(t, 0.41, 0.6);

  static (Offset, double, double) _arc(double t) {
    final e = Curves.easeInOutQuad.transform(span(t, _start, closed));
    final angle = _mix(0.02, math.pi * 2, e);
    final radius = _mix(lineWidth, _ring * math.pi * 2, e) / angle;
    final bottom = _mix(lineRest, centre.dy + _ring, Curves.easeOut.transform(span(t, _start, 0.62)));
    return (Offset(centre.dx, bottom - radius), radius, angle);
  }

  /// A point on the line, [along] going from 0 at the left end to 1 at the right end.
  static Offset point(double t, double along, [double inset = 0]) {
    if (t < _start) {
      final x = lineLeft + lineWidth * along;
      return Offset(x, line(t).yAt(x) - inset);
    }
    final (middle, radius, angle) = _arc(t);
    final turn = (along - 0.5) * angle;
    return middle + Offset(math.sin(turn), math.cos(turn)) * (radius - inset);
  }

  static double radius(double t) =>
      _ring -
      3 * Curves.easeInOut.transform(span(t, 1.55, opens)) +
      450 * Curves.easeInOutQuad.transform(span(t, opens, opens + 0.36));

  static final tick = Path()
    ..moveTo(centre.dx - 22, centre.dy + 2)
    ..lineTo(centre.dx - 6, centre.dy + 17)
    ..lineTo(centre.dx + 22, centre.dy - 17);

  /// Characters ride the curling line, then gather into the tick.
  static Offset dot(double t, double x, double order) {
    final fall = typedLift - 1700 * math.pow(math.max(0, t - created), 2);
    final along = (x - lineLeft) / lineWidth;
    final riding = point(t, along, math.max(seatedLift, fall));
    final gather = Curves.easeInOut.transform(span(t, 0.86, 1.09));
    if (gather == 0) return riding;
    final metric = tick.computeMetrics().first;
    return Offset.lerp(riding, metric.getTangentForOffset(metric.length * order)!.position, gather)!;
  }
}
