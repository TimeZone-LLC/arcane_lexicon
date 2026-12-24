@TestOn('browser')
@Timeout(Duration(minutes: 5))
library;

import 'dart:js_interop';

import 'package:test/test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';
import 'support/sent_page.dart';

const List<String> _routes = <String>[
  '/',
  '/changes',
  '/guide',
  '/guide/install',
  '/guide/inspect',
  '/guide/tools/smoker',
  '/guide/tools/scale',
  '/reference',
  '/reference/blocks',
  '/reference/markup',
  '/reference/terms',
  '/plants/40',
];

const String _components = '''
<CardGroup>
  <Card title="Feed them" icon="heart" href="/">Sugar **water**</Card>
  <Card title="Leave them">All winter</Card>
</CardGroup>

<Steps>
  <Step title="Smoke">Wait</Step>
  <Step title="Open">Look</Step>
</Steps>

<Tabs>
  <TabItem label="Straw">Warm in winter</TabItem>
  <TabItem label="Wood">Easy to open</TabItem>
</Tabs>

<AccordionGroup>
  <Accordion title="Do they sting?">Seldom</Accordion>
  <Accordion title="Do they sleep?" defaultOpen="true">At night</Accordion>
</AccordionGroup>

<CodeGroup title="Weigh the hive">

```dart
weigh();
```

```bash
hive weigh
```

</CodeGroup>

- [x] Clean the box
- [ ] Paint the lid
''';

late SiteServer _server;

Future<void> _receive(String route) async =>
    receive(await _server.page(route), route);

/// Starts the app on the page of the server, and tells what it changes there.
Future<List<String>> _start() async {
  final web.Element reader = web.document.getElementById('reader')!;
  final List<web.MutationRecord> records = <web.MutationRecord>[];
  final web.MutationObserver observer =
      web.MutationObserver(
        ((JSArray<web.MutationRecord> seen, web.MutationObserver _) {
          records.addAll(seen.toDart);
        }).toJS,
      )..observe(
        web.document.body!,
        web.MutationObserverInit(
          subtree: true,
          childList: true,
          attributes: true,
          characterData: true,
        ),
      );
  start();
  await frames(6);
  observer.disconnect();
  final List<String> changes = <String>[];
  for (final web.MutationRecord record in records) {
    // Only the app itself reads this mark.
    if (record.attributeName == 'data-outside') continue;
    if (record.type != 'childList') {
      final web.Element? element = record.target.isA<web.Element>()
          ? record.target as web.Element
          : record.target.parentElement;
      changes.add('${record.attributeName ?? 'text'} of ${_told(element)}');
    }
    for (final web.NodeList nodes in <web.NodeList>[
      record.addedNodes,
      record.removedNodes,
    ]) {
      for (int i = 0; i < nodes.length; i++) {
        final web.Node node = nodes.item(i)!;
        // The sheets move to the head of the page, and the line breaks around
        // the app go away.
        if (node.nodeName == 'STYLE' ||
            record.target == reader && node.textContent!.trim().isEmpty) {
          continue;
        }
        changes.add('${node.nodeName} in ${_told(record.target)}');
      }
    }
  }
  return changes;
}

String _told(web.Node? node) {
  final String text = node?.textContent?.trim() ?? '';
  return '${node?.nodeName} '
      '"${text.length > 40 ? text.substring(0, 40) : text}"';
}

/// The first entry of the contents list. The server cannot know the place on
/// the page, so the app marks it.
List<String> get _marked => <String>[
  for (final web.HTMLElement list in all('navigation', name: 'On this page'))
    'aria-current of ${_told(all('link', within: list).first)}',
];

void main() {
  setUpAll(() => _server = SiteServer());

  group('the app leaves the page of the server alone:', () {
    for (final String route in _routes) {
      test(route, () async {
        windowSize(1300, 700);
        await _receive(route);
        final Map<String, String> head = headTags();
        expect(await _start(), _marked);
        expect(headTags(), head);
      });
    }
  });

  test('the app leaves the components of a page alone', () async {
    windowSize(1300, 700);
    receive(await _server.page('/', markdown: _components), '/');
    expect(all('tab'), hasLength(4));
    expect(await _start(), isEmpty);
  });

  test('only the drawer changes in a small window', () async {
    windowSize(600, 700);
    await _receive('/guide/install');
    final web.Element drawer = web.document.querySelector('aside')!;
    final String told = _told(drawer);
    expect(
      await _start(),
      unorderedEquals(<String>[
        'inert of $told',
        'aria-hidden of $told',
        'aria-current of A "The stand"',
      ]),
    );
    expect(isWithinReach(drawer), isFalse);
  });

  test('the sidebar is at the current page before the app starts', () async {
    windowSize(1300, 700);
    await _receive('/plants/40');
    final web.HTMLElement sidebar = one('complementary');
    final web.HTMLElement link = one('link', name: 'Plant 40', within: pageNav);
    expect(isInSight(link, frame: sidebar), isTrue);
    final double place = sidebar.scrollTop;
    expect(place, greaterThan(0));
    await _start();
    expect(sidebar.scrollTop, place);
  });

  test('the app keeps what a reader has done before it starts', () async {
    windowSize(1300, 700);
    await _receive('/guide/inspect');
    final web.HTMLInputElement field = one('combobox') as web.HTMLInputElement;
    field
      ..focus()
      ..value = 'smok';
    web.window.scrollTo(web.ScrollToOptions(top: 300, behavior: 'instant'));
    await _start();
    expect(focused, field);
    expect(field.value, 'smok');
    expect(web.window.scrollY, 300);
  });

  test('kept folds take their state after the start', () async {
    windowSize(1300, 700);
    await _receive('/');
    web.window.localStorage
      ..setItem('kb-collapse-Guide', 'closed')
      ..setItem('kb-collapse-Reference', 'open');
    await _start();
    final List<String> links = namesOf(all('link', within: pageNav));
    expect(links, contains('Blocks'));
    expect(links, isNot(contains('Set up a hive')));
  });

  test('the server page answers a press', () async {
    windowSize(1300, 700);
    network(<String, String>{'/changes': await _server.page('/changes')});
    await _receive('/guide/install');
    await _start();
    await press(one('fold', name: 'Guide'));
    expect(all('link', name: 'Inspect a hive', within: pageNav), isEmpty);
    expect(await press(one('link', name: 'Changes', within: pageNav)), isFalse);
    await until(() => title == 'Changes');
  });
}
