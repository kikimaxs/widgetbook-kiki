import 'package:flutter/material.dart';

import 'glass.dart';

class CartStepper extends StatefulWidget {
  const CartStepper({super.key, this.price = 24});

  final int price;

  @override
  State<CartStepper> createState() => _CartStepperState();
}

class _CartStepperState extends State<CartStepper> with TickerProviderStateMixin, Finishing {
  late final _open = controllerOf(this, 300);
  late final _pop = controllerOf(this, 700);
  int _count = 0;

  @override
  void dispose() {
    _open.dispose();
    _pop.dispose();
    super.dispose();
  }

  void _add() {
    setState(() => _count++);
    if (_count == 1) _open.forward();
    _pop.forward(from: 0);
  }

  void _remove() {
    if (_count > 1) setState(() => _count--);
  }

  void _reset() {
    finish.reset();
    _open.reset();
    _pop.reset();
    setState(() => _count = 0);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_open, _pop, finish]),
        builder: (context, _) {
          const amber = Color(0xFF8A4F1A);
          const gold = Color(0xFFE8C468);
          final open = Curves.easeOutCubic.transform(_open.value);
          final f = finishFrame;
          final width = finishing ? lerp(280, 174, f.shrink) : lerp(258, 280, open);
          final pill = pillRect(width);
          final content = 1 - f.fade;
          final (from, to) = f.sweep(pill);
          final plus = Offset(pill.right - 34, pillCenter.dy);
          final rising = _pop.isAnimating ? _pop.value : 0.0;

          return GlassStage(
            glass: Glass(pill: pill, color: amber, fillFrom: from, fillTo: to),
            children: [
              if (content > 0 && _count == 0) ...[
                at(Offset(pill.left + 34, pillCenter.dy), glassIcon(Icons.shopping_bag_outlined)),
                at(pillCenter + const Offset(4, 0), glassText('Add to bag · \$${widget.price}', 15.5, Colors.white)),
                at(
                  Offset(pill.right - 24, pillCenter.dy),
                  const Icon(Icons.radio_button_checked_rounded, size: 18, color: Color(0xFF6A6C78)),
                ),
              ],
              if (content > 0 && _count > 0) ...[
                for (final dx in [-71.0, 71.0])
                  at(
                    pillCenter + Offset(dx, 0),
                    Container(width: 1, height: 34, color: Colors.white.withValues(alpha: 0.08 * content)),
                  ),
                at(Offset(pill.left + 34, pillCenter.dy), glassIcon(Icons.remove_rounded, opacity: content)),
                at(pillCenter, glassText('$_count · \$${_count * widget.price}', 15.5, Colors.white, opacity: content)),
                at(
                  plus,
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold.withValues(alpha: 0.35 * content)),
                      boxShadow: [BoxShadow(color: gold.withValues(alpha: 0.25 * (1 - _pop.value) * content), blurRadius: 14)],
                    ),
                    child: glassIcon(Icons.add_rounded, size: 18, color: const Color(0xFFFFF1CC), opacity: content),
                  ),
                ),
              ],
              if (rising > 0)
                at(
                  plus - Offset(0, 46 + 18 * rising),
                  glassText('+1', 13, gold, opacity: 1 - span(rising, 0.5, 1), weight: FontWeight.w600),
                ),
              if (finishing) ...f.result('$_count in bag', gold, width),
              if (finish.isCompleted)
                hotArea('cart', pill, _reset)
              else if (_count == 0)
                hotArea('cart', pill, _add)
              else if (!finishing) ...[
                hotArea('minus', Rect.fromLTRB(pill.left, pill.top, pillCenter.dx - 71, pill.bottom), _remove),
                hotArea('confirm', Rect.fromCenter(center: pillCenter, width: 142, height: pillHeight), finish.forward),
                hotArea('plus', Rect.fromLTRB(pillCenter.dx + 71, pill.top, pill.right, pill.bottom), _add),
              ],
            ],
          );
        },
      );
}
