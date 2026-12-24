@TestOn('browser')
@Timeout(Duration(minutes: 5))
library;

import 'package:arcane_lexicon/client.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';
import 'support/sample_site.dart';
import 'support/sent_page.dart';

void main() {
  // `runReader` never ends, so it has a file and a browser page of its own.
  test('a site runs on the page that its server has sent', () async {
    windowSize(1300, 700);
    final SiteServer server = SiteServer();
    final List<String> asked = network(<String, String>{
      '/guide/install': await server.page('/guide/install'),
    });
    receive(await server.page('/'), '/');
    runReader(sampleSite());
    await frames();
    expect(asked, isEmpty);
    expect(
      await press(one('link', name: 'Set up a hive', within: pageNav)),
      isFalse,
    );
    await until(() => title == 'Set up a hive');
    expect(web.window.location.pathname, '/guide/install');
    expect(headTags()['title'], 'Set up a hive - Hive Guide');
    expect(headTags()['description'], 'Place the box and move the bees in');
    expect(asked, <String>['/guide/install']);
  });
}
