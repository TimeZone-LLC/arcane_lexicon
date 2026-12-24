import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:arcane_ui/arcane_ui.dart' as a;
import 'package:arcane_ui_flutter/arcane_ui_flutter.dart';
import 'package:arcane_ui_flutter/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final LexiconSite _site = LexiconSite(
  name: 'Hive Guide',
  look: LexiconLook(
    colors: const LexiconColors(
      page: a.Color(0xFFFFFFFF),
      surface: a.Color(0xFFF4F4F4),
      raised: a.Color(0xFFE8E8E8),
      line: a.Color(0xFFDDDDDD),
      lineStrong: a.Color(0xFFBBBBBB),
      controlLine: a.Color(0xFF777777),
      text: a.Color(0xFF111111),
      muted: a.Color(0xFF555555),
      accent: a.Color(0xFF8A5A00),
      accentText: a.Color(0xFF7A4F00),
      selection: a.Color(0xFFFFE0A0),
    ),
    fonts: const LexiconFonts(
      body: <String>['Arial'],
      heading: <String>['Arial'],
    ),
    dark: false,
  ),
  demos: <String, a.Widget>{'Scale': a.StyledBox.text('41 kg')},
);

Future<void> _draw(
  WidgetTester tester,
  String markdown, {
  double width = 1280,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 1600);
  addTearDown(tester.view.reset);
  final LexiconPage page = LexiconPage(
    route: '/',
    title: 'Hives',
    icon: a.ArcaneIcon.heart().character,
    component: 'Scale',
    content: encodeBlocks(parseBlocks(markdown)),
  );
  await tester.pumpWidget(
    ArcaneApp(
      key: UniqueKey(),
      services: a.PlatformServices(),
      child: LexiconReader(
        site: _site,
        library: BookLibrary(LexiconBook(NavTree(pages: <LexiconPage>[page]))),
        page: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The words of the page after its title, also those that a fold hides.
String _words(WidgetTester tester) =>
    styledBoxesIn(tester.binding.rootElement!)
        .where((PlacedBox box) => box.rect != null)
        .map((PlacedBox box) => box.text)
        .nonNulls
        .skipWhile((String text) => text != '41 kg')
        .skip(1)
        .join(' ')
        .replaceAll(RegExp('[\uE000-\uF8FF]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

/// Presses the box with the id or, without one, the run of text [name].
Future<void> _press(WidgetTester tester, String name) async {
  final PlacedBox box = styledBoxesIn(tester.binding.rootElement!).firstWhere(
    (PlacedBox box) => box.rect != null && (box.id ?? box.text) == name,
  );
  await tester.tapAt(box.rect!.center);
  await tester.pumpAndSettle();
}

/// A page for each component, with the words that it shows.
const Map<String, (String, String)> _pages = <String, (String, String)>{
  'cards': (
    '''
<CardGroup>
  <Card title="Feed them" icon="heart" href="/">Sugar **water**</Card>
  <Card title="Leave them">All winter</Card>
</CardGroup>
''',
    'Feed them Sugar water Leave them All winter',
  ),
  'tiles': (
    '<Tiles><Tile title="Small" icon="sun">Text</Tile></Tiles>',
    'Small Text',
  ),
  'resources': (
    '<ResourceGrid><Resource title="Manual" label="Book" /></ResourceGrid>',
    'Book Manual',
  ),
  'columns': (
    '''
<Columns cols="2">
  <Column>One</Column>
  <Column>Two</Column>
</Columns>
''',
    'One Two',
  ),
  'steps': (
    '''
<Steps>
  <Step title="Smoke">Wait</Step>
  <Step title="Open">Look</Step>
</Steps>
''',
    '1 Smoke Wait 2 Open Look',
  ),
  'accordions': (
    '''
<AccordionGroup>
  <Accordion title="Do they sting?">Seldom</Accordion>
  <Accordion title="Do they sleep?" defaultOpen>At night</Accordion>
</AccordionGroup>
''',
    'Do they sting? Seldom Do they sleep? At night',
  ),
  'expandables': ('<Expandable title="More">Text</Expandable>', 'More Text'),
  'tabs': (
    '''
<Tabs>
  <TabItem label="Straw">Warm</TabItem>
  <TabItem label="Wood">Dry</TabItem>
</Tabs>
''',
    'Straw Wood Warm',
  ),
  'banners': (
    '<Banner title="Swarm season" type="warning">Look daily</Banner>',
    'Swarm season Look daily',
  ),
  'panels': (
    '<Panel title="Tools" icon="wrench">A smoker</Panel>',
    'Tools A smoker',
  ),
  'views': ('<View title="Spring" icon="sun">Flowers</View>', 'Spring Flowers'),
  'frames': (
    '<Frame label="Fig. 1" caption="A comb">Wax</Frame>',
    'Fig. 1 Wax A comb',
  ),
  'updates': (
    '<Update label="Version 2" date="May">Lighter</Update>',
    'Version 2 May Lighter',
  ),
  'endpoints': (
    '<Endpoint method="DELETE" path="/hives/1" />',
    'DELETE /hives/1',
  ),
  'code groups': (
    '''
<CodeGroup title="Weigh">

```dart
weigh();
```

```bash
hive weigh
```

</CodeGroup>
''',
    'Weigh dart bash weigh();',
  ),
  'stacked code groups': (
    '''
<CodeGroup>

```dart
one();
```

```dart
two();
```

</CodeGroup>
''',
    'one(); two();',
  ),
  'fields': (
    '''
<FieldGroup>
  <ParamField query="limit" type="int" required>At most 50</ParamField>
  <ResponseField name="hives" type="list" />
</FieldGroup>
''',
    'limit int query required At most 50 hives list',
  ),
  'trees': (
    '''
<Tree>
  <Tree.Folder name="hive" defaultOpen>
    <Tree.File name="lid.txt" />
    <Tree.Folder name="frames"><Tree.File name="one.txt" /></Tree.Folder>
  </Tree.Folder>
  <Tree.File name="notes.txt">Dates</Tree.File>
</Tree>
''',
    'hive lid.txt frames one.txt notes.txt Dates',
  ),
  'colors': (
    '<Color><Color.Item label="Honey" value="#fa08">Lids</Color.Item></Color>',
    'Honey #fa08 Lids',
  ),
  'callouts': (
    '<Warning title="Stings">Wear a veil</Warning>',
    'Stings Wear a veil',
  ),
  'task lists': ('- [x] Order bees\n- [ ] Paint', 'Order bees Paint'),
  'parts of a line': (
    'Press <Kbd>Ctrl</Kbd> in <FilePath>hive.txt</FilePath> with '
        '<Badge color="danger">new</Badge> <Icon name="star" size="xl" /> '
        '<Tooltip tip="Many bees">swarms</Tooltip>',
    'Press Ctrl in hive.txt with new swarms',
  ),
};

void main() {
  for (final MapEntry<String, (String, String)>(
        key: String name,
        value: (String markdown, String words),
      )
      in _pages.entries) {
    testWidgets('draws $name', (WidgetTester tester) async {
      for (final double width in <double>[1280, 390]) {
        await _draw(tester, markdown, width: width);
        expect(_words(tester), startsWith('$words '), reason: '$width pixels');
      }
    });
  }

  testWidgets('tabs follow the pointer and the keyboard', (
    WidgetTester tester,
  ) async {
    await _draw(tester, _pages['tabs']!.$1);
    await _press(tester, 'tabs:1:1');
    expect(_words(tester), startsWith('Straw Wood Dry '));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_words(tester), startsWith('Straw Wood Warm '));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(_words(tester), startsWith('Straw Wood Dry '));
  });

  testWidgets('an accordion opens', (WidgetTester tester) async {
    double height() =>
        styledBoxesIn(tester.binding.rootElement!)
            .firstWhere((PlacedBox box) => box.tag == 'details')
            .rect!
            .height;

    await _draw(tester, _pages['accordions']!.$1);
    final double closed = height();
    await _press(tester, 'Do they sting?');
    expect(height(), greaterThan(closed + 15));
    await _press(tester, 'Do they sting?');
    expect(height(), closed);
  });
}
