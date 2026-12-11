final _receiptRe = RegExp(r'^T[0-9]{14}$');
final _printableRe = RegExp(r'^[\x20-\x7E]+$');

bool isReceiptNumber(String value) => _receiptRe.hasMatch(value);

String? normalizeProductBarcode(String raw) {
  final value = raw.trim();
  if (value.isEmpty || value.length > 48) return null;
  if (!_printableRe.hasMatch(value)) return null;
  if (_receiptRe.hasMatch(value)) return null;
  return RegExp(r'^[0-9]{12}$').hasMatch(value) ? '0$value' : value;
}

String? buildReceiptNumber(String deviceCode, String yymmdd, int sequence) {
  if (!RegExp(r'^[0-9]{3}$').hasMatch(deviceCode) || !RegExp(r'^[0-9]{6}$').hasMatch(yymmdd)) return null;
  if (sequence < 1 || sequence > 99999) return null;
  return 'T$deviceCode$yymmdd${sequence.toString().padLeft(5, '0')}';
}

String? parseReceiptInput(String typed) {
  final cleaned = typed.replaceAll(RegExp(r'[-\s]'), '').toUpperCase();
  return _receiptRe.hasMatch(cleaned) ? cleaned : null;
}

String formatReceiptNumber(String number) =>
    _receiptRe.hasMatch(number) ? '${number.substring(0, 4)}-${number.substring(4, 10)}-${number.substring(10)}' : number;
