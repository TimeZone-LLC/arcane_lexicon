import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:arcane_ui/arcane_ui.dart';

/// A small site about bees, for the server and the browser alike.
LexiconSite sampleSite({String basePath = '', bool pageNav = true}) =>
    LexiconSite(
      name: 'Hive Guide',
      look: LexiconLook(
        colors: const LexiconColors(
          page: Color(0xFFFFFFFF),
          surface: Color(0xFFF4F4F4),
          raised: Color(0xFFE8E8E8),
          line: Color(0xFFDDDDDD),
          lineStrong: Color(0xFFBBBBBB),
          controlLine: Color(0xFF777777),
          text: Color(0xFF111111),
          muted: Color(0xFF555555),
          accent: Color(0xFF8A5A00),
          accentText: Color(0xFF7A4F00),
          selection: Color(0xFFFFE0A0),
        ),
        fonts: const LexiconFonts(
          body: <String>['Arial', 'sans-serif'],
          heading: <String>['Arial', 'sans-serif'],
        ),
        dark: false,
      ),
      links: const <SiteLink>[
        SiteLink('Shop', 'https://shop.example.com'),
        SiteLink('Forum', 'https://forum.example.com', newTab: true),
      ],
      footerText: 'Notes from the apiary.',
      copyright: 'Copyright 2026 Hive Guide.',
      basePath: basePath,
      pageNav: pageNav,
    );

LexiconPage samplePage(
  String route,
  String title,
  String markdown, {
  String? description,
  String? excerpt,
  String? author,
  String? updated,
  bool isIndex = false,
  bool landing = false,
  bool? pageNav,
}) => LexiconPage(
  route: route,
  title: title,
  description: description,
  excerpt: excerpt,
  author: author,
  updated: updated,
  isIndex: isIndex,
  landing: landing,
  pageNav: pageNav,
  content: encodeBlocks(parseBlocks(markdown)),
);

/// How many pages the section Plants has. They do not fit into the sidebar.
const int plantCount = 40;

/// Text that would end or hide the script element around it.
const String hostileText = 'Both </script> and <!--<script> stay text.';

LexiconBook sampleBook({String? rootTitle}) => LexiconBook(
  NavTree(
    title: rootTitle,
    pages: <LexiconPage>[
      samplePage(
        '/',
        'Hive Guide',
        '# Keep bees\n\nAll about hives.\n\n<SectionIndex />',
        isIndex: true,
        landing: true,
      ),
      samplePage('/changes', 'Changes', 'Nothing has changed yet.'),
    ],
    sections: <NavSection>[
      NavSection(
        route: '/guide',
        title: 'Guide',
        collapsed: false,
        pages: <LexiconPage>[
          samplePage(
            '/guide',
            'Guide',
            'Start with [the box](install.md#the-stand).',
            description: 'First steps with a hive',
            isIndex: true,
          ),
          samplePage(
            '/guide/install',
            'Set up a hive',
            _install,
            description: 'Place the box and move the bees in',
            excerpt: 'Level ground keeps the comb straight.',
            author: 'Ada Berg',
            updated: '2026-03-01',
          ),
          samplePage('/guide/inspect', 'Inspect a hive', _inspect),
          samplePage('/guide/größe', 'Größe', 'Room for ten frames.'),
        ],
        sections: <NavSection>[
          NavSection(
            route: '/guide/tools',
            title: 'Tools',
            pages: <LexiconPage>[
              samplePage(
                '/guide/tools/smoker',
                'Smoker',
                'Cool smoke calms bees.',
                pageNav: false,
              ),
              samplePage('/guide/tools/scale', 'Hive scale', _scale),
            ],
          ),
        ],
      ),
      NavSection(
        route: '/reference',
        title: 'Reference',
        pages: <LexiconPage>[
          samplePage(
            '/reference',
            'Reference',
            '# Look things up\n\n## All at once\n\n${_words * 9}',
            isIndex: true,
            landing: true,
          ),
          samplePage('/reference/blocks', 'Blocks', _blocks),
          samplePage(
            '/reference/markup',
            'Raw </script> markup',
            '`$hostileText`\n\n```html\n$hostileText\n```',
            description: hostileText,
          ),
          samplePage('/reference/terms', 'Terms', _terms),
        ],
      ),
      NavSection(
        route: '/plants',
        title: 'Plants',
        pages: <LexiconPage>[
          for (int number = 1; number <= plantCount; number++)
            samplePage('/plants/$number', 'Plant $number', 'Bees visit it.'),
        ],
      ),
    ],
  ),
);

const String _install = '''
Pick a dry place.

## The stand

Keep the box off the ground.

### Level it

Use a spirit level.

## The bees

Move them in at dusk.
''';

const String _words = 'Look at one frame after the other. ';

String _paragraphs(int count) =>
    List<String>.filled(count, _words).join('\n\n');

/// Its last headings never reach the top of the window, and one heading
/// follows another without text between them.
final String _inspect =
    '''
## Before you open it

${_paragraphs(25)}

## The frames

### Brood

${_paragraphs(25)}

### Honey

${_paragraphs(25)}

## Close the hive

Put the lid back.

## Take notes

Write down the date.
''';

/// More headings than the contents list can show at once.
final String _terms = <String>[
  for (int number = 1; number <= plantCount; number++)
    '## Term $number\n\n${_paragraphs(8)}',
].join('\n\n');

const String _scale = '''
```bash
# Read the scale
hive weigh --unit "kg"
```

```
plain text
```
''';

const String _blocks = '''
## Lists

- Box
  - Frame
    - Comb
- Lid

4. Smoke
5. Open

## Tables

| Month | Bees | Honey |
|:------|:----:|------:|
| May | 30000 | 4 kg |
| July | 60000 | 12 kg |

## Alerts

> [!NOTE]
> Bees fly at noon.

> [!WARNING] Stings
> Wear a veil.

## Links

See [the shop](https://shop.example.com "Buy a box"), [the stand](/guide/install#the-stand)
and [below](#alerts).

> A swarm in May is worth a load of hay.

---

Some **bold**, *slanted*, ~~old~~ and `typed` words.

![A comb](/comb.png)

## Same page?

Yes.

```js
const label = `Hive \${this.weight} kg`;
```
''';
