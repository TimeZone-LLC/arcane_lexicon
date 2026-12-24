import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:test/test.dart';

T _only<T extends Block>(String markdown) => parseBlocks(markdown).single as T;

void main() {
  test('keeps language, title and attributes of a fence', () {
    final CodeBlock code = _only('''
```yaml title="config/server.yml" {2-3} wrap mode='a b'
motd: "A  server"

```
''');
    expect(code.code, 'motd: "A  server"\n');
    expect(code.language, 'yaml');
    expect(code.title, 'config/server.yml');
    expect(code.attributes, <String, String>{
      'title': 'config/server.yml',
      '{2-3}': '',
      'wrap': '',
      'mode': 'a b',
    });
  });

  test('has no language for a bare fence', () {
    final CodeBlock code = _only('```\ntext\n```');
    expect(code.language, isNull);
    expect(code.spans.single.text, 'text');
    expect(code.spans.single.kinds, isEmpty);
  });

  test('knows the meaning of each piece of code', () {
    final CodeBlock code = _only('```yaml\nport: 25565\n\n# end\n```');
    expect(code.code, 'port: 25565\n\n# end');
    expect(
      <(String, TokenKind?)>[
        for (final CodeSpan span in code.spans) (span.text, span.kind),
      ],
      <(String, TokenKind?)>[
        ('port:', TokenKind.attr),
        (' ', null),
        ('25565', TokenKind.number),
        ('\n\n', null),
        ('# end', TokenKind.comment),
      ],
    );
    expect(_only<CodeBlock>('```yaml\n```').spans, isEmpty);
  });

  test('tells list kinds and spacing apart', () {
    final ListBlock tight = _only('- a\n- b');
    expect(tight.kind, ListKind.bullet);
    expect(tight.tight, isTrue);

    final ListBlock loose = _only('4. a\n\n5. b');
    expect(loose.kind, ListKind.numbered);
    expect(loose.start, 4);
    expect(loose.tight, isFalse);

    final ListBlock tasks = _only('- [x] done\n- [ ] open\n- plain');
    expect(tasks.kind, ListKind.task);
    expect(tasks.items.map((ListItem item) => item.checked), <bool?>[
      true,
      false,
      null,
    ]);
  });

  test('has one alignment per table column', () {
    final TableBlock table = _only('''
| a | b | c | d |
| :- | :-: | -: | - |
| 1 | 2 |
''');
    expect(table.alignments, <ColumnAlignment>[
      ColumnAlignment.left,
      ColumnAlignment.center,
      ColumnAlignment.right,
      ColumnAlignment.none,
    ]);
    expect(table.rows.single.map((TableCell cell) => cell.text), <String>[
      '1',
      '2',
      '',
      '',
    ]);
  });

  test('names an alert after its kind unless the author does', () {
    final AlertBlock plain = _only('> [!WARNING]\n> Careful.');
    expect(plain.kind, AlertKind.warning);
    expect(plain.title, isNull);
    expect(plain.label, 'Warning');

    final AlertBlock titled = _only('> [!TIP] Save first\n> Then stop.');
    expect(titled.title, 'Save first');
    expect(titled.label, 'Save first');
    expect(textOfBlocks(titled.children), 'Then stop.');

    final AlertBlock tag = _only('<Info>\nText\n</Info>');
    expect(tag.kind, AlertKind.note);
    expect(tag.label, 'Info');
  });

  test('gives a paragraph with nothing but an image as an image', () {
    final ImageBlock image = _only('![Alt text](/a.png "Title")');
    expect(image.src, '/a.png');
    expect(image.alt, 'Alt text');
    expect(image.title, 'Title');

    final ImageBlock sized = _only('<img src="/b.png" width="320">');
    expect(sized.attributes, <String, String>{'width': '320'});
  });

  test('links headings of levels 2 and 3', () {
    final List<Block> blocks = parseBlocks(
      '# One\n## Two\n### Three\n#### Four',
    );
    expect(
      blocks.map((Block block) => (block as HeadingBlock).isLinkable),
      <bool>[false, true, true, false],
    );
  });

  test('decodes entities in link addresses once', () {
    final ParagraphBlock text = _only('<https://example.org/?a=1&b=2>');
    final LinkInline link = text.content.single as LinkInline;
    expect(link.href, 'https://example.org/?a=1&b=2');
    expect(link.text, 'https://example.org/?a=1&b=2');
    expect(link.isExternal, isTrue);
  });

  test('opens the tab that the default value names', () {
    final TabsBlock tabs = _only('''
<Tabs defaultValue="b">
<TabItem label="First" value="a">

One

</TabItem>
<TabItem label="Second" value="b">

Two

</TabItem>
</Tabs>
''');
    expect(tabs.tabs.map((TabItem tab) => tab.label), <String>[
      'First',
      'Second',
    ]);
    expect(tabs.initialIndex, 1);
    expect(textOfBlocks(tabs.tabs.last.children), 'Two');
  });

  test('rejects tabs without items', () {
    expect(() => parseBlocks('<Tabs>\n</Tabs>'), throwsFormatException);
  });

  test('applies attribute defaults of components', () {
    final GroupBlock columns = _only('<Columns>\n</Columns>');
    expect(columns.kind, GroupKind.columns);
    expect(columns.columns, 2);

    final CardBlock card = _only('<Card>\n</Card>');
    expect(card.title, 'Card');
    expect(card.href, isNull);

    final BannerBlock banner = _only('<Banner type="danger">\n</Banner>');
    expect(banner.title, 'Notice');
    expect(banner.tone, Tone.danger);

    final FieldBlock field = _only('<ParamField body="name" required />');
    expect(field.name, 'name');
    expect(field.location, 'body');
    expect(field.type, 'string');
    expect(field.isRequired, isTrue);
  });

  test('keeps unknown components with their attributes and content', () {
    final HtmlBlock block = _only('''
<ServerStatus server="survival" compact>

Child **text**

</ServerStatus>
''');
    expect(block.tag, 'ServerStatus');
    expect(block.attributes, <String, String>{
      'server': 'survival',
      'compact': '',
    });
    expect(textOfBlocks(block.children), 'Child text');
  });

  test('separates a component from the text around it', () {
    final List<Block> blocks = parseBlocks('<Note>One line.</Note> After.');
    expect(blocks.first, isA<AlertBlock>());
    expect((blocks.last as ParagraphBlock).content.single.text, 'After.');
  });

  test('drops comments', () {
    expect(parseBlocks('<!-- hidden -->\n\n<!--\n\nmore\n\n-->'), isEmpty);
  });
}
