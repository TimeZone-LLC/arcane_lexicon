@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';
import 'support/sample_site.dart';

web.HTMLElement get _menu => one('button', name: 'Toggle sidebar');

bool get _isOpen => all('complementary').isNotEmpty;

web.Element get _page => web.document.querySelector('main')!;

/// Whether the browser would scroll the page.
bool get _scrolls =>
    web.window.getComputedStyle(web.document.documentElement!).overflowY !=
    'hidden';

Future<void> _open(
  ClientTester tester, [
  String route = '/guide/inspect',
]) async {
  await showReader(tester, route);
  await press(_menu);
  expect(_isOpen, isTrue);
}

void _expectClosed() {
  expect(_isOpen, isFalse);
  expect(_menu.getAttribute('aria-expanded'), 'false');
  expect(isWithinReach(_page), isTrue);
  expect(_scrolls, isTrue);
}

void main() {
  setUp(() {
    windowSize(600, 700);
    freshVisit('/');
  });

  testClient('a narrow window starts without the sidebar', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    _expectClosed();
    expect(all('navigation', name: 'Documentation'), isEmpty);
    expect(all('combobox'), isEmpty);
    expect(await key('Tab'), isFalse);
    expect(await key('Escape'), isFalse);
  });

  testClient('the menu button opens the drawer over the page', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    web.window.scrollTo(web.ScrollToOptions(top: 300));
    await press(_menu);
    expect(_menu.getAttribute('aria-expanded'), 'true');
    expect(_menu.getAttribute('aria-controls'), one('complementary').id);
    expect(focused, all('link', within: pageNav).first);
    expect(isWithinReach(_page), isFalse);
    expect(all('link', name: 'Skip to content'), isEmpty);
    expect(_scrolls, isFalse);
    expect(web.window.scrollY, 300, reason: 'the page keeps its place');
  });

  testClient('the drawer slides into the window', (ClientTester tester) async {
    await _open(tester);
    final web.HTMLElement drawer = one('complementary');
    await until(() => drawer.getBoundingClientRect().left == 0);
    await key('Escape');
    await until(() => drawer.getBoundingClientRect().right <= 0);
  });

  testClient('Tab goes round in the bar and the drawer', (
    ClientTester tester,
  ) async {
    await _open(tester);
    final web.HTMLElement start = focused;
    final List<web.HTMLElement> seen = <web.HTMLElement>[];
    do {
      seen.add(focused);
      expect(await key('Tab'), isTrue);
      expect(isWithinReach(focused), isTrue);
      expect(focused.closest('header,aside'), isNotNull);
    } while (focused != start && seen.length < 100);
    expect(focused, start);
    expect(seen.toSet(), hasLength(seen.length));
    expect(
      seen,
      containsAll(<web.HTMLElement>[
        _menu,
        one('combobox'),
        ...all('fold'),
        ...all('link', within: pageNav),
      ]),
    );
  });

  testClient('Shift and Tab go the other way', (ClientTester tester) async {
    await _open(tester);
    _menu.focus();
    expect(await key('Tab', shift: true), isTrue);
    final web.HTMLElement last = focused;
    expect(last.closest('aside'), isNotNull);
    expect(await key('Tab'), isTrue);
    expect(focused, _menu);
  });

  testClient('Escape closes the drawer and returns the focus', (
    ClientTester tester,
  ) async {
    await _open(tester);
    expect(await key('Escape'), isTrue);
    _expectClosed();
    expect(focused, _menu);
  });

  testClient('a second press on the button closes the drawer', (
    ClientTester tester,
  ) async {
    await _open(tester);
    await press(_menu);
    _expectClosed();
    expect(focused, _menu);
  });

  testClient('a press beside the drawer closes it', (
    ClientTester tester,
  ) async {
    await _open(tester);
    await until(
      () => web.document.elementFromPoint(550, 400)?.closest('main') == null,
    );
    await press(web.document.elementFromPoint(550, 400)!);
    _expectClosed();
    expect(focused, _menu);
  });

  testClient('a link in the drawer shows its page', (
    ClientTester tester,
  ) async {
    await _open(tester);
    final web.HTMLElement link = one(
      'link',
      name: 'Set up a hive',
      within: pageNav,
    );
    expect(await press(link), isFalse);
    _expectClosed();
    expect(title, 'Set up a hive');
    expect(focused.textContent, 'Set up a hive');
    expect(web.window.scrollY, 0);
  });

  testClient('a link closes the drawer before its page is there', (
    ClientTester tester,
  ) async {
    final SlowLibrary library = SlowLibrary();
    await showReader(tester, '/guide/inspect', library: library);
    await press(_menu);
    await press(one('link', name: 'Set up a hive', within: pageNav));
    _expectClosed();
    expect(title, 'Inspect a hive');
    library.answer('/guide/install');
    await until(() => title == 'Set up a hive');
    expect(focused.textContent, 'Set up a hive');
  });

  testClient('the link to the current page closes the drawer too', (
    ClientTester tester,
  ) async {
    await _open(tester);
    await press(one('link', name: 'Inspect a hive', within: pageNav));
    _expectClosed();
    expect(title, 'Inspect a hive');
  });

  testClient('a wider window puts the sidebar beside the page', (
    ClientTester tester,
  ) async {
    await _open(tester);
    resizeWindow(1300, 700);
    await until(() => isWithinReach(_page));
    expect(_scrolls, isTrue);
    expect(_isOpen, isTrue);
    expect(all('button', name: 'Toggle sidebar'), isEmpty);
    expect(await key('Tab'), isFalse, reason: 'the browser moves the focus');

    resizeWindow(600, 700);
    await until(() => !_isOpen);
    _expectClosed();
  });

  testClient('Cmd with K opens the drawer at the search field', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/inspect');
    expect(await key('k', meta: true), isTrue);
    expect(focused, one('combobox', name: 'Search documentation'));
    await type('smok');
    expect(namesOf(all('option')).single, startsWith('Smoker'));

    expect(await key('Escape'), isTrue);
    expect(all('listbox'), isEmpty);
    expect(await key('Escape'), isTrue);
    expect((focused as web.HTMLInputElement).value, isEmpty);
    expect(await key('Escape'), isTrue);
    expect(_isOpen, isTrue, reason: 'the field keeps the key');

    all('link', within: pageNav).first.focus();
    expect(await key('Escape'), isTrue);
    _expectClosed();
    expect(focused, _menu);
  });

  testClient('a search in the drawer ends on the page that it finds', (
    ClientTester tester,
  ) async {
    await _open(tester);
    expect(await key('k', control: true), isTrue);
    await type('plant $plantCount');
    await key('Enter');
    _expectClosed();
    expect(title, 'Plant $plantCount');
    expect(focused.textContent, 'Plant $plantCount');
  });
}
