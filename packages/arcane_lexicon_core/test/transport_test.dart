import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:test/test.dart';

import 'support/same_book.dart';

final NavTree _nav = NavTree(
  title: 'Docs',
  pages: <LexiconPage>[
    LexiconPage(route: '/', title: 'Site', isIndex: true, landing: true),
  ],
  sections: <NavSection>[
    NavSection(
      route: '/guide',
      title: 'Guide',
      icon: 'book',
      collapsed: false,
      pages: <LexiconPage>[
        LexiconPage(
          route: '/guide/one',
          title: 'One "quoted"',
          description: 'First',
          icon: 'server',
          author: 'Ann',
          date: '2026-01-02',
          updated: '2026-02-03',
          component: 'demo',
          tags: const <String>['a', 'b'],
          pageNav: false,
          readingTime: 4,
          excerpt: 'Left out',
          content: '[[0]]',
        ),
      ],
      sections: <NavSection>[
        NavSection(
          route: '/guide/deep',
          title: 'Deep',
          pages: <LexiconPage>[
            LexiconPage(route: '/guide/deep/two', title: 'Two', pageNav: true),
          ],
        ),
      ],
    ),
  ],
);

const String _json =
    '{"t":"Docs",'
    '"p":[{"r":"/","t":"Site","x":1,"l":1}],'
    '"s":[{"r":"/guide","t":"Guide","i":"book","o":1,'
    '"p":[{"r":"/guide/one","t":"One \\"quoted\\"","d":"First","i":"server",'
    '"a":"Ann","e":"2026-01-02","u":"2026-02-03","c":"demo","g":["a","b"],'
    '"n":0,"m":4}],'
    '"s":[{"r":"/guide/deep","t":"Deep",'
    '"p":[{"r":"/guide/deep/two","t":"Two","n":1}]}]}]}';

void main() {
  test('writes navigation without defaults, content and excerpts', () {
    expect(encodeNav(_nav), _json);
    expect(encodeNav(const NavTree()), '{}');
  });

  test('reads every detail of navigation back', () {
    final NavTree nav = decodeNav(_json);
    expect(encodeNav(nav), _json);

    final NavSection guide = nav.sections.single;
    expect(guide.icon, 'book');
    expect(guide.collapsed, isFalse);
    expect(guide.sections.single.collapsed, isTrue);

    final LexiconPage page = guide.pages.single;
    expect(page.title, 'One "quoted"');
    expect(page.description, 'First');
    expect(page.icon, 'server');
    expect(page.author, 'Ann');
    expect(page.date, '2026-01-02');
    expect(page.updated, '2026-02-03');
    expect(page.component, 'demo');
    expect(page.tags, <String>['a', 'b']);
    expect(page.pageNav, isFalse);
    expect(page.readingTime, 4);
    expect(page.excerpt, isNull);
    expect(page.blocks, isEmpty);

    final LexiconPage home = nav.pages.single;
    expect(home.isIndex, isTrue);
    expect(home.landing, isTrue);
    expect(home.pageNav, isNull);
    expect(home.readingTime, 1);
    expect(home.tags, isEmpty);
    expect(nav.allPages.last.pageNav, isTrue);

    expectSameNavigation(LexiconBook(nav), LexiconBook(_nav));
  });

  test('reads an empty tree', () {
    final NavTree nav = decodeNav('{}');
    expect(nav.title, isNull);
    expect(nav.allPages, isEmpty);
  });

  test('replaces only the content of a page', () {
    final LexiconBook book = LexiconBook(_nav);
    final LexiconPage page = book.page('/guide/one')!;
    final LexiconPage other = page.withContent('[]');
    expect(other.content, '[]');
    expect(other.excerpt, page.excerpt);
    expect(
      encodeNav(NavTree(pages: <LexiconPage>[other])),
      encodeNav(NavTree(pages: <LexiconPage>[page])),
    );
    expect(book.neighbors(other).previous?.route, '/');
    expect(book.neighbors(other).next?.route, '/guide/deep/two');
  });

  group('search index', () {
    const String json =
        '{"version":1,"count":2,"entries":['
        '{"title":"Site","path":"/","category":"General"},'
        '{"title":"One","path":"/one","category":"Guide",'
        '"description":"First","excerpt":"Text"}]}';

    test('is written in the format of the site file', () {
      expect(
        encodeSearchIndex(<SearchEntry>[
          SearchEntry(title: 'Site', route: '/', category: 'General'),
          SearchEntry(
            title: 'One',
            route: '/one',
            category: 'Guide',
            description: 'First',
            excerpt: 'Text',
          ),
        ]),
        json,
      );
    });

    test('is read back and ignores other keys', () {
      expect(encodeSearchIndex(decodeSearchIndex(json)), json);
      final SearchEntry entry = decodeSearchIndex(
        '{"version":1,"count":1,"entries":[{"title":"A","path":"/a",'
        '"category":"B","icon":"server"}]}',
      ).single;
      expect(entry.title, 'A');
      expect(entry.route, '/a');
      expect(entry.category, 'B');
      expect(entry.description, isNull);
      expect(entry.excerpt, isNull);
    });
  });
}
