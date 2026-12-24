@TestOn('vm')
library;

import 'dart:convert';

import 'package:arcane_lexicon/server.dart';
import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr/dom.dart' show link;
import 'package:jaspr/server.dart' show Component;
import 'package:jaspr_test/server_test.dart';

import 'support/sample_site.dart';

const SiteHead _head = SiteHead(
  origin: 'https://hive.example.com',
  description: 'How to keep bees.',
  socialImage: '/preview.png',
  themeColor: '#ffaa00',
  preloadFonts: <String>['/text.woff2'],
  children: <Component>[link(rel: 'icon', href: '/icon.png')],
);

Future<DocumentResponse> _request(
  ServerTester tester,
  String address, {
  LexiconSite? site,
  LexiconBook? book,
}) {
  tester.pumpComponent(
    LexiconPages(
      site: site ?? sampleSite(),
      book: book ?? sampleBook(),
      head: _head,
    ),
  );
  return tester.request(address);
}

Future<html.Document> _open(
  ServerTester tester,
  String address, {
  LexiconSite? site,
  LexiconBook? book,
}) async => (await _request(tester, address, site: site, book: book)).document!;

/// The text of [root] as a reader sees it.
String _text(html.Element root) =>
    root.text.replaceAll(RegExp(r'\s+'), ' ').trim();

List<String> _texts(List<html.Element> elements) => <String>[
  for (final html.Element element in elements) _text(element),
];

html.Element _landmark(html.Document page, String label) =>
    page.querySelectorAll('nav[aria-label="$label"]').single;

/// The name of each link in [root] with its address.
Map<String, String> _links(html.Element root) => <String, String>{
  for (final html.Element link in root.querySelectorAll('a[href]'))
    link.attributes['aria-label'] ?? _text(link): link.attributes['href']!,
};

/// What the head says about the page, by name.
Map<String, String> _tags(html.Document page) => <String, String>{
  for (final html.Element tag in page.querySelectorAll('head > meta'))
    if (tag.attributes['name'] ?? tag.attributes['property']
        case final String name)
      name: tag.attributes['content']!,
};

List<String?> _addresses(html.Document page, String relation) => <String?>[
  for (final html.Element link in page.querySelectorAll(
    'head > link[rel="$relation"]',
  ))
    link.attributes['href'],
];

html.Element _main(html.Document page) => page.querySelectorAll('main').single;

String _css(html.Document page) => <String>[
  for (final html.Element sheet in page.querySelectorAll('style')) sheet.text,
].join();

/// The text of the box right after the heading [title].
html.Element _after(html.Document page, String title) {
  html.Element box = page
      .querySelectorAll('h2')
      .singleWhere((html.Element heading) => _text(heading) == title);
  while (box.nextElementSibling == null || box.localName == 'h2') {
    if (box.localName != 'h2') break;
    box = box.parent!;
  }
  return box.nextElementSibling!;
}

void main() {
  group('the head', () {
    testServer('describes the start page as a website', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/');
      expect(page.documentElement!.attributes['lang'], 'en');
      expect(page.querySelectorAll('title').single.text, 'Hive Guide');
      expect(_addresses(page, 'canonical'), <String>[
        'https://hive.example.com/',
      ]);
      expect(_tags(page), <String, String>{
        'viewport': 'width=device-width, initial-scale=1.0',
        'description': 'How to keep bees.',
        'og:type': 'website',
        'og:site_name': 'Hive Guide',
        'og:title': 'Hive Guide',
        'og:description': 'How to keep bees.',
        'og:url': 'https://hive.example.com/',
        'og:image': 'https://hive.example.com/preview.png',
        'twitter:card': 'summary',
        'theme-color': '#ffaa00',
      });
    });

    testServer('describes an inner page in its own words', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/install');
      const String title = 'Set up a hive - Hive Guide';
      const String description = 'Place the box and move the bees in';
      const String address = 'https://hive.example.com/guide/install';
      expect(page.querySelectorAll('title').single.text, title);
      expect(_addresses(page, 'canonical'), <String>[address]);
      expect(
        _tags(page),
        allOf(<Matcher>[
          containsPair('description', description),
          containsPair('og:type', 'article'),
          containsPair('og:site_name', 'Hive Guide'),
          containsPair('og:title', title),
          containsPair('og:description', description),
          containsPair('og:url', address),
          containsPair('twitter:card', 'summary'),
        ]),
      );
    });

    testServer('falls back to the description of the site', (
      ServerTester tester,
    ) async {
      final Map<String, String> tags = _tags(await _open(tester, '/changes'));
      expect(tags['description'], 'How to keep bees.');
      expect(tags['og:description'], 'How to keep bees.');
    });

    testServer('loads fonts early, icons and the browser app', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/');
      final html.Element font = page
          .querySelectorAll('head > link[rel="preload"]')
          .single;
      expect(font.attributes['href'], '/text.woff2');
      expect(font.attributes['as'], 'font');
      expect(font.attributes, contains('crossorigin'));
      expect(_addresses(page, 'icon'), <String>['/icon.png']);
      final html.Element script = page.querySelector('head > script[src]')!;
      expect(script.attributes['src'], 'main.client.dart.js');
      expect(script.attributes, contains('defer'));
      expect(page.querySelector('base')!.attributes['href'], '/');
    });
  });

  group('the landmarks', () {
    testServer('surround one main part', (ServerTester tester) async {
      final html.Document page = await _open(tester, '/guide/install');
      expect(page.querySelectorAll('main'), hasLength(1));
      expect(page.querySelectorAll('header'), hasLength(1));
      expect(page.querySelectorAll('footer'), hasLength(1));
      expect(page.querySelectorAll('h1').map(_text), <String>['Set up a hive']);
      expect(
        <String?>[
          for (final html.Element nav in page.querySelectorAll('nav'))
            nav.attributes['aria-label'],
        ],
        <String>[
          'Site',
          'Documentation',
          'Breadcrumb',
          'Previous and next page',
          'On this page',
          'Footer',
        ],
      );
      final html.Element skip = page.querySelectorAll('body a').first;
      expect(_text(skip), 'Skip to content');
      final Uri target = Uri.parse(skip.attributes['href']!);
      expect(target.path, '/guide/install');
      expect(
        Uri.decodeComponent(target.fragment),
        _main(page).attributes['id'],
      );
    });

    testServer('list every page and mark the current one', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/install');
      final html.Element nav = _landmark(page, 'Documentation');
      final Map<String, String> links = _links(nav);
      expect(links, hasLength(sampleBook().pages.length));
      expect(
        links,
        allOf(<Matcher>[
          containsPair('Home', '/'),
          containsPair('Changes', '/changes'),
          containsPair('Guide overview', '/guide'),
          containsPair('Set up a hive', '/guide/install'),
          containsPair('Hive scale', '/guide/tools/scale'),
        ]),
      );
      expect(_texts(nav.querySelectorAll('[aria-current="page"]')), <String>[
        'Set up a hive',
      ]);
      expect(_texts(nav.querySelectorAll('summary')), <String>[
        'Guide',
        'Tools',
        'Reference',
        'Plants',
      ]);
    });

    testServer('show the pages around the current one unfolded', (
      ServerTester tester,
    ) async {
      List<String> open(html.Document page) => _texts(
        _landmark(
          page,
          'Documentation',
        ).querySelectorAll('details[open] > summary'),
      );
      expect(open(await _open(tester, '/')), <String>['Guide']);
      expect(open(await _open(tester, '/guide/tools/scale')), <String>[
        'Guide',
        'Tools',
      ]);
      expect(open(await _open(tester, '/reference/terms')), <String>[
        'Guide',
        'Reference',
      ]);
    });

    testServer('can put the first pages under a title', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(
        tester,
        '/',
        book: sampleBook(rootTitle: 'Start'),
      );
      final html.Element start = _landmark(
        page,
        'Documentation',
      ).querySelector('details')!;
      expect(start.attributes, contains('open'));
      expect(_text(start.querySelector('summary')!), 'Start');
      expect(_links(start), <String, String>{
        'Home': '/',
        'Changes': '/changes',
      });
    });

    testServer('lead back through the breadcrumbs', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/tools/scale');
      final html.Element crumbs = _landmark(page, 'Breadcrumb');
      expect(_links(crumbs), <String, String>{
        'Home': '/',
        'Guide': '/guide',
        'Tools': '/guide/tools/smoker',
      });
      expect(
        _text(crumbs.querySelectorAll('[aria-current="page"]').single),
        'Hive scale',
      );
    });

    testServer('list the headings of the page', (ServerTester tester) async {
      final html.Document page = await _open(tester, '/guide/install');
      final html.Element contents = _landmark(page, 'On this page');
      expect(_links(contents), <String, String>{
        'The stand': '/guide/install#the-stand',
        'Level it': '/guide/install#level-it',
        'The bees': '/guide/install#the-bees',
      });
      expect(
        contents.querySelectorAll('[aria-current]'),
        isEmpty,
        reason: 'only a window knows where the reader is',
      );
    });

    testServer('list the headings of a landing page too', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/reference');
      expect(_links(_landmark(page, 'On this page')), <String, String>{
        'All at once': '/reference#all-at-once',
      });
    });

    testServer('connect the headings of a page, but not a single one', (
      ServerTester tester,
    ) async {
      Future<int> lines(String address) async => _landmark(
        await _open(tester, address),
        'On this page',
      ).querySelectorAll('[aria-hidden="true"]').length;
      expect(await lines('/reference'), 0);
      expect(await lines('/guide/install'), 3 * 2);
    });

    testServer('leave out a contents list without headings', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/changes');
      expect(page.querySelectorAll('nav[aria-label="On this page"]'), isEmpty);
    });

    testServer('lead to the previous and the next page', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/install');
      final html.Element around = _landmark(page, 'Previous and next page');
      final html.Element previous = around.querySelector('a[rel="prev"]')!;
      final html.Element next = around.querySelector('a[rel="next"]')!;
      expect(previous.attributes['href'], '/guide');
      expect(_text(previous), 'PreviousGuide');
      expect(next.attributes['href'], '/guide/inspect');
      expect(_text(next), 'NextInspect a hive');
    });

    testServer('have one neighbor at each end of the book', (
      ServerTester tester,
    ) async {
      final html.Element last = _landmark(
        await _open(tester, '/plants/$plantCount'),
        'Previous and next page',
      );
      expect(last.querySelectorAll('a[rel="prev"]'), hasLength(1));
      expect(last.querySelectorAll('a[rel="next"]'), isEmpty);
    });

    testServer('leave out the neighbors where the page or site asks for it', (
      ServerTester tester,
    ) async {
      const String neighbors = 'nav[aria-label="Previous and next page"]';
      for (final (String address, LexiconSite site) in <(String, LexiconSite)>[
        ('/', sampleSite()),
        ('/guide/tools/smoker', sampleSite()),
        ('/guide/install', sampleSite(pageNav: false)),
      ]) {
        final html.Document page = await _open(tester, address, site: site);
        expect(page.querySelectorAll(neighbors), isEmpty, reason: address);
      }
    });

    testServer('hold the links and lines of the site', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/changes');
      for (final String label in <String>['Site', 'Footer']) {
        final html.Element nav = _landmark(page, label);
        expect(_links(nav), <String, String>{
          'Shop': 'https://shop.example.com',
          'Forum': 'https://forum.example.com',
        });
        final html.Element forum = nav.querySelectorAll('a').last;
        expect(forum.attributes['target'], '_blank');
        expect(forum.attributes['rel'], contains('noopener'));
      }
      expect(
        _text(page.querySelector('footer')!),
        allOf(
          contains('Notes from the apiary.'),
          contains('Copyright 2026 Hive Guide.'),
        ),
      );
      expect(_links(page.querySelector('header')!)['Hive Guide'], '/');
    });
  });

  group('a page', () {
    testServer('opens with its title and description', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/install');
      final html.Element article = _main(page).querySelector('article')!;
      expect(_text(article.querySelector('h1')!), 'Set up a hive');
      expect(
        _text(article.querySelector('h1')!.nextElementSibling!),
        'Place the box and move the bees in',
      );
      expect(
        _text(article),
        allOf(
          contains('1 min read'),
          contains('Ada Berg'),
          contains('2026-03-01'),
        ),
      );
    });

    testServer('of its own title has no second one', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/');
      expect(_texts(page.querySelectorAll('h1')), <String>['Keep bees']);
      expect(_text(_main(page)), isNot(contains('min read')));
      expect(page.querySelectorAll('nav[aria-label="Breadcrumb"]'), isEmpty);
    });

    testServer('can list the sections', (ServerTester tester) async {
      final html.Document page = await _open(tester, '/');
      final html.Element card = _main(page)
          .querySelectorAll('li')
          .firstWhere(
            (html.Element item) =>
                item.querySelectorAll('h3').map(_text).contains('Guide'),
          );
      expect(_text(card), contains('5 guides'));
      expect(_text(card), contains('First steps with a hive'));
      expect(
        _links(card),
        allOf(
          containsPair('Guide', '/guide'),
          containsPair('Set up a hive', '/guide/install'),
          containsPair('Tools', '/guide/tools/smoker'),
        ),
      );
    });

    testServer('fades the links to the sections under the pointer', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/');
      final String css = _css(page);
      String hovered(html.Element link) => RegExp(
        '\\.${link.className}[^{},]*:hover[^{]*\\{([^}]*)\\}',
      ).allMatches(css).map((RegExpMatch rule) => rule.group(1)!).join(';');
      final html.Element title = _main(page).querySelector('h3 a')!;
      final html.Element link = _main(page).querySelector('li li a')!;
      expect(
        hovered(title),
        allOf(contains('opacity:0.8'), contains('underline')),
      );
      expect(
        hovered(link),
        allOf(contains('opacity:0.8'), isNot(contains('underline'))),
      );
    });

    testServer('travels to the browser as data', (ServerTester tester) async {
      final LexiconBook book = sampleBook();
      for (final String route in <String>[
        '/',
        '/reference/blocks',
        '/reference/markup',
      ]) {
        final html.Document page = await _open(tester, route, book: book);
        final List<html.Element> data = page.querySelectorAll(
          'body > script[type="application/json"]',
        );
        expect(data, hasLength(2));
        expect(encodeNav(decodeNav(data.first.text)), encodeNav(book.nav));
        expect(data.last.attributes['data-route'], route);
        expect(
          jsonDecode(data.last.text),
          jsonDecode(book.page(route)!.content),
        );
      }
    });

    testServer('shows text that looks like the end of a script', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/reference/markup');
      expect(
        page.querySelector('title')!.text,
        'Raw </script> markup - Hive Guide',
      );
      expect(_texts(page.querySelectorAll('h1')), <String>[
        'Raw </script> markup',
      ]);
      expect(_tags(page)['description'], hostileText);
      expect(_text(page.querySelector('pre')!), hostileText);
      expect(
        page.querySelectorAll('footer'),
        hasLength(1),
        reason: 'nothing of the page got lost',
      );
    });
  });

  group('an address', () {
    testServer('without a page answers 404', (ServerTester tester) async {
      for (final String address in <String>[
        '/missing',
        '/guide/missing',
        '/guide/tools',
        '/Guide',
      ]) {
        final DocumentResponse response = await _request(tester, address);
        expect(response.statusCode, 404, reason: address);
        expect(response.body, 'Page not found');
      }
    });

    testServer('may end with a slash', (ServerTester tester) async {
      final html.Document page = await _open(tester, '/guide/install/');
      expect(_texts(page.querySelectorAll('h1')), <String>['Set up a hive']);
      expect(_addresses(page, 'canonical'), <String>[
        'https://hive.example.com/guide/install',
      ]);
    });

    testServer('may have letters beyond ASCII', (ServerTester tester) async {
      final html.Document page = await _open(
        tester,
        '/guide/${Uri.encodeComponent('größe')}',
      );
      expect(_texts(page.querySelectorAll('h1')), <String>['Größe']);
    });
  });

  group('a site in a folder', () {
    final LexiconSite site = sampleSite(basePath: '/docs');

    testServer('has its folder in every address', (ServerTester tester) async {
      final html.Document page = await _open(
        tester,
        '/reference/blocks',
        site: site,
      );
      expect(page.querySelector('base')!.attributes['href'], '/docs/');
      expect(_addresses(page, 'canonical'), <String>[
        'https://hive.example.com/docs/reference/blocks',
      ]);
      expect(
        _tags(page)['og:image'],
        'https://hive.example.com/docs/preview.png',
      );
      expect(_addresses(page, 'preload'), <String>['/docs/text.woff2']);
      final Iterable<String> inside = page
          .querySelectorAll('body a[href]')
          .map((html.Element link) => link.attributes['href']!)
          .where((String href) => !href.startsWith('https://'));
      expect(inside, everyElement(anyOf('/docs', startsWith('/docs/'))));
      expect(
        _links(_main(page)),
        containsPair('the stand', '/docs/guide/install#the-stand'),
      );
      expect(
        _links(_landmark(page, 'Documentation')),
        containsPair('Home', '/docs'),
      );
    });

    testServer('still knows its pages by their routes', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/', site: site);
      expect(_tags(page)['og:type'], 'website');
      expect(_tags(page)['og:url'], 'https://hive.example.com/docs');
      expect(
        page
            .querySelectorAll('body > script[data-route]')
            .single
            .attributes['data-route'],
        '/',
      );
    });
  });

  group('the text', () {
    testServer('has headings with places to link to', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/install');
      final html.Element article = _main(page).querySelector('article')!;
      expect(
        <(String?, String, String?)>[
          for (final html.Element heading in article.querySelectorAll('h2, h3'))
            (heading.localName, _text(heading), heading.attributes['id']),
        ],
        <(String, String, String)>[
          ('h2', 'The stand', 'the-stand'),
          ('h3', 'Level it', 'level-it'),
          ('h2', 'The bees', 'the-bees'),
        ],
      );
      expect(
        _links(article),
        containsPair('Link to section: Level it', '/guide/install#level-it'),
      );
    });

    testServer('has lists in lists', (ServerTester tester) async {
      final html.Document page = await _open(tester, '/reference/blocks');
      final html.Element bullets = _after(page, 'Lists');
      expect(bullets.localName, 'ul');
      expect(bullets.children.map(_text), <String>['BoxFrameComb', 'Lid']);
      expect(_text(bullets.querySelectorAll('ul').last), 'Comb');
      final html.Element numbers = bullets.nextElementSibling!;
      expect(numbers.localName, 'ol');
      expect(
        <String?>[
          for (final html.Element item in numbers.children)
            item.attributes['value'],
        ],
        <String?>['4', null],
      );
    });

    testServer('has tables that keep their columns in line', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/reference/blocks');
      final html.Element frame = _after(page, 'Tables');
      expect(frame.attributes['role'], 'region');
      expect(frame.attributes['aria-label'], 'Table');
      expect(frame.attributes['tabindex'], '0');
      expect(_texts(frame.querySelectorAll('thead th')), <String>[
        'Month',
        'Bees',
        'Honey',
      ]);
      expect(_texts(frame.querySelectorAll('tbody td')), <String>[
        'May',
        '30000',
        '4 kg',
        'July',
        '60000',
        '12 kg',
      ]);
      final String css = _css(page);
      for (final html.Element row in frame.querySelectorAll('tr')) {
        for (final (int column, String side) in <String>[
          'left',
          'center',
          'right',
        ].indexed) {
          final String name = row.children[column].className;
          expect(
            RegExp(
              '\\.$name[^{]*\\{[^}]*text-align:(\\w+)',
            ).allMatches(css).last.group(1),
            side,
          );
        }
      }
    });

    testServer('has alerts with a title', (ServerTester tester) async {
      final html.Document page = await _open(tester, '/reference/blocks');
      final html.Element note = _after(page, 'Alerts');
      expect(_texts(note.querySelectorAll('p')), <String>[
        'Note',
        'Bees fly at noon.',
      ]);
      expect(_texts(note.nextElementSibling!.querySelectorAll('p')), <String>[
        'Stings',
        'Wear a veil.',
      ]);
    });

    testServer('has code in the colors of its language', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/guide/tools/scale');
      final List<html.Element> blocks = page.querySelectorAll('pre > code');
      expect(blocks, hasLength(2));
      expect(blocks.first.text, '# Read the scale\nhive weigh --unit "kg"\n');
      final Map<String, String> colored = <String, String>{
        for (final html.Element part in blocks.first.children)
          part.text: part.className,
      };
      expect(colored.keys, containsAll(<String>['# Read the scale', '"kg"']));
      expect(colored['# Read the scale'], isNot(colored['"kg"']));
      expect(blocks.last.text, 'plain text\n');
      expect(blocks.last.children, isEmpty);
      expect(
        page.querySelectorAll('button[aria-label="Copy code"]'),
        hasLength(2),
      );
    });

    testServer('has code within a string in the color of code', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/reference/blocks');
      final html.Element code = page.querySelector('pre > code')!;
      expect(code.text, 'const label = `Hive \${this.weight} kg`;\n');
      String? colorOf(String text) => code.children
          .where((html.Element part) => part.text.contains(text))
          .singleOrNull
          ?.className;
      expect(colorOf('Hive'), isNotNull);
      expect(colorOf('this'), colorOf('const'));
      expect(colorOf('Hive'), isNot(colorOf('const')));
    });

    testServer('marks the links that leave the site', (
      ServerTester tester,
    ) async {
      final html.Document page = await _open(tester, '/reference/blocks');
      html.Element link(String text) => _main(page)
          .querySelectorAll('p a')
          .singleWhere((html.Element link) => _text(link) == text);
      final html.Element shop = link('the shop');
      expect(shop.attributes['href'], 'https://shop.example.com');
      expect(shop.attributes['title'], 'Buy a box');
      expect(shop.querySelectorAll('[aria-hidden="true"]'), hasLength(1));
      expect(link('the stand').children, isEmpty);
      expect(link('the stand').attributes['href'], '/guide/install#the-stand');
      expect(link('below').attributes['href'], '/reference/blocks#alerts');
    });

    testServer('leads from one source file to another', (
      ServerTester tester,
    ) async {
      expect(
        _links(_main(await _open(tester, '/guide'))),
        containsPair('the box', '/guide/install#the-stand'),
      );
    });

    testServer('has quotes, rules, pictures and marked words', (
      ServerTester tester,
    ) async {
      final html.Element main = _main(await _open(tester, '/reference/blocks'));
      expect(
        _text(main.querySelector('blockquote')!),
        'A swarm in May is worth a load of hay.',
      );
      expect(main.querySelectorAll('hr'), hasLength(1));
      expect(main.querySelector('strong')!.text, 'bold');
      expect(main.querySelector('em')!.text, 'slanted');
      expect(main.querySelector('del')!.text, 'old');
      expect(main.querySelector('p code')!.text, 'typed');
      final html.Element picture = main.querySelector('img')!;
      expect(picture.attributes['alt'], 'A comb');
      expect(picture.attributes['src'], '/comb.png');
      expect(picture.attributes['loading'], 'lazy');
    });
  });
}
