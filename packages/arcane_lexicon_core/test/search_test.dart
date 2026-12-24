import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:test/test.dart';

void main() {
  final Map<String, Object?> samples =
      jsonDecode(File('test/data/search_samples.json').readAsStringSync())
          as Map<String, Object?>;
  final List<SearchEntry> index = <SearchEntry>[
    for (final Map<String, Object?> entry
        in (samples['index']! as List<Object?>).cast<Map<String, Object?>>())
      SearchEntry(
        title: entry['title']! as String,
        route: entry['path']! as String,
        category: entry['category']! as String,
        description: entry['description'] as String?,
        excerpt: entry['excerpt'] as String?,
      ),
  ];

  for (final Map<String, Object?> sample
      in (samples['queries']! as List<Object?>).cast<Map<String, Object?>>()) {
    final String query = sample['query']! as String;
    test('finds what Lexicon 4 finds for "$query"', () {
      expect(
        searchEntries(index, query).map((SearchEntry entry) => entry.route),
        sample['results'],
      );
    });
  }

  test('gives fewer results on request', () {
    expect(searchEntries(index, 'server', limit: 3), hasLength(3));
  });
}
