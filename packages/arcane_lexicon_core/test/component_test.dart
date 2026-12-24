import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:test/test.dart';

T _only<T extends Block>(String markdown) => parseBlocks(markdown).single as T;

List<Inline> _line(String markdown) => _only<ParagraphBlock>(markdown).content;

T _part<T extends Inline>(String markdown) =>
    _line(markdown).whereType<T>().single;

/// Letters of the icon font.
const String _rocket = '\u{e286}';
const String _box = '\u{e061}';

void main() {
  group('reads', () {
    test('groups', () {
      const Map<String, GroupKind> groups = <String, GroupKind>{
        'CardGroup': GroupKind.cards,
        'Columns': GroupKind.columns,
        'Column': GroupKind.column,
        'Tiles': GroupKind.tiles,
        'Steps': GroupKind.steps,
        'AccordionGroup': GroupKind.accordions,
        'ResourceGrid': GroupKind.resources,
        'FieldGroup': GroupKind.fields,
        'Tree': GroupKind.tree,
        'Color': GroupKind.colors,
      };
      for (final MapEntry<String, GroupKind> entry in groups.entries) {
        final GroupBlock group = _only('<${entry.key}>\n</${entry.key}>');
        expect(group.kind, entry.value);
      }
      expect(_only<GroupBlock>('<Columns cols={9} />').columns, 4);
    });

    test('cards, tiles and resources', () {
      final CardBlock card = _only(
        '<Card title="First" href="/first" icon="rocket">\n  Text\n</Card>',
      );
      expect(card.kind, CardKind.card);
      expect(card.title, 'First');
      expect(card.href, '/first');
      expect(card.icon, _rocket);
      expect(textOfBlocks(card.children), 'Text');

      final CardBlock tile = _only('<Tile title="Second" icon="box" />');
      expect(tile.kind, CardKind.tile);
      expect(tile.icon, _box);
      expect(tile.href, isNull);

      final CardBlock resource = _only('<Resource label="Guide" />');
      expect(resource.kind, CardKind.resource);
      expect(resource.label, 'Guide');
      expect(resource.icon, isNotNull);
    });

    test('steps', () {
      final GroupBlock steps = _only('''
<Steps>
  <Step title="Install">Run it.</Step>
  <Step title="Start">Watch it.</Step>
</Steps>
''');
      expect(
        steps.children.cast<StepBlock>().map((StepBlock step) => step.title),
        <String>['Install', 'Start'],
      );
    });

    test('disclosures', () {
      final DisclosureBlock closed = _only('<Accordion title="A" />');
      expect(closed.kind, DisclosureKind.accordion);
      expect(closed.initiallyOpen, isFalse);
      expect(
        _only<DisclosureBlock>('<Accordion open />').initiallyOpen,
        isTrue,
      );

      final DisclosureBlock open = _only('<Expandable defaultOpen={true} />');
      expect(open.kind, DisclosureKind.expandable);
      expect(open.title, 'Details');
      expect(open.initiallyOpen, isTrue);
    });

    test('banners', () {
      final BannerBlock banner = _only(
        '<Banner title="Read" type="success" href="/read">Text</Banner>',
      );
      expect(banner.title, 'Read');
      expect(banner.tone, Tone.success);
      expect(banner.href, '/read');
      expect(banner.icon, isNot(_only<BannerBlock>('<Banner />').icon));
      expect(_only<BannerBlock>('<Banner icon="rocket" />').icon, _rocket);
    });

    test('panels, views and frames', () {
      final PanelBlock panel = _only('<Panel title="P" icon="rocket" />');
      expect(panel.title, 'P');
      expect(panel.icon, _rocket);
      expect(_only<PanelBlock>('<Panel />').title, isNull);

      final ViewBlock view = _only('<View title="V" icon="box" />');
      expect(view.title, 'V');
      expect(view.icon, _box);

      final FrameBlock frame = _only(
        '<Frame label="L" caption="C">\n  ![Alt](/a.png)\n</Frame>',
      );
      expect(frame.label, 'L');
      expect(frame.caption, 'C');
      expect((frame.children.single as ImageBlock).src, '/a.png');
    });

    test('updates and endpoints', () {
      final UpdateBlock update = _only('<Update date="2026-03-03" />');
      expect(update.label, 'Updated');
      expect(update.date, '2026-03-03');

      final EndpointBlock endpoint = _only(
        '<Endpoint method="post" url="/v1" />',
      );
      expect(endpoint.method, 'POST');
      expect(endpoint.path, '/v1');
      expect(_only<EndpointBlock>('<Endpoint>/v2</Endpoint>').path, '/v2');
    });

    test('fields', () {
      final FieldBlock parameter = _only('<ParamField header="X-Key" />');
      expect(parameter.name, 'X-Key');
      expect(parameter.location, 'header');

      final FieldBlock response = _only(
        '<ResponseField name="items" type="array" required />',
      );
      expect(response.name, 'items');
      expect(response.type, 'array');
      expect(response.isRequired, isTrue);
      expect(response.location, isNull);
    });

    test('trees', () {
      final GroupBlock tree = _only('''
<Tree>
  <Tree.Folder name="config" defaultOpen>
    <Tree.File name="server.yml" />
  </Tree.Folder>
</Tree>
''');
      final TreeFolderBlock folder = tree.children.single as TreeFolderBlock;
      expect(folder.name, 'config');
      expect(folder.initiallyOpen, isTrue);
      expect((folder.children.single as TreeFileBlock).name, 'server.yml');
    });

    test('colors', () {
      final GroupBlock colors = _only('''
<Color>
  <Color.Item label="Primary" value="#3b82f6" />
  <Color.Item hex="#0f08" />
</Color>
''');
      final List<ColorBlock> items = colors.children.cast<ColorBlock>();
      expect(items.first.label, 'Primary');
      expect(items.first.argb, 0xFF3B82F6);
      expect(items.last.label, '#0f08');
      expect(items.last.argb, 0x8800FF00);
      expect(
        () => parseBlocks('<Color.Item value="blue-ish" />'),
        throwsFormatException,
      );
    });

    test('code groups', () {
      final CodeGroupBlock codes = _only('''
<CodeGroup title="Install">
```dart title="main.dart"
final Map<String, int> ports = <String, int>{};

void main() {}
```
```bash
dart run
```
</CodeGroup>
''');
      expect(codes.title, 'Install');
      final List<CodeBlock> blocks = codes.children.cast<CodeBlock>();
      expect(blocks.first.title, 'main.dart');
      expect(blocks.first.language, 'dart');
      expect(
        blocks.first.code,
        'final Map<String, int> ports = <String, int>{};\n\nvoid main() {}',
      );
      expect(blocks.last.code, 'dart run');
    });

    test('components in a line of text', () {
      final BadgeInline badge = _part('Now <Badge color="success">New</Badge>');
      expect(badge.text, 'New');
      expect(badge.tone, Tone.success);
      expect(_part<KbdInline>('Press <Kbd>Esc</Kbd> now').label, 'Esc');
      expect(_part<IconInline>('A <Icon name="rocket" /> b').icon, _rocket);
      final TooltipInline tooltip = _part(
        'See <Tooltip tip="More">**this**</Tooltip>',
      );
      expect(tooltip.tip, 'More');
      expect(tooltip.children.single, isA<StrongInline>());
      final FilePathInline path = _part('In <FilePath path="a.yml" />.');
      expect(path.path, 'a.yml');
      expect(path.icon, isNotEmpty);
    });
  });

  test('goes on after a component that closes itself', () {
    final List<Inline> line = _line(
      'Press <Key label="F3" /> and open <FilePath path="a.yml" />.',
    );
    expect(line.map((Inline inline) => inline.text), <String>[
      'Press ',
      'F3',
      ' and open ',
      'a.yml',
      '.',
    ]);
  });

  test('reads Markdown right below a tag', () {
    final CardBlock card = _only('''
<Card title="One">
  Run `install` **now**.
</Card>
''');
    final ParagraphBlock text = card.children.single as ParagraphBlock;
    expect(text.tight, isTrue);
    expect(text.content.whereType<CodeInline>().single.text, 'install');
    expect(text.content.whereType<StrongInline>().single.text, 'now');

    final StepBlock step = _only('''
<Step title="One">
  First:

    - a
    - b
</Step>
''');
    expect(step.children.last, isA<ListBlock>());
    expect((step.children.last as ListBlock).items, hasLength(2));
  });

  test('reads fences at the indentation of their tag', () {
    final TabsBlock tabs = _only('''
<Tabs>
  <TabItem label="Linux">
    ```bash
    if true; then

      ls
    fi
    ```
  </TabItem>
</Tabs>
''');
    final CodeBlock code = tabs.tabs.single.children.single as CodeBlock;
    expect(code.code, 'if true; then\n\n  ls\nfi');
  });

  test('takes tags in code for text', () {
    final PanelBlock panel = _only('''
<Panel>
Write `<Card>` or:
```html
<Card title="x">
</Card>
```
</Panel>
''');
    expect(panel.children.whereType<CardBlock>(), isEmpty);
    expect(textOfBlocks(panel.children), contains('Write <Card> or:'));
  });

  test('closes a component right after a paragraph', () {
    final List<Block> blocks = parseBlocks('''
<Card title="One">

Inside.
</Card>

After.
''');
    expect(blocks, hasLength(2));
    expect(textOfBlocks(blocks.first.children), 'Inside.');
  });

  test('reads attributes over several lines', () {
    final CardBlock card = _only('''
<Card
  title="One"
  href="/one"
>
Text
</Card>
''');
    expect(card.title, 'One');
    expect(card.href, '/one');
  });

  test('has no links in a component that is a link', () {
    final CardBlock card = _only(
      '<Card href="/one">\nSee [two](/two).\n</Card>',
    );
    expect(
      (card.children.single as ParagraphBlock).content.whereType<LinkInline>(),
      isEmpty,
    );
    expect(textOfBlocks(card.children), 'See two.');
    final CardBlock plain = _only('<Card>\nSee [two](/two).\n</Card>');
    expect(
      (plain.children.single as ParagraphBlock).content.whereType<LinkInline>(),
      hasLength(1),
    );
  });

  test('keeps the space between text and what stands in it', () {
    expect(
      Inline.textOf(_line('One <Badge>two</Badge> three.')),
      'One two three.',
    );
  });

  test('rejects a tone that it does not know', () {
    for (final String markdown in <String>[
      '<Banner type="dangerous" />',
      '<Badge color="blue">x</Badge>',
    ]) {
      expect(() => parseBlocks(markdown), throwsFormatException);
    }
  });

  test('rejects an icon that it does not know', () {
    for (final String markdown in <String>[
      '<Card icon="rockett" />',
      '<Panel icon="rockett" />',
      'Text <Icon name="rockett" />',
      '<FilePath path="a" icon="rockett" />',
    ]) {
      expect(
        () => parseBlocks(markdown),
        throwsA(
          isA<FormatException>().having(
            (FormatException error) => error.message,
            'message',
            contains('Unknown icon "rockett"'),
          ),
        ),
        reason: markdown,
      );
    }
  });

  test('the contents list leaves out headings that a reader folds away', () {
    final List<Block> blocks = parseBlocks('''
## Shown

<Tabs>
  <TabItem label="A">

  ## In a tab

  </TabItem>
</Tabs>

<Accordion title="B">

### In a fold

</Accordion>

<Panel title="C">

### In a panel

</Panel>
''');
    final ContentsEntry entry = contentsOf(blocks).single;
    expect(entry.title, 'Shown');
    expect(entry.children.map((ContentsEntry child) => child.title), <String>[
      'In a panel',
    ]);
  });
}
