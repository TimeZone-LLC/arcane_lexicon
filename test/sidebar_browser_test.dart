@TestOn('browser')
library;

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';
import 'support/sample_site.dart';

web.HTMLElement get _sidebar => one('complementary');

List<String> get _links => namesOf(all('link', within: pageNav));

/// The link to the page on screen.
web.HTMLElement get _current => all('link', within: pageNav).singleWhere(
  (web.HTMLElement link) => link.getAttribute('aria-current') == 'page',
);

Future<void> _fold(String title) => press(one('fold', name: title));

String? _kept(String title) =>
    web.window.localStorage.getItem('kb-collapse-$title');

void _keep(String title, String state) =>
    web.window.localStorage.setItem('kb-collapse-$title', state);

Future<void> _follow(String link) async {
  expect(await press(one('link', name: link, within: pageNav)), isFalse);
}

void main() {
  setUp(() {
    windowSize(1300, 700);
    freshVisit('/');
  });

  testClient('a section unfolds and folds', (ClientTester tester) async {
    await showReader(tester, '/');
    expect(_links, <String>[
      'Home',
      'Changes',
      'Guide overview',
      'Set up a hive',
      'Inspect a hive',
      'Größe',
    ]);
    await _fold('Tools');
    expect(_links, containsAll(<String>['Smoker', 'Hive scale']));
    await _fold('Guide');
    expect(_links, <String>['Home', 'Changes']);
    await _fold('Guide');
    expect(_links, contains('Smoker'), reason: 'the inner fold stays open');
  });

  testClient('a fold keeps its state for later visits', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/');
    expect(web.window.localStorage.length, 0);
    await _fold('Reference');
    await until(() => _kept('Reference') == 'open');
    await _fold('Guide');
    await until(() => _kept('Guide') == 'closed');
    await _fold('Reference');
    await until(() => _kept('Reference') == 'closed');
    expect(web.window.localStorage.length, 2);
  });

  testClient('a later visit starts with the kept folds', (
    ClientTester tester,
  ) async {
    _keep('Guide', 'closed');
    _keep('Reference', 'open');
    await showReader(tester, '/');
    await until(() => !_links.contains('Set up a hive'));
    expect(_links, <String>[
      'Home',
      'Changes',
      'Reference overview',
      'Blocks',
      'Raw </script> markup',
      'Terms',
    ]);
    await _fold('Guide');
    expect(_links, contains('Set up a hive'));
    await until(() => _kept('Guide') == 'open');
  });

  testClient('the fold around the current page never starts closed', (
    ClientTester tester,
  ) async {
    _keep('Guide', 'closed');
    _keep('Tools', 'closed');
    await showReader(tester, '/guide/tools/smoker');
    await frames(4);
    expect(_links, containsAll(<String>['Set up a hive', 'Smoker']));
    expect(nameOf(_current), 'Smoker');
    expect(_kept('Tools'), 'closed', reason: 'the reader has not changed it');

    await _follow('Changes');
    await until(() => !_links.contains('Smoker'));
    expect(_links, <String>['Home', 'Changes']);
  });

  testClient('a page in a closed fold opens it', (ClientTester tester) async {
    await showReader(tester, '/guide/tools/scale');
    await _fold('Guide');
    await until(() => _kept('Guide') == 'closed');
    expect(_links, isNot(contains('Set up a hive')));
    await press(
      all(
        'link',
        within: one('navigation', name: 'Previous and next page'),
      ).first,
    );
    expect(title, 'Smoker');
    await until(() => _links.contains('Smoker'));
    expect(nameOf(_current), 'Smoker');
    await until(() => _kept('Guide') == 'open');
  });

  testClient('a fold that a link has opened stays open after it', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/größe');
    expect(_links, isNot(contains('Smoker')));
    await press(
      all(
        'link',
        within: one('navigation', name: 'Previous and next page'),
      ).last,
    );
    expect(title, 'Smoker');
    await until(() => _links.contains('Smoker'));
    await _follow('Changes');
    await frames(4);
    expect(_links, contains('Smoker'));
    expect(_kept('Guide'), 'open');
    expect(_kept('Tools'), 'open');
    expect(_kept('Reference'), isNull);
  });

  testClient('a fold that is open for the first page alone closes after it', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/tools/smoker');
    expect(_links, contains('Smoker'));
    expect(web.window.localStorage.length, 0);
    await _follow('Changes');
    await until(() => !_links.contains('Smoker'));
    expect(_links, contains('Set up a hive'));
  });

  testClient('a reader can close the fold around the current page', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/install');
    await _fold('Guide');
    await frames(4);
    expect(_links, <String>['Home', 'Changes']);
  });

  testClient('the mark follows the page', (ClientTester tester) async {
    await showReader(tester, '/');
    expect(nameOf(_current), 'Home');
    await _follow('Set up a hive');
    expect(title, 'Set up a hive');
    expect(nameOf(_current), 'Set up a hive');
    await goBack();
    expect(nameOf(_current), 'Home');
  });

  testClient('the current link is scrolled into sight', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/plants/$plantCount');
    await until(() => isInSight(_current, frame: _sidebar));
    expect(_sidebar.scrollTop, greaterThan(0));
    expect(web.window.scrollY, 0, reason: 'the page itself stays');

    await press(one('link', name: 'Hive Guide'));
    await until(() => isInSight(_current, frame: _sidebar));
    expect(nameOf(_current), 'Home');
  });

  testClient('a link in sight does not move the sidebar', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/plants/20');
    await until(() => _sidebar.scrollTop > 0);
    final double place = _sidebar.scrollTop;
    await _follow('Plant 21');
    expect(title, 'Plant 21');
    await frames(4);
    expect(_sidebar.scrollTop, place);
  });

  testClient('a link to another app of the site is left to the browser', (
    ClientTester tester,
  ) async {
    final List<String> left = departures();
    await showReader(
      tester,
      '/',
      site: LexiconSite(
        name: 'Hive Guide',
        look: sampleSite().look,
        links: const <SiteLink>[SiteLink('Shop', '/shop')],
      ),
    );
    final web.HTMLElement shop = all('link', name: 'Shop').first;
    expect(await press(shop), isTrue);
    expect(title, 'Keep bees');
    expect(left, isEmpty);
  });
}
