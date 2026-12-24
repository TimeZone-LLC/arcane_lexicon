@TestOn('browser')
library;

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';
import 'support/sample_site.dart';

const String _hives = '''
<Tabs>
  <TabItem label="Straw">Warm in winter</TabItem>
  <TabItem label="Wood">Easy to open</TabItem>
  <TabItem label="Clay">Cool in summer</TabItem>
</Tabs>

<AccordionGroup>
  <Accordion title="Do they sting?">Seldom.</Accordion>
  <Accordion title="Do they sleep?" defaultOpen="true">At night.</Accordion>
</AccordionGroup>

<CodeGroup title="Weigh the hive">

```dart
weigh();
```

```bash
hive weigh
```

</CodeGroup>

A <Tooltip tip="A group of bees">swarm</Tooltip> flies in May.

![A comb](data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20width='40'%20height='30'/%3E)
''';

Future<void> _show(ClientTester tester) => showReader(
  tester,
  '/',
  library: BookLibrary(
    LexiconBook(
      NavTree(pages: <LexiconPage>[samplePage('/', 'Hives', _hives)]),
    ),
  ),
);

List<web.HTMLElement> _all(String role) {
  final web.NodeList found = web.document.querySelectorAll('[role=$role]');
  return <web.HTMLElement>[
    for (int i = 0; i < found.length; i++) found.item(i)! as web.HTMLElement,
  ];
}

web.HTMLElement _tab(String name) =>
    _all('tab').singleWhere((web.HTMLElement tab) => nameOf(tab) == name);

/// The names of the tabs that are selected.
List<String> get _selected => <String>[
  for (final web.HTMLElement tab in _all('tab'))
    if (tab.getAttribute('aria-selected') == 'true') nameOf(tab),
];

/// The text of the panels in sight, as the browser draws it.
List<String> get _panels => <String>[
  for (final web.HTMLElement panel in _all('tabpanel'))
    if (isWithinReach(panel)) panel.innerText.trim(),
];

bool _isShown(String text) {
  final web.XPathResult found = web.document.evaluate(
    '//main//*[text()="$text"]',
    web.document,
    null,
    web.XPathResult.FIRST_ORDERED_NODE_TYPE,
  );
  return isWithinReach(found.singleNodeValue! as web.Element);
}

void main() {
  setUp(() {
    windowSize(1300, 700);
    freshVisit('/');
  });

  testClient('a pressed tab shows its panel', (ClientTester tester) async {
    await _show(tester);
    expect(_selected, <String>['Straw', 'dart']);
    expect(_panels.first, 'Warm in winter');
    await press(_tab('Wood'));
    expect(_selected, <String>['Wood', 'dart']);
    expect(_panels.first, 'Easy to open');
    expect(_panels, hasLength(2));
  });

  testClient('the arrow keys go around the tabs', (ClientTester tester) async {
    await _show(tester);
    _tab('Straw').focus();
    for (final (String name, String tab) in <(String, String)>[
      ('ArrowRight', 'Wood'),
      ('End', 'Clay'),
      ('ArrowRight', 'Straw'),
      ('ArrowLeft', 'Clay'),
      ('Home', 'Straw'),
    ]) {
      expect(await key(name), isTrue, reason: name);
      expect(nameOf(focused), tab, reason: name);
      expect(_selected.first, tab, reason: name);
    }
    expect(await key('ArrowDown'), isFalse);
    expect(await key('ArrowRight', meta: true), isFalse);
    expect(_selected.first, 'Straw');
  });

  testClient('the Tab key stops at the selected tab and its panel', (
    ClientTester tester,
  ) async {
    await _show(tester);
    await press(_tab('Clay'));
    expect(
      <String>[
        for (final web.HTMLElement tab in _all('tab'))
          if (tab.tabIndex == 0) nameOf(tab),
      ],
      <String>['Clay', 'dart'],
    );
    expect(
      _all('tabpanel').map((web.HTMLElement panel) => panel.tabIndex).toSet(),
      <int>{0},
    );
  });

  testClient('a code group switches between languages', (
    ClientTester tester,
  ) async {
    await _show(tester);
    expect(_panels.last, contains('weigh();'));
    await press(_tab('bash'));
    expect(_panels.last, contains('hive weigh'));
    expect(_panels.last, isNot(contains('weigh();')));
    expect(_panels.first, 'Warm in winter', reason: 'the other tabs stay');
  });

  testClient('an accordion opens and closes on its own', (
    ClientTester tester,
  ) async {
    await _show(tester);
    expect(_isShown('Seldom.'), isFalse);
    expect(_isShown('At night.'), isTrue);
    await press(one('fold', name: 'Do they sting?'));
    expect(_isShown('Seldom.'), isTrue);
    expect(_isShown('At night.'), isTrue);
    await press(one('fold', name: 'Do they sting?'));
    expect(_isShown('Seldom.'), isFalse);
  });

  testClient('a picture without a size has the one of its file', (
    ClientTester tester,
  ) async {
    await _show(tester);
    final web.HTMLImageElement picture =
        web.document.querySelector('main img')! as web.HTMLImageElement;
    picture.scrollIntoView();
    await until(() => picture.complete);
    final web.DOMRect area = picture.getBoundingClientRect();
    expect((area.width, area.height), (40, 30));
  });

  testClient('a word explains itself to the pointer and the keyboard', (
    ClientTester tester,
  ) async {
    await _show(tester);
    final web.Element word = web.document.querySelector(
      '[aria-describedby="tip:1"]',
    )!;
    expect(word.hasAttribute('title'), isFalse);
    expect(all('tooltip'), isEmpty);
    (word as web.HTMLElement).focus();
    await frames();
    expect(nameOf(one('tooltip')), 'A group of bees');
    expect(one('tooltip').id, 'tip:1');
    await key('Escape');
    await until(() => all('tooltip').isEmpty);
  });
}
