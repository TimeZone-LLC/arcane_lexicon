import 'dart:convert';
import 'dart:io';

import 'package:arcane_jaspr_shadcn/arcane_jaspr_shadcn.dart';
import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:jaspr/server.dart' show Jaspr, ResponseLike, renderComponent;
import 'package:test/test.dart';

void main() {
  setUpAll(Jaspr.initializeApp);

  test('a mailto link with its address as text renders one link', () async {
    final Directory content = await Directory.systemTemp.createTemp(
      'arcane-lexicon-links-',
    );
    addTearDown(() => content.delete(recursive: true));
    await File('${content.path}/guide.md').writeAsString(
      '---\ntitle: Guide\nlayout: kb\n---\n\n'
      'Mail [help@example.com](mailto:help@example.com) today.\n',
    );
    final ContentApp app = await KnowledgeBaseApp.create(
      config: SiteConfig(name: 'Docs', contentDirectory: content.path),
      stylesheet: const ShadcnStylesheet(),
      generateSearchIndex: false,
    );
    final FilesystemLoader loader = app.loaders.single as FilesystemLoader;
    await loader.loadRoutes(app.configResolver, false);
    final Page page = await loader.sources.single.buildPage();
    page.parseFrontmatter();
    await page.loadData();
    final ResponseLike response = await renderComponent(await page.build());
    final String html = utf8.decode(response.body);
    expect(
      RegExp(r'<a href="mailto:help@example.com">').allMatches(html),
      hasLength(1),
    );
    expect(html, contains('>help@example.com</a>'));
  });
}
