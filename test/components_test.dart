@TestOn('vm')
library;

import 'package:arcane_lexicon/server.dart';
import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:arcane_ui/arcane_ui.dart'
    show ArcaneIcon, BoxTag, StyledBox, Widget;
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

import 'support/sample_site.dart';

const SiteHead _head = SiteHead(
  origin: 'https://hive.example.com',
  description: 'How to keep bees.',
);

/// The article of a page with [markdown] as its text.
Future<html.Element> _draw(
  ServerTester tester,
  String markdown, {
  String basePath = '',
}) async {
  tester.pumpComponent(
    LexiconPages(
      site: sampleSite(basePath: basePath),
      book: LexiconBook(
        NavTree(
          pages: <LexiconPage>[
            samplePage('/', 'Home', markdown, isIndex: true, pageNav: false),
            samplePage('/feed', 'Feed', '## Sugar water'),
          ],
        ),
      ),
      head: _head,
    ),
  );
  final DocumentResponse response = await tester.request('/');
  expect(response.statusCode, 200);
  return response.document!.querySelectorAll('main article').single;
}

/// The text of [root] without the letters of the icon font. A space stands
/// between the texts of its boxes.
String _text(html.Element root) => _runs(root)
    .join(' ')
    .replaceAll(RegExp('[\uE000-\uF8FF]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

Iterable<String> _runs(html.Node root) => root.nodes.expand(
  (html.Node node) => node is html.Text ? <String>[node.text] : _runs(node),
);

List<String> _texts(html.Element root, String selector) => <String>[
  for (final html.Element element in root.querySelectorAll(selector))
    _text(element),
];

/// The letters of the icon font in [root].
List<int> _icons(html.Element root) => <int>[
  for (final int letter in root.text.runes)
    if (letter >= 0xE000 && letter <= 0xF8FF) letter,
];

/// The smallest element with exactly [text].
html.Element _with(html.Element root, String text) => root
    .querySelectorAll('*')
    .lastWhere((html.Element element) => _text(element) == text);

bool _isInside(html.Element element, String tag) {
  for (html.Element? box = element; box != null; box = box.parent) {
    if (box.localName == tag) return true;
  }
  return false;
}

void main() {
  group('a widget of the site', () {
    Future<html.Element> open(ServerTester tester, String? component) async {
      final LexiconSite site = sampleSite();
      tester.pumpComponent(
        LexiconPages(
          site: LexiconSite(
            name: site.name,
            look: site.look,
            demos: <String, Widget>{
              'Scale': StyledBox.text('41 kg', tag: BoxTag.section),
            },
          ),
          book: LexiconBook(
            NavTree(
              pages: <LexiconPage>[
                LexiconPage(
                  route: '/',
                  title: 'Hive scale',
                  description: 'What a hive weighs',
                  component: component,
                  content: encodeBlocks(parseBlocks('Weigh it in autumn.')),
                ),
              ],
            ),
          ),
          head: _head,
        ),
      );
      final DocumentResponse response = await tester.request('/');
      return response.document!.querySelectorAll('main article').single;
    }

    testServer('stands above the text of a page that names it', (
      ServerTester tester,
    ) async {
      final html.Element article = await open(tester, 'Scale');
      expect(
        _text(article),
        startsWith('Hive scale What a hive weighs 41 kg Weigh it in autumn.'),
      );
    });

    testServer('stays away from other pages', (ServerTester tester) async {
      for (final String? component in <String?>[null, 'Smoker']) {
        final html.Element article = await open(tester, component);
        expect(article.querySelectorAll('section'), isEmpty);
        expect(
          _text(article),
          startsWith('Hive scale What a hive weighs Weigh it in autumn.'),
        );
      }
    });
  });

  group('cards', () {
    testServer('link as a whole to the page they name', (
      ServerTester tester,
    ) async {
      final html.Element article = await _draw(tester, '''
<CardGroup>
  <Card title="Feed them" icon="heart" href="/feed">
    With **sugar** water.
  </Card>
  <Card title="Leave them">All winter.</Card>
</CardGroup>
''');
      final html.Element link = article.querySelectorAll('a').single;
      expect(link.attributes['href'], '/feed');
      expect(_text(link), 'Feed them With sugar water.');
      expect(_icons(link), hasLength(1));
      expect(_text(_with(link, 'sugar')), 'sugar');
      expect(_isInside(_with(article, 'Leave them'), 'a'), isFalse);
      expect(_text(article), contains('Leave them All winter.'));
    });

    testServer('stand alone, as tiles and as resources', (
      ServerTester tester,
    ) async {
      final html.Element article = await _draw(tester, '''
<Card title="Alone" />

<Tiles>
  <Tile title="Small" href="https://example.com/a">Text</Tile>
</Tiles>

<ResourceGrid>
  <Resource title="Manual" label="Book" href="/feed" />
</ResourceGrid>
''');
      expect(_texts(article, 'a'), <String>['Small Text', 'Book Manual']);
      expect(
        article.querySelectorAll('a').first.attributes['href'],
        'https://example.com/a',
      );
      expect(_text(article), contains('Alone'));
      expect(_icons(article.querySelectorAll('a').last), <int>[
        ArcaneIcon.bookOpen().character.runes.single,
      ]);
    });
  });

  testServer('columns hold blocks side by side', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
<Columns cols="2">
  <Column>

  ## Left

  One

  </Column>
  <Column>

  Two

  </Column>
</Columns>
''');
    final html.Element two = _with(article, 'Two');
    final html.Element columns = two.parent!.parent!;
    expect(columns.children, hasLength(2));
    expect(_texts(columns, 'h2'), <String>['Left']);
  });

  testServer('steps are a numbered list', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
<Steps>
  <Step title="Smoke">
    Wait a minute.
  </Step>
  <Step title="Open">

  ```bash
  lift lid
  ```

  </Step>
</Steps>
''');
    expect(_texts(article, 'ol > li'), <String>[
      '1 Smoke Wait a minute.',
      '2 Open lift lid',
    ]);
  });

  testServer('steps keep what stands between them', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(tester, '''
<Steps>
  <Step title="Smoke" />

  At noon:

  <Step title="Open" />
</Steps>
''');
    expect(_texts(article, 'ol > li'), <String>[
      '1 Smoke',
      'At noon:',
      '2 Open',
    ]);
  });

  testServer('accordions fold their content away but keep it', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(tester, '''
<AccordionGroup>
  <Accordion title="Do they sting?">Seldom.</Accordion>
  <Accordion title="Do they sleep?" defaultOpen="true">At night.</Accordion>
</AccordionGroup>

<Expandable title="More">Text</Expandable>
''');
    final List<html.Element> folds = article.querySelectorAll('details');
    expect(folds.map(_text), <String>[
      'Do they sting? Seldom.',
      'Do they sleep? At night.',
      'More Text',
    ]);
    expect(
      folds.map((html.Element fold) => fold.attributes.containsKey('open')),
      <bool>[false, true, false],
    );
    expect(_texts(article, 'details > summary'), <String>[
      'Do they sting?',
      'Do they sleep?',
      'More',
    ]);
  });

  group('tabs', () {
    testServer('name their panels and show one of them', (
      ServerTester tester,
    ) async {
      final html.Element article = await _draw(tester, '''
<Tabs defaultValue="wood">
  <TabItem label="Straw" value="straw">Warm</TabItem>
  <TabItem label="Wood" value="wood">

  Dry

  - and light

  </TabItem>
</Tabs>
''');
      final List<html.Element> tabs = article.querySelectorAll(
        '[role=tablist] > button[role=tab]',
      );
      final List<html.Element> panels = article.querySelectorAll(
        '[role=tabpanel]',
      );
      expect(tabs.map(_text), <String>['Straw', 'Wood']);
      expect(
        tabs.map((html.Element tab) => tab.attributes['aria-selected']),
        <String>['false', 'true'],
      );
      expect(
        tabs.map((html.Element tab) => tab.attributes['tabindex']),
        <String>['-1', '0'],
      );
      expect(
        tabs.map((html.Element tab) => tab.attributes['aria-controls']),
        panels.map((html.Element panel) => panel.id),
      );
      expect(
        panels.map((html.Element panel) => panel.attributes['aria-labelledby']),
        tabs.map((html.Element tab) => tab.id),
      );
      // The names above the panels are for paper and pages without scripts.
      expect(panels.map(_text), <String>['Straw Warm', 'Wood Dry and light']);
    });

    testServer('have ids of their own', (ServerTester tester) async {
      final html.Element article = await _draw(tester, '''
<Tabs><TabItem label="A">

<Tabs><TabItem label="B">Inside</TabItem></Tabs>

</TabItem></Tabs>

<Tabs><TabItem label="C">Text</TabItem></Tabs>
''');
      final List<String> ids = <String>[
        for (final html.Element box in article.querySelectorAll('[id]')) box.id,
      ];
      expect(article.querySelectorAll('[role=tab]'), hasLength(3));
      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('a code group', () {
    testServer('has a tab for each language', (ServerTester tester) async {
      final html.Element article = await _draw(tester, '''
<CodeGroup title="Weigh the hive">

```dart title="weigh.dart"
weigh();
```

```bash
hive weigh
```

</CodeGroup>
''');
      expect(_texts(article, '[role=tab]'), <String>['weigh.dart', 'bash']);
      expect(_texts(article, '[role=tabpanel] pre'), <String>[
        'weigh();',
        'hive weigh',
      ]);
      expect(_text(article), contains('Weigh the hive'));
    });

    testServer('without names shows one below the other', (
      ServerTester tester,
    ) async {
      final html.Element article = await _draw(tester, '''
<CodeGroup>

```dart
one();
```

```dart
two();
```

</CodeGroup>
''');
      expect(article.querySelectorAll('[role=tab]'), isEmpty);
      expect(_texts(article, 'pre'), <String>['one();', 'two();']);
    });
  });

  testServer('a banner is a line of text or a link', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(tester, '''
<Banner title="Swarm season" type="warning">Look *daily*.</Banner>

<Banner title="New hives" href="/feed#sugar-water" />
''');
    expect(_text(article), contains('Swarm season Look daily .'));
    expect(_icons(_with(article, 'Swarm season').parent!), hasLength(1));
    final html.Element link = article.querySelectorAll('a').single;
    expect(link.attributes['href'], '/feed#sugar-water');
    expect(_text(link), 'New hives');
  });

  testServer('panels and views have a title', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
<Panel title="Tools" icon="wrench">A smoker</Panel>

<Panel>No title</Panel>

<View title="Spring" icon="sun">Flowers</View>
''');
    expect(_icons(_with(article, 'Tools').parent!), hasLength(1));
    expect(_icons(_with(article, 'Spring').parent!), hasLength(1));
    expect(_text(article), contains('Tools A smoker No title Spring Flowers'));
  });

  testServer('a frame is a figure with a caption', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
<Frame label="Fig. 1" caption="A full comb">

![A comb](/comb.png)

</Frame>
''');
    final html.Element figure = article.querySelectorAll('figure').single;
    expect(_text(figure.children.first), 'Fig. 1');
    expect(figure.querySelectorAll('img').single.attributes['alt'], 'A comb');
    expect(_texts(figure, 'figcaption'), <String>['A full comb']);
  });

  testServer('pictures come from the folder of the site', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(tester, '''
![A comb](/comb.png)

![A shop](https://example.com/shop.png)

Here <img src="/bee.png" alt="A bee" width="20"> it is.
''', basePath: '/hive');
    expect(
      article
          .querySelectorAll('img')
          .map((html.Element image) => image.attributes['src']),
      <String>[
        '/hive/comb.png',
        'https://example.com/shop.png',
        '/hive/bee.png',
      ],
    );
  });

  testServer('an update has a label and a date', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
<Update label="Version 2" date="May 2026">

- Lighter lid

</Update>
''');
    expect(_text(article), contains('Version 2 May 2026 Lighter lid'));
  });

  testServer('an endpoint shows its method and path', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(
      tester,
      '<Endpoint method="get" path="/hives/{id}" />',
    );
    expect(_text(_with(article, 'GET /hives/{id}')), 'GET /hives/{id}');
    expect(_texts(article, 'code'), <String>['/hives/{id}']);
  });

  testServer('fields say what a request takes and gives', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(tester, '''
<FieldGroup>
  <ParamField query="limit" type="int" required="true">At most 50.</ParamField>
  <ResponseField name="hives" type="list">All of them.</ResponseField>
</FieldGroup>
''');
    expect(
      _text(article),
      contains('limit int query required At most 50. hives list All of them.'),
    );
  });

  testServer('a tree is a list with folders that fold', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(tester, '''
<Tree>
  <Tree.Folder name="hive" defaultOpen="true">
    <Tree.File name="lid.txt" />
    <Tree.Folder name="frames"><Tree.File name="one.txt" /></Tree.Folder>
  </Tree.Folder>
  <Tree.File name="notes.txt">Dates</Tree.File>
</Tree>
''');
    final html.Element tree = article.querySelectorAll('ul').first;
    expect(tree.children.map((html.Element row) => row.localName), <String>[
      'li',
      'li',
    ]);
    expect(_texts(tree, 'li > details > summary'), <String>['hive', 'frames']);
    expect(_texts(tree, 'details ul > li'), <String>[
      'lid.txt',
      'frames one.txt',
      'one.txt',
    ]);
    expect(_text(tree.children.last), 'notes.txt Dates');
  });

  testServer('colors show themselves', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
<Color>
  <Color.Item name="Honey" value="#fa0">For lids</Color.Item>
</Color>
''');
    expect(_text(article), contains('Honey #fa0 For lids'));
  });

  testServer('parts of a line look like what they name', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(
      tester,
      'Press <Kbd>Ctrl</Kbd>, see <FilePath path="hive.txt" />, '
      'a <Badge color="success">new</Badge> <Icon name="heart" /> and '
      '<Tooltip tip="A group of bees">swarm</Tooltip>.',
    );
    expect(_texts(article, 'kbd'), <String>['Ctrl']);
    expect(_texts(article, 'code'), <String>['hive.txt']);
    expect(_icons(article), hasLength(3));
    final html.Element word = _with(article, 'swarm');
    expect(word.attributes['tabindex'], '0');
    expect(word.attributes['title'], 'A group of bees');
    expect(
      _text(article),
      contains('Press Ctrl , see hive.txt , a new and swarm .'),
    );
  });

  testServer('a task list says what is done', (ServerTester tester) async {
    final html.Element article = await _draw(tester, '''
- [x] Order bees
- [ ] Paint the box
- Rest
''');
    final List<html.Element> items = article.querySelectorAll('li');
    expect(items.map(_text), <String>['Order bees', 'Paint the box', 'Rest']);
    expect(
      items.map(
        (html.Element item) => item
            .querySelectorAll('[role=img]')
            .firstOrNull
            ?.attributes['aria-label'],
      ),
      <String?>['Done', 'Open', null],
    );
  });

  testServer('a callout tag keeps its text in a paragraph', (
    ServerTester tester,
  ) async {
    final html.Element article = await _draw(
      tester,
      '<Warning title="Stings">Wear a veil.</Warning>',
    );
    expect(
      _texts(article, 'p'),
      containsAllInOrder(<String>['Stings', 'Wear a veil.']),
    );
  });
}
