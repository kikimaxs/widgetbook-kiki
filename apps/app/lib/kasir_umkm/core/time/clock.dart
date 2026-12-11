const defaultTimezone = 'Asia/Jakarta';
const _offsetHours = {'Asia/Jakarta': 7, 'Asia/Makassar': 8, 'Asia/Jayapura': 9};
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

DateTime toZone(DateTime instant, String timezone) =>
    instant.toUtc().add(Duration(hours: _offsetHours[timezone] ?? 7));

String _two(int n) => n.toString().padLeft(2, '0');

String businessDateOf(DateTime instant, [String timezone = defaultTimezone]) {
  final z = toZone(instant, timezone);
  return '${z.year}-${_two(z.month)}-${_two(z.day)}';
}

String yymmddOf(DateTime instant, [String timezone = defaultTimezone]) {
  final z = toZone(instant, timezone);
  return '${_two(z.year % 100)}${_two(z.month)}${_two(z.day)}';
}

String formatTime(DateTime instant, [String timezone = defaultTimezone]) {
  final z = toZone(instant, timezone);
  return '${_two(z.hour)}:${_two(z.minute)}';
}

String formatDateTime(DateTime instant, [String timezone = defaultTimezone]) {
  final z = toZone(instant, timezone);
  return '${_two(z.day)}/${_two(z.month)}/${z.year} ${_two(z.hour)}:${_two(z.minute)}';
}

String formatBusinessDate(String date) {
  final p = date.split('-');
  if (p.length != 3) return date;
  final y = int.tryParse(p[0]), m = int.tryParse(p[1]), d = int.tryParse(p[2]);
  if (y == null || m == null || d == null || m < 1 || m > 12) return date;
  return '$d ${_months[m - 1]} $y';
}

String addDays(String date, int days) {
  final p = date.split('-').map(int.parse).toList();
  final d = DateTime.utc(p[0], p[1], p[2] + days);
  return '${d.year}-${_two(d.month)}-${_two(d.day)}';
}

int diffDays(String a, String b) {
  DateTime parse(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]);
  }

  return parse(b).difference(parse(a)).inDays;
}
