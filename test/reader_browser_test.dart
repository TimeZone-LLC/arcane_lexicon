@TestOn('browser')
library;

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';

String get _path => Uri.decodeComponent(web.window.location.pathname);

Future<bool> _follow(String link) =>
    press(one('link', name: link, within: pageNav));

void main() {
  setUp(() {
    windowSize(1300, 700);
    freshVisit('/');
  });

  testClient('a link shows its page from the top', (ClientTester tester) async {
    final List<String> left = departures();
    final List<String> told = <String>[];
    await showReader(
      tester,
      '/guide/inspect',
      onPage: (LexiconPage page) => told.add(page.route),
    );
    expect(told, isEmpty);
    web.window.scrollTo(web.ScrollToOptions(top: 900, behavior: 'instant'));
    expect(await _follow('Set up a hive'), isFalse);
    expect(title, 'Set up a hive');
    expect(_path, '/guide/install');
    expect(web.window.scrollY, 0);
    expect(focused, all('heading', within: one('main')).first);
    expect(told, <String>['/guide/install']);
    expect(left, isEmpty);
  });

  testClient('the links around the text show their pages too', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/install');
    web.HTMLElement around(String name) => one('navigation', name: name);
    await press(all('link', within: around('Previous and next page')).last);
    expect(title, 'Inspect a hive');
    await press(one('link', name: 'Guide', within: around('Breadcrumb')));
    expect(title, 'Guide');
    await press(one('link', name: 'the box'));
    await until(() => title == 'Set up a hive');
    expect(web.window.location.hash, '#the-stand');
    expect(focused.textContent, 'The stand');
    await press(one('link', name: 'Home', within: around('Breadcrumb')));
    expect(title, 'Keep bees');
  });

  testClient('a step back returns to the place on the page', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    web.window.scrollTo(web.ScrollToOptions(top: 900, behavior: 'instant'));
    await frames();
    await _follow('Set up a hive');
    await goBack();
    expect(title, 'Inspect a hive');
    await until(() => web.window.scrollY == 900);
  });

  testClient('a page can have letters beyond ASCII in its address', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    expect(await _follow('Größe'), isFalse);
    expect(title, 'Größe');
    expect(_path, '/guide/größe');
  });

  testClient('the first link leads past the navigation', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    expect(nameOf(all('link').first), 'Skip to content');
    await press(all('link').first);
    expect(focused, one('main'));
    expect(title, 'Inspect a hive');
  });

  testClient('the page on screen stays until the next one is there', (
    ClientTester tester,
  ) async {
    final SlowLibrary library = SlowLibrary();
    await showReader(tester, '/guide/inspect', library: library);
    expect(await _follow('Set up a hive'), isFalse);
    expect(title, 'Inspect a hive');
    expect(_path, '/guide/inspect');
    library.answer('/guide/install');
    await until(() => title == 'Set up a hive');
    expect(_path, '/guide/install');
  });

  testClient('of two pages that take a while the last one counts', (
    ClientTester tester,
  ) async {
    final SlowLibrary library = SlowLibrary();
    final List<String> told = <String>[];
    await showReader(
      tester,
      '/guide/inspect',
      library: library,
      onPage: (LexiconPage page) => told.add(page.route),
    );
    await _follow('Set up a hive');
    await _follow('Changes');
    library.answer('/changes');
    await until(() => title == 'Changes');
    library.answer('/guide/install');
    await frames(4);
    expect(title, 'Changes');
    expect(_path, '/changes');
    expect(told, <String>['/changes']);
  });

  testClient('the address fits the page after a step on the page before it', (
    ClientTester tester,
  ) async {
    final SlowLibrary library = SlowLibrary();
    await showReader(tester, '/guide/inspect', library: library);
    await _follow('Set up a hive');
    await press(one('link', name: 'Link to section: Brood'));
    library.answer('/guide/install');
    await until(() => title == 'Set up a hive');
    expect(_path, '/guide/install');
  });

  testClient('the browser loads what the library cannot give', (
    ClientTester tester,
  ) async {
    final List<String> left = departures();
    final SlowLibrary library = SlowLibrary();
    await showReader(tester, '/guide/inspect', library: library);
    await _follow('Set up a hive');
    library.asked['/guide/install']!.complete(null);
    await until(() => left.isNotEmpty);
    expect(left, <String>['${web.window.location.origin}/guide/install']);
    expect(title, 'Inspect a hive');
  });
}
