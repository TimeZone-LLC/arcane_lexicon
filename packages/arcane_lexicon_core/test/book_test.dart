import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:test/test.dart';

LexiconPage _page(
  String route, {
  String? title,
  String? description,
  bool isIndex = false,
  bool landing = false,
  bool? pageNav,
}) => LexiconPage(
  route: route,
  title: title ?? 'Page $route',
  description: description,
  isIndex: isIndex,
  landing: landing,
  pageNav: pageNav,
);

LexiconBook _book() => LexiconBook(
  NavTree(
    pages: <LexiconPage>[
      _page('/', title: 'Site', isIndex: true, landing: true),
      _page('/about'),
    ],
    sections: <NavSection>[
      NavSection(
        route: '/guide',
        title: 'Guide',
        pages: <LexiconPage>[
          _page('/guide', description: 'All guides', isIndex: true),
          _page('/guide/one'),
        ],
        sections: <NavSection>[
          NavSection(
            route: '/guide/deep',
            title: 'Deep Down',
            pages: <LexiconPage>[_page('/guide/deep/two', pageNav: false)],
          ),
        ],
      ),
      NavSection(
        route: '/games',
        title: 'Games',
        collapsed: false,
        sections: <NavSection>[
          NavSection(
            route: '/games/cubes',
            title: 'Cubes',
            pages: <LexiconPage>[
              _page('/games/cubes', isIndex: true),
              for (int number = 1; number <= 5; number++)
                _page('/games/cubes/$number', title: 'Cube $number'),
            ],
          ),
        ],
      ),
    ],
  ),
);

void main() {
  final LexiconBook book = _book();

  test('lists pages in reading order', () {
    expect(book.pages.map((LexiconPage page) => page.route).take(5), <String>[
      '/',
      '/about',
      '/guide',
      '/guide/one',
      '/guide/deep/two',
    ]);
  });

  test('rejects duplicate routes', () {
    expect(
      () =>
          LexiconBook(NavTree(pages: <LexiconPage>[_page('/a'), _page('/a')])),
      throwsArgumentError,
    );
  });

  test('finds the way from the home page', () {
    List<(String, String?)> crumbs(String route) => <(String, String?)>[
      for (final Breadcrumb crumb in book.breadcrumbs(book.page(route)!))
        (crumb.label, crumb.route),
    ];
    expect(crumbs('/'), isEmpty);
    expect(crumbs('/guide'), <(String, String?)>[
      ('Home', '/'),
      ('Page /guide', null),
    ]);
    expect(crumbs('/guide/deep/two'), <(String, String?)>[
      ('Home', '/'),
      ('Guide', '/guide'),
      ('Deep Down', '/guide/deep/two'),
      ('Page /guide/deep/two', null),
    ]);
  });

  test('leads into a section without a page of its own by its first page', () {
    expect(book.section('/guide')!.entry, '/guide');
    expect(book.section('/guide/deep')!.entry, '/guide/deep/two');
    expect(book.section('/games')!.entry, '/games/cubes');
    final [SectionSummary guide, SectionSummary games] = book.sectionIndex;
    expect(guide.links.last.route, '/guide/deep/two');
    expect(games.route, '/games/cubes');
  });

  test('finds the pages before and after a page', () {
    final LexiconPage first = book.pages.first;
    final LexiconPage last = book.pages.last;
    expect(book.neighbors(first).previous, isNull);
    expect(book.neighbors(first).next, book.page('/about'));
    expect(book.neighbors(last).next, isNull);
    expect(
      book.neighbors(book.page('/guide/one')!).next,
      book.page('/guide/deep/two'),
    );
  });

  test('lets a page decide about its page navigation', () {
    expect(book.page('/')!.showsPageNav(), isFalse);
    expect(book.page('/about')!.showsPageNav(), isTrue);
    expect(book.page('/about')!.showsPageNav(siteDefault: false), isFalse);
    expect(book.page('/guide/deep/two')!.showsPageNav(), isFalse);
  });

  test('opens the sections around the current page', () {
    final NavSection guide = book.section('/guide')!;
    expect(guide.isOpenFor('/guide'), isTrue);
    expect(guide.isOpenFor('/guide/deep/two'), isTrue);
    expect(guide.isOpenFor('/guidelines'), isFalse);
    expect(book.section('/games')!.isOpenFor('/about'), isTrue);
  });

  test('labels index pages by their role', () {
    final NavSection guide = book.section('/guide')!;
    expect(book.nav.labelOf(book.page('/')!), 'Home');
    expect(guide.labelOf(guide.index!), 'Overview');
    expect(guide.semanticLabelOf(guide.index!), 'Guide overview');
    expect(guide.labelOf(guide.pages.last), 'Page /guide/one');
    expect(guide.semanticLabelOf(guide.pages.last), isNull);
  });

  test('summarizes top-level sections', () {
    final [SectionSummary guide, SectionSummary games] = book.sectionIndex;
    expect(guide.title, 'Guide');
    expect(guide.description, 'All guides');
    expect(guide.countLabel, '2 guides');
    expect(
      guide.links.map((SectionLink link) => (link.label, link.countLabel)),
      <(String, String?)>[('Page /guide/one', null), ('Deep Down', '1 guide')],
    );
    expect(games.countLabel, '5 guides');
    expect(games.links.map((SectionLink link) => link.label), <String>[
      'Cube 1',
      'Cube 2',
      'Cube 3',
      'Cube 4',
      'All 5 Cubes guides',
    ]);
    expect(games.links.last.route, '/games/cubes');
  });

  test('searches by section and route order', () {
    expect(
      book.searchIndex.map((SearchEntry entry) => entry.route),
      orderedEquals(
        book.pages.map((LexiconPage page) => page.route).toList()..sort(),
      ),
    );
    expect(book.searchIndex.first.category, 'General');
    final SearchEntry cube = book.search('cube 3').single;
    expect(cube.route, '/games/cubes/3');
    expect(cube.category, 'Cubes');
  });

  group('resolves', () {
    String? target(String from, String href, {String basePath = ''}) =>
        book.resolve(book.page(from)!, href, basePath: basePath)?.route;

    test('site paths', () {
      expect(target('/about', '/guide/one'), '/guide/one');
      expect(target('/about', '/guide/'), '/guide');
      expect(target('/about', '/guide/index.md'), '/guide');
      expect(target('/about', '/guide/one.html?x=1#part'), '/guide/one');
      expect(target('/guide/one', '/'), '/');
    });

    test('paths below a base path', () {
      expect(target('/about', '/docs/guide', basePath: '/docs'), '/guide');
      expect(target('/about', '/docs', basePath: '/docs'), '/');
      expect(target('/about', '/guide', basePath: '/docs'), '/guide');
      expect(target('/about', '/a/b/guide', basePath: '/a/b'), '/guide');
    });

    test('relative paths from the folder of the page', () {
      expect(target('/guide/one', 'deep/two.md'), '/guide/deep/two');
      expect(target('/guide', 'one.md'), '/guide/one');
      expect(target('/guide/deep/two', '../one'), '/guide/one');
      expect(target('/guide/deep/two', '../../about.md'), '/about');
      expect(target('/guide/one', './index.md'), '/guide');
      expect(target('/', 'about'), '/about');
      expect(target('/about', 'guide'), '/guide');
    });

    test('fragments to the page itself', () {
      expect(target('/guide/one', '#part'), '/guide/one');
    });

    test('nothing for other addresses', () {
      expect(target('/about', 'https://example.org/guide'), isNull);
      expect(target('/about', '//example.org/guide'), isNull);
      expect(target('/about', 'mailto:a@example.org'), isNull);
      expect(target('/about', '/unknown'), isNull);
      expect(target('/about', '../../guide'), isNull);
      expect(target('/about', '/guide%2Fone'), isNull);
      expect(target('/about', '/%ff'), isNull);
      expect(target('/about', 'http://['), isNull);
    });
  });
}
