import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Writes [files] to a content directory that the test run removes again.
Directory writeContent(Map<String, String> files) {
  final Directory folder = Directory.systemTemp.createTempSync('lexicon_');
  addTearDown(() => folder.deleteSync(recursive: true));
  for (final MapEntry<String, String> entry in files.entries) {
    File(p.join(folder.path, entry.key))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(entry.value);
  }
  return folder;
}
