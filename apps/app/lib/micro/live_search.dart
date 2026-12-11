import 'package:flutter/material.dart';

import 'glass.dart';

class LiveSearch extends StatefulWidget {
  const LiveSearch({super.key});

  @override
  State<LiveSearch> createState() => _LiveSearchState();
}

class _LiveSearchState extends State<LiveSearch> with TickerProviderStateMixin, Finishing {
  static const _items = [
    'Liquid glass',
    'Liquid glass button',
    'Liquid glass toggle',
    'Frosted card',
    'Smoked panel',
  ];

  final _text = TextEditingController();
  final _focus = FocusNode();
  late final _open = controllerOf(this, 350);
  late final _lift = controllerOf(this, 500);

  int get _matches {
    final query = _text.text.trim().toLowerCase();
    return query.isEmpty ? 0 : _items.where((item) => item.toLowerCase().contains(query)).length;
  }

  String get _count => switch (_matches) { 0 => 'No matches', 1 => '1 match', final n => '$n matches' };

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _open.dispose();
    _lift.dispose();
    super.dispose();
  }

  void _tap() {
    if (finish.isCompleted) {
      finish.reset();
      _text.clear();
      _lift.reset();
      _open.reset();
      setState(() {});
    } else if (!finishing) {
      _open.forward();
    }
  }

  void _changed(String value) {
    value.trim().isEmpty ? _lift.reverse() : _lift.forward();
    setState(() {});
  }

  void _submit() {
    if (_matches == 0) {
      _focus.requestFocus();
    } else if (!finishing) {
      _focus.unfocus();
      finish.forward();
    }
  }

  void _clear() {
    if (_text.text.isEmpty) {
      _focus.unfocus();
      _open.reverse();
    } else {
      _text.clear();
      _changed('');
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_open, _lift, finish]),
        builder: (context, _) {
          const teal = Color(0xFF276260);
          const mint = Color(0xFF5FD3C4);
          final open = Curves.easeInOutCubic.transform(_open.value);
          final lift = Curves.easeInOutCubic.transform(_lift.value);
          final f = finishFrame;
          final width = finishing ? lerp(300, 158, f.shrink) : lerp(80, 300, open);
          final pill = pillRect(width);
          final content = 1 - f.fade;
          final (from, to) = f.sweep(pill);
          final chipCenter = pillCenter + Offset(65 * lift, -80 * lift);
          final icon = Offset(lerp(pillCenter.dx, pill.left + 31, open), pillCenter.dy);
          final editing = open == 1 && !finishing;

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [
                if (lift > 0 && !finishing)
                  Rect.fromCenter(center: chipCenter, width: lerp(80, 122, lift), height: lerp(28, 40, lift)),
              ],
              raised: true,
              smooth: 0.5 + 34 * span(lift, 0, 0.2),
              glow: lift > 0 && lift < 1 ? 1 - (2 * lift - 1).abs() : 0,
              color: teal,
              fillFrom: from,
              fillTo: to,
            ),
            children: [
              if (content > 0) at(icon, glassIcon(Icons.search_rounded, size: 22, opacity: content)),
              if (lift > 0.4 && content > 0 && _text.text.trim().isNotEmpty)
                at(
                  chipCenter,
                  Opacity(
                    opacity: span(lift, 0.4, 0.8) * content,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircleAvatar(radius: 3.5, backgroundColor: mint),
                        const SizedBox(width: 8),
                        glassText(_count, 13.5, const Color(0xFFE8E9EF)),
                      ],
                    ),
                  ),
                ),
              if (finishing) ...f.result('$_matches found', mint, width),
              if (editing) ...[
                Positioned(
                  key: slot('search-field'),
                  left: pill.left + 62,
                  right: stageSize.width - pill.right + 52,
                  top: pill.top,
                  height: pill.height,
                  child: Center(
                    child: Material(
                      type: MaterialType.transparency,
                      child: TextField(
                        controller: _text,
                        focusNode: _focus,
                        autofocus: true,
                        onChanged: _changed,
                        onSubmitted: (_) => _submit(),
                        textInputAction: TextInputAction.search,
                        cursorColor: mint,
                        style: const TextStyle(fontSize: 15.5, color: Colors.white),
                        decoration: InputDecoration.collapsed(
                          hintText: 'Search',
                          hintStyle: TextStyle(fontSize: 15.5, color: Colors.white.withValues(alpha: 0.4)),
                        ),
                      ),
                    ),
                  ),
                ),
                at(
                  Offset(pill.right - 30, pillCenter.dy),
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    child: glassIcon(Icons.close_rounded, size: 13, opacity: 0.7),
                  ),
                ),
                hotArea('search-clear', Rect.fromCircle(center: Offset(pill.right - 30, pillCenter.dy), radius: 18), _clear),
              ] else
                hotArea('search', pill, _tap),
            ],
          );
        },
      );
}
