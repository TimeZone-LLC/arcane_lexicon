import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:test/test.dart';

/// Spans as written by highlight.js: the text, then its scopes from the
/// outside in.
List<List<String>> _written(List<CodeSpan> spans) => <List<String>>[
  for (final CodeSpan span in spans)
    <String>[
      span.text,
      for (final TokenKind kind in span.kinds)
        kind.className.replaceFirst('hljs-', ''),
    ],
];

void main() {
  final List<Map<String, Object?>> snippets =
      (jsonDecode(File('test/data/highlight_samples.json').readAsStringSync())
              as List<Object?>)
          .cast<Map<String, Object?>>();

  for (final (int index, Map<String, Object?> snippet) in snippets.indexed) {
    test(
      'matches highlight.js for $index ${snippet['source']} (${snippet['language']})',
      () {
        final String code = snippet['code']! as String;
        final List<CodeSpan> spans = highlightCode(
          code,
          language: snippet['language'] as String?,
        );
        expect(_written(spans), snippet['spans']);
        expect(spans.map((CodeSpan span) => span.text).join(), code);
      },
    );
  }

  test('finds each language by the names of highlight.js', () {
    const Map<String, List<String>> names = <String, List<String>>{
      'a { color: red }': <String>['css'],
      'const a = () => 1;': <String>['javascript', 'js', 'jsx', 'mjs', 'cjs'],
      'type A = string;': <String>['typescript', 'ts', 'tsx', 'mts', 'cts'],
    };
    for (final MapEntry<String, List<String>> entry in names.entries) {
      final List<List<String>> spans = _written(
        highlightCode(entry.key, language: entry.value.first),
      );
      expect(spans, hasLength(greaterThan(1)));
      for (final String name in entry.value) {
        expect(
          _written(highlightCode(entry.key, language: name)),
          spans,
          reason: name,
        );
      }
    }
  });

  // highlight.js drops the line break after an attribute selector that never
  // ends, so there is no sample of it.
  test('an open attribute selector keeps its text', () {
    const String code = '.a[b="c"\n\n{ color: red }\n';
    final List<CodeSpan> spans = highlightCode(code, language: 'css');
    expect(spans.map((CodeSpan span) => span.text).join(), code);
  });
}
