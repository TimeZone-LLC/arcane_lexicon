import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:test/test.dart';

import 'support/canonical_html.dart';
import 'support/content_folder.dart';
import 'support/same_book.dart';
import 'support/site_view.dart';

/// A site as Lexicon 4 shows it. Some pages are here in full, the others only
/// with their frontmatter, which is enough for navigation.
void main() {
  final Map<String, Object?> samples =
      jsonDecode(File('test/data/site_samples.json').readAsStringSync())
          as Map<String, Object?>;
  final List<Map<String, Object?>> pages = (samples['pages']! as List<Object?>)
      .cast<Map<String, Object?>>();
  late LexiconBook book;

  setUp(() {
    book = compileBook(
      writeContent(
        (samples['files']! as Map<String, Object?>).cast<String, String>(),
      ),
    );
  });

  test('has the pages of Lexicon 4', () {
    expect(
      book.pages.map((LexiconPage page) => page.route),
      unorderedEquals(pages.map((Map<String, Object?> page) => page['route'])),
    );
  });

  test('sends navigation without pages and gets the same site', () {
    expectSameNavigation(LexiconBook(decodeNav(encodeNav(book.nav))), book);
  });

  for (final Map<String, Object?> sample in pages) {
    final String route = sample['route']! as String;
    test('shows $route like Lexicon 4', () {
      final SiteView actual = viewOfBook(book, book.page(route)!);
      final Map<String, Object?> expected =
          sample['view']! as Map<String, Object?>;
      for (final MapEntry<String, Object?> area in expected.entries) {
        expect(actual[area.key], area.value, reason: area.key);
      }
      if (sample['article'] case final String article) {
        expect(actual['article'], canonicalHtml(article).split('\n'));
      }
    });
  }
}
