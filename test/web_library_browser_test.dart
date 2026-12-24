@TestOn('browser')
@Timeout(Duration(minutes: 5))
library;

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';
import 'support/sample_site.dart';
import 'support/sent_page.dart';

const Map<String, String> _homeTags = <String, String>{
  'title': 'Hive Guide',
  'viewport': 'width=device-width, initial-scale=1.0',
  'theme-color': '#ffaa00',
  'description': 'How to keep bees.',
  'canonical': 'https://hive.example.com/',
  'og:type': 'website',
  'og:site_name': 'Hive Guide',
  'og:title': 'Hive Guide',
  'og:description': 'How to keep bees.',
  'og:url': 'https://hive.example.com/',
  'twitter:card': 'summary',
};

late SiteServer _server;

/// Opens the site at [route] and starts its app.
Future<void> _visit(String route, {String basePath = ''}) async {
  receive(
    await _server.page(route, basePath: basePath),
    sampleSite(basePath: basePath).addressOf(route),
  );
  start(basePath: basePath);
  await frames();
}

Future<bool> _follow(String link) =>
    press(one('link', name: link, within: pageNav));

Future<void> _search(String text) async {
  one('combobox').focus();
  await type(text);
}

void main() {
  setUpAll(() => _server = SiteServer());
  setUp(() => windowSize(1300, 700));

  test('the app starts with what the server has sent', () async {
    final List<String> asked = network(const <String, String>{});
    await _visit('/reference/markup');
    expect(title, 'Raw </script> markup');
    expect(all('link', within: pageNav), hasLength(6 + 4));
    expect(web.document.querySelector('pre')!.textContent, '$hostileText\n');
    expect(asked, isEmpty);
  });

  test('a page opens without a page load and brings its own head', () async {
    final List<String> left = departures();
    final List<String> asked = network(<String, String>{
      '/guide/install': await _server.page('/guide/install'),
    });
    await _visit('/');
    expect(headTags(), _homeTags);

    expect(await _follow('Set up a hive'), isFalse);
    await until(() => title == 'Set up a hive');
    const String description = 'Place the box and move the bees in';
    const String address = 'https://hive.example.com/guide/install';
    expect(headTags(), <String, String>{
      ..._homeTags,
      'title': 'Set up a hive - Hive Guide',
      'description': description,
      'canonical': address,
      'og:type': 'article',
      'og:title': 'Set up a hive - Hive Guide',
      'og:description': description,
      'og:url': address,
    });
    expect(web.window.location.pathname, '/guide/install');
    expect(namesOf(all('heading', within: one('main'))), <String>[
      'Set up a hive',
      'The stand',
      'Level it',
      'The bees',
    ]);
    expect(asked, <String>['/guide/install']);
    expect(left, isEmpty);
  });

  test('the first page comes back with its own head', () async {
    final List<String> asked = network(<String, String>{
      '/guide/install': await _server.page('/guide/install'),
    });
    await _visit('/');
    await _follow('Set up a hive');
    await until(() => title == 'Set up a hive');
    await goBack();
    expect(title, 'Keep bees');
    expect(headTags(), _homeTags);

    await _follow('Set up a hive');
    expect(title, 'Set up a hive');
    expect(web.document.title, 'Set up a hive - Hive Guide');
    expect(asked, hasLength(1), reason: 'the app keeps the pages it has');
  });

  test('a page whose text looks like markup arrives whole', () async {
    network(<String, String>{
      '/reference/markup': await _server.page('/reference/markup'),
    });
    await _visit('/reference/terms');
    await _follow('Raw </script> markup');
    await until(() => title == 'Raw </script> markup');
    expect(web.document.querySelector('pre')!.textContent, '$hostileText\n');
    expect(headTags()['description'], hostileText);
  });

  group('the browser loads a page', () {
    Future<void> leavesHome() async {
      final List<String> left = departures();
      await _visit('/');
      await _follow('Changes');
      await until(() => left.isNotEmpty);
      expect(left, <String>['${web.window.location.origin}/changes']);
      expect(title, 'Keep bees');
      expect(web.document.title, 'Hive Guide');
    }

    test('that the site does not give', () async {
      network(const <String, String>{});
      await leavesHome();
    });

    test('without a network', () async {
      offline();
      await leavesHome();
    });

    test('that is none of this site', () async {
      network(const <String, String>{
        '/changes': '<title>Log in</title><p>Who are you?</p>',
      });
      await leavesHome();
    });
  });

  group('search', () {
    final String index = encodeSearchIndex(<SearchEntry>[
      SearchEntry(
        title: 'Changes',
        route: '/changes',
        category: 'General',
        excerpt: 'Propolis seals the gaps.',
      ),
    ]);

    test('asks for the index once the reader needs it', () async {
      final List<String> asked = network(<String, String>{
        '/search-index.json': index,
        '/changes': await _server.page('/changes'),
      });
      await _visit('/');
      expect(asked, isEmpty);
      await _search('propolis');
      await until(() => all('option').isNotEmpty);
      expect(asked, <String>['/search-index.json']);
      await press(all('option').single);
      await until(() => title == 'Changes');
      await _search('propolis');
      expect(all('option'), hasLength(1));
      expect(asked, <String>['/search-index.json', '/changes']);
    });

    test('knows titles and descriptions without the index', () async {
      final Map<String, String> files = <String, String>{};
      final List<String> asked = network(files);
      await _visit('/');
      await _search('move the bees');
      expect(namesOf(all('option')).single, startsWith('Set up a hive'));
      await type('propolis');
      expect(nameOf(one('status')), 'No results found');
      expect(asked, <String>['/search-index.json']);

      files['/search-index.json'] = index;
      files['/changes'] = await _server.page('/changes');
      await _follow('Changes');
      await until(() => title == 'Changes');
      await _search('propolis');
      await until(
        () => all('option').isNotEmpty,
        reason: 'Another page asks again',
      );
    });

    test('goes on after a page in place of the index', () async {
      final List<String> asked = network(const <String, String>{
        '/search-index.json': '<!doctype html>',
      });
      await _visit('/');
      await _search('smok');
      await until(() => asked.isNotEmpty);
      await frames(4);
      expect(namesOf(all('option')).single, startsWith('Smoker'));
    });
  });

  test('a site in a folder asks for its files there', () async {
    final List<String> asked = network(<String, String>{
      '/docs/guide/install': await _server.page(
        '/guide/install',
        basePath: '/docs',
      ),
      '/docs/search-index.json': encodeSearchIndex(<SearchEntry>[]),
    });
    await _visit('/', basePath: '/docs');
    expect(await _follow('Set up a hive'), isFalse);
    await until(() => title == 'Set up a hive');
    expect(web.window.location.pathname, '/docs/guide/install');
    await _search('hive');
    await until(() => all('status').isNotEmpty);
    expect(asked, <String>['/docs/guide/install', '/docs/search-index.json']);
    await goBack();
    expect(web.window.location.pathname, '/docs');
    expect(title, 'Keep bees');
  });
}
