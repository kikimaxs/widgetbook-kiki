import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';

import 'code_field.dart' show codeLength;
import 'slingshot_motion.dart' show span;

/// Positions are in the 290 x 368 card, with y measured from the middle of the field. Times are in seconds.
const cardSize = Size(290, 368);
const fieldLeft = 22.0;
const fieldRight = 268.0;
const fieldMiddle = 231.5;
const fieldHeight = 42.4;
const boxWidth = 34.8;
const boxGap = (fieldRight - fieldLeft - codeLength * boxWidth) / (codeLength - 1);
const boxRadius = 10.0;
const dotRadius = 3.8;

double boxCentre(int i) => fieldLeft + boxWidth / 2 + i * (boxWidth + boxGap);

/// The password dots spread out to six places, and the field shrinks to a thread that swells into a box around each.
abstract final class Swell {
  /// The words on the card change from the password step to the code step.
  static const words = 0.14;

  /// The dots have reached their places.
  static const placed = 0.44;

  /// Every box stands on its own.
  static const ready = _firstCut + _cutStep * (codeLength - 2) + _tipTime;
  static const end = 1.8;

  static const _firstCut = 0.77;
  static const _cutStep = 0.105;
  static const _tipTime = 0.05;
  static const _thin = 1.9;

  /// Centre and stretch of every dot. A long password piles up on the six places, a short one splits.
  static List<(double, double)> dots(double t, int count, double Function(int) at) {
    final total = math.max(count, codeLength);
    return [
      for (var k = 0; k < total; k++)
        if ((k * (codeLength - 1) / (total - 1)).round() case final place)
          if (at(k * count ~/ total) case final from) _dot(t, from, place),
    ];
  }

  static (double, double) _dot(double t, double from, int place) {
    final start = 0.12 + 0.028 * place;
    final p = Curves.easeOut.transform(span(t, start, start + 0.17));
    final to = boxCentre(place);
    return (from + (to - from) * p, 1 + 0.45 * math.sin(math.pi * p) * math.min(1, (to - from).abs() / 20));
  }

  /// Half the height of the field on its way to becoming a thread.
  static double thread(double t) =>
      _thin + (fieldHeight / 2 - _thin) * (1 - Curves.easeInOut.transform(span(t, 0.39, 0.61)));

  static double _inset(double t) =>
      5.5 *
      Curves.easeInOut.transform(span(t, 0.4, 0.49)) *
      (1 - Curves.easeInOut.transform(span(t, 0.49, 0.65)));

  static double _right(double t) =>
      lerpDouble(fieldRight, boxCentre(codeLength - 1) + 3.4, Curves.easeInOut.transform(span(t, 0.4, 0.55)))!;

  static double _starts(int i) => i == 0 ? 0.445 : 0.43 + 0.077 * i;

  /// Size of box [i]: it grows past its height, then settles.
  static Size box(int i, double t) {
    final since = t - _starts(i);
    final width =
        i == 0 ? boxWidth - 2 * _inset(t) : boxWidth * lerpDouble(0.2, 1, Curves.easeOut.transform(span(since, 0, 0.2)))!;
    final height = since < 0.17
        ? 1.19 * Curves.easeOutSine.transform(span(since, 0, 0.17))
        : lerpDouble(1.19, 1, Curves.easeInOut.transform(span(since, 0.17, 0.32)))!;
    return Size(width, fieldHeight * height);
  }

  static double cut(int i) => _firstCut + _cutStep * i;

  /// Strength of the light in the gap after box [i], right when it comes loose from the next one.
  static double flash(int i, double t) => span(t, cut(i) - 0.01, cut(i) + 0.045) * (1 - span(t, cut(i) + 0.06, cut(i) + 0.25));

  /// Whether box [i] is large enough to hold a digit.
  static bool holds(int i, double t) => t >= _starts(i) + 0.13;

  /// Outline of the field at [t]: one shape at first, six boxes at the end.
  static List<Path> outline(double t) {
    final thread = Swell.thread(t);
    final right = _right(t);
    final swollen = [
      for (var i = 0; i < codeLength; i++)
        if (box(i, t) case final size when size.height / 2 > thread + 0.3) _Box(boxCentre(i), size),
    ];
    final radius = math.min(thread, boxRadius);
    if (swollen.isEmpty) {
      return [
        Path()..addRRect(RRect.fromLTRBR(fieldLeft + _inset(t), -thread, right, thread, Radius.circular(radius))),
      ];
    }

    final paths = <Path>[];
    var piece = _Outline(swollen.first.left);
    for (var i = 0; i < swollen.length; i++) {
      final box = swollen[i];
      if (i == 0) piece.arcs.add(box.corner(0, left: true));
      if (i == codeLength - 1) {
        piece.arcs.add(box.corner(0));
        paths.add(piece.close(box.right));
      } else if (i == swollen.length - 1) {
        final fillet = box.widest(thread, (x) => x <= right - radius);
        piece.arcs
          ..addAll(box.leave(thread, fillet))
          ..add((Offset(right - radius, radius - thread), radius, -math.pi / 2, math.pi / 2));
        paths.add(piece.close(right));
      } else {
        final next = swollen[i + 1];
        if (t < cut(i)) {
          final neck = thread * (1 - span(t, cut(i) - 0.04, cut(i)));
          final fillet = box.widest(neck, (x) => true, next);
          piece.arcs
            ..addAll(box.leave(neck, fillet))
            ..addAll(next.enter(neck, fillet));
        } else {
          final tip = boxGap / 2 * (1 - Curves.easeOut.transform(span(t, cut(i), cut(i) + _tipTime)));
          piece.arcs.addAll(box.leave(0, tip));
          paths.add(piece.close(box.right + tip));
          piece = _Outline(next.left - tip)..arcs.addAll(next.enter(0, tip));
        }
      }
    }
    return paths;
  }
}

typedef _Arc = (Offset centre, double radius, double start, double sweep);

/// One rounded box on the thread. Only its upper half is described, the lower half is a mirror image.
class _Box {
  _Box(this.centre, this.size) : radius = math.min(boxRadius, math.min(size.width, size.height) / 2);

  final double centre;
  final Size size;
  final double radius;

  double get left => centre - size.width / 2;
  double get right => centre + size.width / 2;
  double get _cornerTop => size.height / 2 - radius;

  /// Where a hollow of radius [fillet], resting on a neck of half height [neck], touches this box.
  (double reach, double angle) _touch(double neck, double fillet) {
    final up = math.max(0.0, neck + fillet - _cornerTop);
    final along = math.sqrt(math.max(0, math.pow(radius + fillet, 2) - up * up));
    return (size.width / 2 - radius + along, math.atan2(up, along));
  }

  _Arc corner(double angle, {bool left = false}) => left
      ? (Offset(this.left + radius, -_cornerTop), radius, math.pi + angle, math.pi / 2 - angle)
      : (Offset(right - radius, -_cornerTop), radius, -math.pi / 2, math.pi / 2 - angle);

  List<_Arc> leave(double neck, double fillet) {
    final (reach, angle) = _touch(neck, fillet);
    return [
      corner(angle),
      (Offset(centre + reach, -neck - fillet), fillet, math.pi - angle, angle - math.pi / 2),
    ];
  }

  List<_Arc> enter(double neck, double fillet) {
    final (reach, angle) = _touch(neck, fillet);
    return [
      (Offset(centre - reach, -neck - fillet), fillet, math.pi / 2, angle - math.pi / 2),
      corner(angle, left: true),
    ];
  }

  /// The roundest hollow that still fits, up to 7.
  double widest(double neck, bool Function(double x) fits, [_Box? next]) {
    var low = 0.0, high = 7.0;
    for (var i = 0; i < 12; i++) {
      final middle = (low + high) / 2;
      final end = centre + _touch(neck, middle).$1;
      if (fits(end) && (next == null || end <= next.centre - next._touch(neck, middle).$1)) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return low;
  }
}

class _Outline {
  _Outline(this.from);

  final double from;
  final arcs = <_Arc>[];

  Path close(double to) {
    final path = Path()..moveTo(from, 0);
    void add(Offset centre, double radius, double start, double sweep) {
      if (radius < 0.01) {
        path.lineTo(centre.dx, centre.dy);
      } else {
        path.arcTo(Rect.fromCircle(center: centre, radius: radius), start, sweep, false);
      }
    }

    for (final (centre, radius, start, sweep) in arcs) {
      add(centre, radius, start, sweep);
    }
    path.lineTo(to, 0);
    for (final (centre, radius, start, sweep) in arcs.reversed) {
      add(Offset(centre.dx, -centre.dy), radius, -start - sweep, sweep);
    }
    return path..close();
  }
}

/// The accepted code: the boxes shrink back to dots, the dots gather into a tick, and a line joins them.
abstract final class Collapse {
  static const _joins = 0.69;
  static const end = 1.38;

  static const _middle = (fieldLeft + fieldRight) / 2;
  static const _from = Offset(_middle - 21.5, 1);
  static const _corner = Offset(_middle - 7.5, 14.6);
  static const _to = Offset(_middle + 22, -14.6);

  static final tick = Path()
    ..moveTo(_from.dx, _from.dy)
    ..lineTo(_corner.dx, _corner.dy)
    ..lineTo(_to.dx, _to.dy);

  static double green(double t) => span(t, 0, 0.06);

  static double _since(int i, double t) => t - 0.07 - 0.033 * i;

  static Size box(int i, double t) =>
      Size.lerp(const Size(boxWidth, fieldHeight), const Size.square(6.6), Curves.easeInOut.transform(span(_since(i, t), 0, 0.17)))!;

  /// From an empty ring to a filled dot.
  static double solid(int i, double t) => span(_since(i, t), 0.14, 0.21);

  static Offset dot(int i, double t) {
    final place = i <= 2 ? Offset.lerp(_from, _corner, i / 2)! : Offset.lerp(_corner, _to, (i - 2) / 3)!;
    return Offset.lerp(Offset(boxCentre(i), 0), place, Curves.easeInOut.transform(span(t, 0.42, 0.64)))!;
  }

  /// How much of the tick is drawn.
  static double joined(double t) => Curves.easeInOut.transform(span(t, _joins, _joins + 0.15));
}
