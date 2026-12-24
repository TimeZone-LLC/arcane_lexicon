@TestOn('browser')
library;

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';

web.HTMLInputElement get _field => one('combobox') as web.HTMLInputElement;

List<String> get _found => <String>[
  for (final web.HTMLElement option in all('option'))
    option.firstElementChild!.textContent!,
];

bool get _isOpen => all('listbox').isNotEmpty;

/// The result that the field tells a screen reader about.
String? get _active {
  final String? id = _field.getAttribute('aria-activedescendant');
  if (id == null) return null;
  final web.HTMLElement option = all(
    'option',
  ).singleWhere((web.HTMLElement option) => option.id == id);
  expect(option.getAttribute('aria-selected'), 'true');
  return option.firstElementChild!.textContent;
}

Future<void> _search(ClientTester tester, String text) async {
  await showReader(tester, '/changes');
  _field.focus();
  await type(text);
}

void main() {
  setUp(() {
    windowSize(1300, 700);
    freshVisit('/');
  });

  testClient('results come while typing', (ClientTester tester) async {
    await showReader(tester, '/changes');
    expect(nameOf(_field), 'Search documentation');
    expect(_field.getAttribute('aria-expanded'), 'false');
    _field.focus();
    await type('h');
    expect(_isOpen, isFalse, reason: 'one letter finds too much');

    await type('hive');
    expect(_found, <String>[
      'Hive Guide',
      'Hive scale',
      'Inspect a hive',
      'Set up a hive',
      'Guide',
    ]);
    expect(_field.getAttribute('aria-expanded'), 'true');
    expect(
      _field.getAttribute('aria-controls'),
      one('listbox', name: 'Search results').id,
    );

    await type('hive sca');
    expect(_found, <String>['Hive scale']);
    final web.HTMLElement scale = all('option').single;
    expect(scale.textContent, contains('Tools'));
    expect(scale.getAttribute('href'), '/guide/tools/scale');

    await type('');
    expect(_isOpen, isFalse);
    expect(_field.getAttribute('aria-expanded'), 'false');
    expect(_field.hasAttribute('aria-controls'), isFalse);
  });

  testClient('titles come before other text', (ClientTester tester) async {
    await _search(tester, 'box');
    expect(_found, <String>['Set up a hive']);
    expect(
      all('option').single.textContent,
      contains('Place the box and move the bees in'),
    );
    await type('guide');
    expect(_found.first, 'Guide');
  });

  testClient('a search without a result says so', (ClientTester tester) async {
    await _search(tester, 'zebra');
    expect(nameOf(one('status')), 'No results found');
    expect(all('option'), isEmpty);
    expect(await key('ArrowDown'), isTrue);
    expect(_active, isNull);
    await key('Enter');
    expect(title, 'Changes');
    await type('zeb');
    expect(_isOpen, isTrue);
    await type('smoker');
    expect(all('status'), isEmpty);
    expect(_found, <String>['Smoker']);
  });

  testClient('the arrow keys go through the results and stop at the ends', (
    ClientTester tester,
  ) async {
    await _search(tester, 'plant');
    final List<String> found = _found;
    expect(found, hasLength(10));
    expect(_active, isNull);
    for (final String result in found) {
      expect(await key('ArrowDown'), isTrue);
      expect(_active, result);
      expect(
        isInSight(
          all('option').singleWhere(
            (web.HTMLElement option) =>
                option.getAttribute('aria-selected') == 'true',
          ),
          frame: one('listbox'),
        ),
        isTrue,
        reason: '$result is in sight',
      );
    }
    await key('ArrowDown');
    expect(_active, found.last);
    for (final String result in found.reversed.skip(1)) {
      await key('ArrowUp');
      expect(_active, result);
    }
    await key('ArrowUp');
    expect(_active, isNull);
    expect(await key('ArrowUp'), isTrue, reason: 'the caret stays');
    expect(focused, _field);
    expect(web.window.scrollY, 0);
  });

  testClient('more text starts the choice anew', (ClientTester tester) async {
    await _search(tester, 'plant');
    await key('ArrowDown');
    await type('plant 2');
    expect(_active, isNull);
  });

  testClient('Enter opens the chosen result', (ClientTester tester) async {
    await _search(tester, 'plant');
    await key('ArrowDown');
    await key('ArrowDown');
    final String chosen = _active!;
    expect(await key('Enter'), isTrue);
    expect(title, chosen);
    expect(web.window.location.pathname, '/plants/10');
    expect(_isOpen, isFalse);
    expect(_field.value, isEmpty);
    expect(focused.textContent, chosen);
  });

  testClient('Enter without a choice opens the first result', (
    ClientTester tester,
  ) async {
    await _search(tester, 'smok');
    await key('Enter');
    expect(title, 'Smoker');
  });

  testClient('Escape closes the list, then clears the field', (
    ClientTester tester,
  ) async {
    await _search(tester, 'smok');
    expect(await key('Escape'), isTrue);
    expect(_isOpen, isFalse);
    expect(_field.value, 'smok');
    expect(focused, _field);
    expect(_field.selectionStart, 4, reason: 'typing goes on at the end');
    expect(await key('Enter'), isFalse, reason: 'nothing is on offer');

    expect(await key('Escape'), isTrue);
    expect(_field.value, isEmpty);
    expect(focused, _field);
    expect(await key('Escape'), isTrue, reason: 'the field keeps the key');

    await type('smok');
    expect(_isOpen, isTrue);
  });

  testClient('a press on a result opens it', (ClientTester tester) async {
    await _search(tester, 'smok');
    expect(await press(all('option').single.firstElementChild!), isFalse);
    expect(title, 'Smoker');
    expect(_isOpen, isFalse);
    expect(_field.value, isEmpty);
  });

  testClient('the result under the pointer is the chosen one', (
    ClientTester tester,
  ) async {
    await _search(tester, 'plant');
    final web.HTMLElement third = all('option')[2];
    await hover(third);
    expect(_active, third.firstElementChild!.textContent);
    await key('ArrowDown');
    expect(_active, _found[3]);
  });

  testClient('the list closes once the focus has left', (
    ClientTester tester,
  ) async {
    await _search(tester, 'smok');
    all('option').single.focus();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(_isOpen, isTrue, reason: 'a result is a part of the search');
    expect(await key('Escape'), isTrue);
    expect(_isOpen, isFalse);
    expect(focused, _field);

    await type('smoke');
    one('main').focus();
    await until(() => !_isOpen);
    expect(_field.value, 'smoke');

    _field.focus();
    await until(() => _isOpen, reason: 'The results come back with the focus');
  });

  testClient('a press elsewhere closes the list at once', (
    ClientTester tester,
  ) async {
    await _search(tester, 'smok');
    await press(one('main'));
    expect(_isOpen, isFalse);
  });

  testClient('Cmd or Ctrl with K leads to the field', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/changes');
    for (final bool meta in <bool>[true, false]) {
      focused.blur();
      expect(await key('k', meta: meta, control: !meta), isTrue);
      expect(focused, _field);
    }
    await type('smoker');
    one('main').focus();
    expect(await key('K', meta: true), isTrue);
    expect(_field.selectionStart, 0);
    expect(_field.selectionEnd, 6, reason: 'new text replaces the old one');
    one('main').focus();
    expect(await key('k'), isFalse);
    expect(focused, one('main'));
  });

  testClient('the full index joins the list when it is there', (
    ClientTester tester,
  ) async {
    final SlowLibrary library = SlowLibrary();
    await showReader(tester, '/changes', library: library);
    _field.focus();
    await type('propolis');
    expect(nameOf(one('status')), 'No results found');
    library.index.complete(<SearchEntry>[
      SearchEntry(
        title: 'Set up a hive',
        route: '/guide/install',
        category: 'Guide',
        excerpt: 'Propolis seals the gaps.',
      ),
    ]);
    await until(() => _found.isNotEmpty);
    expect(_found, <String>['Set up a hive']);
  });

  testClient('search goes on without the full index', (
    ClientTester tester,
  ) async {
    final SlowLibrary library = SlowLibrary();
    await showReader(tester, '/changes', library: library);
    _field.focus();
    library.index.completeError(const FormatException('no index'));
    await type('smok');
    expect(_found, <String>['Smoker']);
  });
}
