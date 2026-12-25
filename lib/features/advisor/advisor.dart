import 'dart:convert';

import 'package:flutter/services.dart';

enum AdvisorPose {
  selam('selam'),
  gozKirp('goz_kirp'),
  mutlu('mutlu'),
  zipla('zipla'),
  vurYukari('vur_yukari'),
  vurAsagi('vur_asagi'),
  uzgun('uzgun');

  const AdvisorPose(this.file);
  final String file;
}

/// Danışman yalnız veridir: `assets/danisman/danismanlar.json`.
class Advisor {
  Advisor._(this.id, this.ready, this.folder, this._names, this._lines);

  factory Advisor.fromJson(Map<String, dynamic> json) => Advisor._(
    json['id'] as String,
    json['status'] == 'hazir',
    json['folder'] as String,
    (json['name'] as Map).cast<String, String>(),
    (json['lines'] as Map? ?? const {}).map(
      (lang, lines) => MapEntry(lang as String, (lines as Map).cast<String, Object>()),
    ),
  );

  static List<Advisor> parseList(String source) => [
    for (final item in jsonDecode(source) as List) Advisor.fromJson(item as Map<String, dynamic>),
  ];

  static Future<List<Advisor>> load(AssetBundle bundle) async =>
      parseList(await bundle.loadString('assets/danisman/danismanlar.json'));

  final String id;
  final bool ready;
  final String folder;
  final Map<String, String> _names;
  final Map<String, Map<String, Object>> _lines;

  String poseAsset(AdvisorPose pose) => '$folder/${pose.file}.png';

  String name(String lang) => _names[lang] ?? _names['en']!;

  Object? _raw(String key, String lang) => (_lines[lang] ?? _lines['en'])?[key];

  String line(String key, String lang, {String category = '', String amount = ''}) =>
      (_raw(key, lang) as String? ?? '')
          .replaceAll('{category}', category)
          .replaceAll('{amount}', amount);

  List<String> tapLines(String lang) => (_raw('tap', lang) as List? ?? const []).cast<String>();
}
