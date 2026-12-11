import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/barcode/code128.dart';
import '../data/receipt.dart';

class ReceiptView extends StatelessWidget {
  const ReceiptView({super.key, required this.data});
  final ReceiptData data;

  @override
  Widget build(BuildContext context) {
    final blocks = buildReceiptBlocks(data, ReceiptLabels());
    const style = TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.25, color: Colors.black);
    return Semantics(
      label: receiptAsText(blocks),
      container: true,
      child: ExcludeSemantics(
        child: Center(
          child: Container(
            width: 32 * 7.9 + 24,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Tok.borderSubtle), borderRadius: BorderRadius.circular(Tok.radiusMd)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final b in blocks)
                switch (b) {
                  TextBlock(:final lines) => Text(lines.join('\n'), style: style, softWrap: false),
                  BarcodeBlock(:final value, :final caption) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const SizedBox(height: 4),
                      SizedBox(height: 44, width: double.infinity, child: CustomPaint(painter: _BarcodePainter(value))),
                      Text(caption, style: style, softWrap: false),
                      const SizedBox(height: 4),
                    ]),
                },
            ]),
          ),
        ),
      ),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  _BarcodePainter(this.value);
  final String value;

  @override
  void paint(Canvas canvas, Size size) {
    final widths = code128Widths(value);
    final modules = widths.fold<int>(0, (a, b) => a + b);
    const quiet = 10;
    final unit = size.width / (modules + 2 * quiet);
    final paint = Paint()..color = Colors.black;
    var x = quiet * unit;
    var black = true;
    for (final w in widths) {
      if (black) canvas.drawRect(Rect.fromLTWH(x, 0, w * unit, size.height), paint);
      x += w * unit;
      black = !black;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.value != value;
}
