import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_ui/arcane_ui.dart' show SizedBox;
import 'package:test/test.dart';

import 'support/sample_site.dart';

void main() {
  test('an address gives back its route', () {
    for (final String basePath in <String>['', '/docs']) {
      final LexiconSite site = sampleSite(basePath: basePath);
      for (final LexiconPage page in sampleBook().pages) {
        for (final String address in <String>[
          site.addressOf(page.route),
          site.addressOf(page.route, 'größe & more'),
          '${site.addressOf(page.route)}/',
        ]) {
          expect(site.routeOf(Uri.parse(address)), page.route, reason: address);
        }
      }
    }
  });

  test('an address outside of the folder has no route', () {
    final LexiconSite site = sampleSite(basePath: '/docs');
    for (final String address in <String>['/', '/guide', '/docsify/guide']) {
      expect(site.routeOf(Uri.parse(address)), isNull, reason: address);
    }
  });

  test('an address that is no text has no route', () {
    expect(sampleSite().routeOf(Uri.parse('/guide/%FF')), isNull);
  });

  test('the name of a place is safe in an address', () {
    expect(sampleSite().addressOf('/guide', 'a b#c'), '/guide#a%20b%23c');
  });

  test('a link keeps the name of its place', () {
    final LexiconBook book = sampleBook();
    final ReaderScope scope = ReaderScope(
      site: sampleSite(basePath: '/docs'),
      library: BookLibrary(book),
      page: book.pages.first,
      child: const SizedBox(),
    );
    expect(
      <String>[
        for (final String place in <String>['', '#one', '#größe', '#%FF'])
          scope.linkTo('/guide/install$place'),
      ],
      <String>[
        '/docs/guide/install',
        '/docs/guide/install#one',
        '/docs/guide/install#gr%C3%B6%C3%9Fe',
        '/docs/guide/install#%FF',
      ],
    );
  });
}
