const _patterns = <String>[
  '212222', '222122', '222221', '121223', '121322', '131222', '122213', '122312', '132212', '221213',
  '221312', '231212', '112232', '122132', '122231', '113222', '123122', '123221', '223211', '221132',
  '221231', '213212', '223112', '312131', '311222', '321122', '321221', '312212', '322112', '322211',
  '212123', '212321', '232121', '111323', '131123', '131321', '112313', '132113', '132311', '211313',
  '231113', '231311', '112133', '112331', '132131', '113123', '113321', '133121', '313121', '211331',
  '231131', '213113', '213311', '213131', '311123', '311321', '331121', '312113', '312311', '332111',
  '314111', '221411', '431111', '111224', '111422', '121124', '121421', '141122', '141221', '112214',
  '112412', '122114', '122411', '142112', '142211', '241211', '221114', '413111', '241112', '134111',
  '111242', '121142', '121241', '114212', '124112', '124211', '411212', '421112', '421211', '212141',
  '214121', '412121', '111143', '111341', '131141', '114113', '114311', '411113', '411311', '113141',
  '114131', '311141', '411131', '211412', '211214', '211232', '2331112',
];

const _startB = 104;
const _startC = 105;
const _codeB = 100;
const _codeC = 99;
const _stop = 106;

bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;

List<int> code128Symbols(String text) {
  if (text.isEmpty || text.codeUnits.any((c) => c < 0x20 || c > 0x7E)) {
    throw ArgumentError('Code 128: teks harus ASCII tercetak');
  }
  final units = text.codeUnits;
  int digitRun(int from) {
    var n = 0;
    while (from + n < units.length && _isDigit(units[from + n])) {
      n++;
    }
    return n;
  }

  final data = <int>[];
  var modeC = false;
  var i = 0;
  var start = _startB;
  final startRun = digitRun(0);
  if (startRun >= 4 || (startRun == units.length && startRun >= 2)) {
    start = _startC;
    modeC = true;
  }
  while (i < units.length) {
    final run = digitRun(i);
    if (!modeC && run >= 4) {
      if (run.isOdd) {
        data.add(units[i] - 32);
        i += 1;
      }
      data.add(_codeC);
      modeC = true;
      continue;
    }
    if (modeC) {
      if (run >= 2) {
        data.add(int.parse(text.substring(i, i + 2)));
        i += 2;
        continue;
      }
      data.add(_codeB);
      modeC = false;
      continue;
    }
    data.add(units[i] - 32);
    i += 1;
  }
  var checksum = start;
  for (var index = 0; index < data.length; index++) {
    checksum += data[index] * (index + 1);
  }
  return [start, ...data, checksum % 103, _stop];
}

List<int> code128Widths(String text) {
  final widths = <int>[];
  for (final symbol in code128Symbols(text)) {
    for (final ch in _patterns[symbol].codeUnits) {
      widths.add(ch - 0x30);
    }
  }
  return widths;
}

int code128ModuleCount(String text) => code128Widths(text).fold(0, (a, b) => a + b);
