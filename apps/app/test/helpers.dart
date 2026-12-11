import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/kasir_umkm/app/theme.dart';
import 'package:widgetbook_kiki/kasir_umkm/core/l10n/strings.dart';

const phone = Size(360, 800);
const desktop = Size(1280, 800);
const sizes = {'HP 360x800': phone, 'desktop 1280x800': desktop};

Future<void> loadAssets() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await S.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader('Roboto');
  for (final weight in const ['Regular', 'Medium', 'Bold']) {
    final file = File('$root/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf');
    if (file.existsSync()) loader.addFont(file.readAsBytes().then((b) => ByteData.view(b.buffer)));
  }
  await loader.load();
}

void useSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpScreen(WidgetTester tester, Widget screen, {Size size = phone}) async {
  useSize(tester, size);
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: screen));
  await tester.pumpAndSettle();
}
