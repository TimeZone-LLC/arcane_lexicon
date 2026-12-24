@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';

web.HTMLElement get _contents => one('navigation', name: 'On this page');

/// The entries that are marked as the place of the reader.
List<String> get _marked => namesOf(<web.HTMLElement>[
  for (final web.HTMLElement link in all('link', within: _contents))
    if (link.getAttribute('aria-current') == 'location') link,
]);

web.HTMLElement _heading(String name) =>
    one('heading', name: name, within: one('main'));

/// Scrolls until [name] is [top] pixels below the edge of the window.
Future<void> _scrollTo(String name, {double top = 100}) async {
  web.window.scrollBy(
    web.ScrollToOptions(
      top: _heading(name).getBoundingClientRect().top - top,
      behavior: 'instant',
    ),
  );
  await frames(3);
}

Future<void> _scrollToEnd() async {
  web.window.scrollTo(
    web.ScrollToOptions(
      top: web.document.documentElement!.scrollHeight,
      behavior: 'instant',
    ),
  );
  await frames(3);
}

/// Follows an entry of the list to its heading.
Future<void> _follow(String name) async {
  expect(await press(one('link', name: name, within: _contents)), isFalse);
  await untilStill();
}

void main() {
  setUp(() {
    windowSize(1300, 700);
    freshVisit('/');
  });

  testClient('the mark follows the reader down and up the page', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    expect(namesOf(all('link', within: _contents)), <String>[
      'Before you open it',
      'The frames',
      'Brood',
      'Honey',
      'Close the hive',
      'Take notes',
    ]);
    expect(_marked, <String>['Before you open it']);
    await _scrollTo('Brood');
    expect(_marked, <String>['Brood']);
    await _scrollTo('Honey', top: 300);
    expect(_marked, <String>['Brood'], reason: 'Honey is still further down');
    await _scrollTo('Honey');
    expect(_marked, <String>['Honey']);
    await _scrollTo('The frames');
    await _scrollTo('Before you open it');
    expect(_marked, <String>['Before you open it']);
  });

  testClient('a heading that stays below the top is never marked', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    await _scrollToEnd();
    expect(
      _heading('Take notes').getBoundingClientRect().top,
      greaterThan(200),
      reason: 'the heading cannot get to the top',
    );
    expect(_marked, <String>['Honey']);
  });

  testClient('a page that fits the window is at its first heading', (
    ClientTester tester,
  ) async {
    windowSize(1300, 1800);
    await showReader(tester, '/guide/install');
    expect(_marked, <String>['The stand']);
  });

  testClient('a press leads to its heading and marks it', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    await _follow('Honey');
    expect(_marked, <String>['Honey']);
    expect(_heading('Honey').getBoundingClientRect().top, closeTo(80, 1));
    expect(focused, _heading('Honey'));
    expect(web.window.location.hash, '#honey');
    expect(title, 'Inspect a hive');
  });

  testClient('a press marks its entry until the next scroll', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    await _scrollToEnd();
    await _follow('Take notes');
    expect(_marked, <String>['Take notes']);
    web.window.scrollBy(web.ScrollToOptions(top: -5, behavior: 'instant'));
    await frames(3);
    expect(_marked, <String>['Honey']);
  });

  testClient('the list scrolls to the marked entry', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/reference/terms');
    bool shows() => isInSight(
      all('link', within: _contents).singleWhere(
        (web.HTMLElement link) =>
            link.getAttribute('aria-current') == 'location',
      ),
    );
    await _scrollTo('Term 30');
    expect(_marked, <String>['Term 30']);
    expect(shows(), isTrue);
    await _scrollTo('Term 2');
    expect(_marked, <String>['Term 2']);
    expect(shows(), isTrue);
  });

  testClient('another page brings its own list', (ClientTester tester) async {
    await showReader(tester, '/guide/inspect');
    await _scrollTo('Honey');
    await press(one('link', name: 'Set up a hive', within: pageNav));
    expect(namesOf(all('link', within: _contents)), <String>[
      'The stand',
      'Level it',
      'The bees',
    ]);
    expect(_marked, <String>['The stand']);
    await press(one('link', name: 'Changes', within: pageNav));
    expect(all('navigation', name: 'On this page'), isEmpty);
  });

  testClient('a landing page has a list and lines without a limit', (
    ClientTester tester,
  ) async {
    windowSize(1700, 700);
    await showReader(tester, '/reference');
    expect(namesOf(all('link', within: _contents)), <String>['All at once']);
    expect(_marked, <String>['All at once']);
    double width(String heading) =>
        _heading(heading).parentElement!.getBoundingClientRect().width;
    double column() =>
        web.document.querySelector('article')!.getBoundingClientRect().width;
    expect(width('All at once'), closeTo(column(), 1));

    await press(one('link', name: 'Set up a hive', within: pageNav));
    expect(width('The stand'), lessThan(column() - 100));
  });

  testClient('a link beside a heading leads to it', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    await press(one('link', name: 'Link to section: Brood'));
    await untilStill();
    expect(web.window.location.hash, '#brood');
    expect(_heading('Brood').getBoundingClientRect().top, closeTo(80, 1));
  });

  testClient('a window without room leaves the list out', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    resizeWindow(1100, 700);
    await until(() => all('navigation', name: 'On this page').isEmpty);
  });
}
