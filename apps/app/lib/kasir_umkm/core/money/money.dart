String formatThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatRupiah(int value) => '${value < 0 ? '-' : ''}Rp${formatThousands(value.abs().toString())}';

String formatNumber(int value) => '${value < 0 ? '-' : ''}${formatThousands(value.abs().toString())}';

sealed class MoneyParse {
  const MoneyParse();
}

class MoneyOk extends MoneyParse {
  const MoneyOk(this.value);
  final int? value;
}

class MoneyInvalid extends MoneyParse {
  const MoneyInvalid(this.tooLarge);
  final bool tooLarge;
}

final _moneyRe = RegExp(r'^\d{1,3}(\.\d{3})*$|^\d+$');

MoneyParse parseMoney(String input, {int max = 1000000000}) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return const MoneyOk(null);
  if (!_moneyRe.hasMatch(trimmed)) return const MoneyInvalid(false);
  final digits = trimmed.replaceAll('.', '');
  if (digits.length > 12) return const MoneyInvalid(true);
  final value = int.parse(digits);
  if (value > max) return const MoneyInvalid(true);
  return MoneyOk(value);
}

String formatMoneyInput(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+(?=\d)'), '');
  return digits.isEmpty ? '' : formatThousands(digits);
}

int? parsePercentToBp(String input) {
  final text = input.trim().replaceFirst(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(text)) return null;
  final bp = (double.parse(text) * 100).round();
  return bp >= 0 && bp <= 10000 ? bp : null;
}

String bpToPercentText(int bp) {
  final percent = bp / 100;
  if (bp % 100 == 0) return (bp ~/ 100).toString();
  return percent.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '').replaceFirst('.', ',');
}

List<int> quickCashOptions(int total) {
  final options = <int>[];
  for (final step in const [5000, 50000, 100000]) {
    var rounded = ((total + step - 1) ~/ step) * step;
    if (rounded == total) rounded += step;
    if (!options.contains(rounded)) options.add(rounded);
  }
  return options.take(3).toList();
}
