import 'dart:convert';

import 'package:flutter/services.dart';

class S {
  S._(this._flat);

  final Map<String, String> _flat;

  static S _instance = S._(const {});

  static S get instance => _instance;

  static void install(Map<String, dynamic> nested, [Map<String, dynamic>? extra]) {
    final flat = <String, String>{};
    void walk(String prefix, Object? node) {
      if (node is Map) {
        node.forEach((k, v) => walk(prefix.isEmpty ? '$k' : '$prefix.$k', v));
      } else if (node != null) {
        flat[prefix] = '$node';
      }
    }

    walk('', nested);
    if (extra != null) walk('', extra);
    _instance = S._(flat);
  }

  static Future<void> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final base = await b.loadString('assets/strings_id.json');
    final extra = await b.loadString('assets/strings_extra_id.json');
    install(jsonDecode(base) as Map<String, dynamic>, jsonDecode(extra) as Map<String, dynamic>);
  }

  static bool has(String key) => _instance._flat.containsKey(key);

  static String t(String key, [Map<String, Object?> args = const {}]) {
    var text = _instance._flat[key] ?? key;
    args.forEach((name, value) => text = text.replaceAll('{$name}', '$value'));
    return text;
  }
}
