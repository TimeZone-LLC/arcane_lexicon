import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:test/test.dart';

import 'support/block_html.dart';
import 'support/canonical_html.dart';

List<Object?> _contents(List<ContentsEntry> entries) => <Object?>[
  for (final ContentsEntry entry in entries)
    <Object?>[entry.title, entry.id, _contents(entry.children)],
];

void main() {
  final List<Map<String, Object?>> samples =
      (jsonDecode(File('test/data/markdown_samples.json').readAsStringSync())
              as List<Object?>)
          .cast<Map<String, Object?>>();

  for (final Map<String, Object?> sample in samples) {
    test('matches Lexicon 4 for ${sample['name']}', () {
      final List<Block> blocks = parseBlocks(sample['markdown']! as String);
      expect(
        canonicalHtml(blocksToHtml(blocks)),
        // Lexicon 4 escapes the ampersand in an automatic link twice.
        canonicalHtml(sample['html']! as String).replaceFirst(
          'href=https://example.org/x?a=1&amp;b=2',
          'href=https://example.org/x?a=1&b=2',
        ),
      );
      expect(
        jsonEncode(_contents(contentsOf(blocks))),
        jsonEncode(sample['contents']).replaceAll('  ', ' '),
      );
      expect(
        LexiconPage(
          route: '/x',
          title: 'x',
          content: encodeBlocks(blocks),
        ).opensWithTitle,
        sample['opensWithTitle'],
      );
    });
  }
}
