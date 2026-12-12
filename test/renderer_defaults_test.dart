import 'dart:convert';
import 'dart:io';

import 'package:arcane_jaspr_shadcn/arcane_jaspr_shadcn.dart';
import 'package:arcane_jaspr/web.dart' as dom;
import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:jaspr/server.dart' show Jaspr, ResponseLike, renderComponent;
import 'package:test/test.dart';

const NavManifest _manifest = NavManifest(
  items: <NavItem>[NavItem(title: 'Home', path: '/', order: 0, icon: 'rocket')],
  sections: <NavSection>[],
);

KnowledgeBaseRenderData _data(
  SiteConfig config, {
  bool contentTitle = false,
  String? lastModified,
}) => KnowledgeBaseRenderData(
  config: config,
  manifest: _manifest,
  stylesheetOptions: const <KBStylesheetOption>[],
  activeStylesheetId: '',
  activePaletteId: '',
  currentPath: '/guides/setup',
  title: 'Setup',
  description: 'How to set up.',
  toc: null,
  contentTitle: contentTitle,
  tags: const <String>[],
  readingTime: 3,
  author: null,
  date: null,
  lastModified: lastModified,
  landing: false,
  showNavigationBar: true,
  useTopPosition: true,
  showSidebarControls: false,
  sidebarTopOffset: '56px',
  showPageNav: false,
  demoWidget: null,
  content: const Text('Body'),
);

Future<String> _render(Widget child) async {
  final ResponseLike response = await renderComponent(
    ArcaneThemeProvider(stylesheet: const ShadcnStylesheet(), child: child),
    standalone: true,
  );
  return utf8.decode(response.body);
}

void main() {
  setUpAll(Jaspr.initializeApp);

  const DefaultKnowledgeBaseRenderers renderers =
      DefaultKnowledgeBaseRenderers();

  group('default knowledge base renderers', () {
    test('render configured header, footer and sidebar footer', () async {
      const SiteConfig config = SiteConfig(
        name: 'Docs',
        headerLinks: <NavLink>[
          NavLink(
            label: 'Status',
            href: 'https://status.example',
            external: true,
          ),
        ],
        socialLinks: <SocialLink>[
          SocialLink(
            name: 'GitHub',
            url: 'https://github.com/x',
            icon: 'github',
          ),
        ],
        footerText: 'Guides for Example.',
        copyright: 'Copyright Example',
        sidebarFooter: 'Need help?',
        sidebarFooterUrl: 'https://help.example',
      );
      final KnowledgeBaseRenderData data = _data(config);
      final String html = await _render(
        dom.div(<Widget>[
          renderers.topBar(data, bottom: false, showBranding: true),
          renderers.sidebar(
            data,
            showBranding: false,
            showSearch: true,
            showThemeToggle: false,
          ),
          renderers.mainArea(data, const Text('Area')),
        ]),
      );

      expect(html, contains('<header class="kb-topbar'));
      expect(html, contains('class="kb-topbar-nav'));
      expect(html, contains('href="https://status.example"'));
      expect(html, contains('rel="noopener noreferrer"'));
      expect(html, contains('<footer class="kb-footer'));
      expect(html, contains('Guides for Example.'));
      expect(html, contains('Copyright Example'));
      expect(html, contains('href="https://github.com/x"'));
      expect(html, contains('class="kb-sidebar-footer'));
      expect(html, contains('href="https://help.example"'));
    });

    test('render the frontmatter title as the page h1', () async {
      final String html = await _render(
        renderers.articlePanel(_data(const SiteConfig(name: 'Docs'))),
      );
      expect(html, contains('<h1 class="kb-page-title'));
      expect(html, contains('How to set up.'));
      expect(RegExp('<h1').allMatches(html), hasLength(1));
    });

    test(
      'a body with its own title keeps one heading and moves metadata',
      () async {
        final String html = await _render(
          renderers.articlePanel(
            _data(const SiteConfig(name: 'Docs'), contentTitle: true),
          ),
        );
        expect(html, isNot(contains('kb-page-title')));
        expect(html, isNot(contains('How to set up.')));
        expect(html, contains('kb-page-metadata-after'));
        expect(
          html.indexOf('Body'),
          lessThan(html.indexOf('kb-page-metadata')),
        );
      },
    );

    test('render the edit link when a repository is configured', () async {
      final String withRepo = await _render(
        renderers.articlePanel(
          _data(
            const SiteConfig(
              name: 'Docs',
              githubUrl: 'https://github.com/x/docs',
            ),
          ),
        ),
      );
      expect(
        withRepo,
        contains(
          'href="https://github.com/x/docs/edit/main/content/guides/setup.md"',
        ),
      );
      expect(withRepo, contains('Edit this page'));

      final String hidden = await _render(
        renderers.articlePanel(
          _data(
            const SiteConfig(
              name: 'Docs',
              githubUrl: 'https://github.com/x/docs',
              showEditLink: false,
            ),
          ),
        ),
      );
      expect(hidden, isNot(contains('Edit this page')));
    });

    test('root pages can drop the heading and sidebar icons', () async {
      final String defaults = await _render(
        renderers.sidebar(
          _data(const SiteConfig(name: 'Docs')),
          showBranding: false,
          showSearch: false,
          showThemeToggle: false,
        ),
      );
      expect(defaults, contains('Pages'));
      expect(defaults, contains('sidebar-icon'));

      final String flush = await _render(
        renderers.sidebar(
          _data(
            const SiteConfig(
              name: 'Docs',
              rootNavTitle: null,
              sidebarIconsEnabled: false,
            ),
          ),
          showBranding: false,
          showSearch: false,
          showThemeToggle: false,
        ),
      );
      expect(flush, contains('sidebar-section-untitled'));
      expect(flush, isNot(contains('sidebar-section-header')));
      expect(flush, isNot(contains('sidebar-icon')));
    });
  });

  group('default knowledge base scripts', () {
    test('a site without a toggle ignores a stored theme mode', () {
      const KBScripts locked = KBScripts(
        themeMode: KBThemeMode.dark,
        rememberThemeMode: false,
      );
      const KBScripts system = KBScripts(themeMode: KBThemeMode.system);
      expect(locked.generateThemeInit(), contains('if (false) {'));
      expect(locked.generateThemeInit(), contains(": 'dark';"));
      expect(locked.generate(), contains('if (false) {'));
      expect(system.generateThemeInit(), contains('if (true) {'));
      expect(system.generateThemeInit(), contains('prefers-color-scheme'));
    });

    test('search exposes the highlighted option to assistive tech', () {
      final String scripts = const KBScripts().generate();
      expect(
        scripts,
        contains("input.setAttribute('aria-activedescendant', item.id)"),
      );
      expect(
        scripts,
        contains("input.removeAttribute('aria-activedescendant')"),
      );
      expect(
        scripts,
        contains("link.id = searchResults.id + '-option-' + index"),
      );
    });

    test('copy buttons sit in a positioned action slot', () {
      final String scripts = const KBScripts().generate();
      final String css = KBStyles.generate();
      expect(scripts, contains("actions.className = 'code-block-actions'"));
      expect(scripts, contains('actions.appendChild(copyBtn)'));
      expect(scripts, isNot(contains('pre.style.paddingRight')));
      final RegExpMatch? actions = RegExp(
        r'\.code-block-actions \{([^}]*)\}',
      ).firstMatch(css);
      expect(actions?.group(1), contains('position: absolute'));
      final RegExpMatch? button = RegExp(
        r'\.copy-code-btn \{([^}]*)\}',
      ).firstMatch(css);
      expect(button?.group(1), isNot(contains('opacity: 0')));
    });

    test('properties code blocks resolve to a bundled grammar', () {
      expect(
        const KBScripts().generate(),
        contains(
          "hljs.registerAliases(['properties'], { languageName: 'ini' })",
        ),
      );
    });
  });

  group('default knowledge base styles', () {
    test('every rounded rule follows the theme radius', () {
      for (final RegExpMatch match in RegExp(
        r'border-radius\s*:\s*([^;]+);',
      ).allMatches(KBStyles.generate())) {
        expect(
          match.group(1)!.trim(),
          isIn(<String>['var(--radius)', '0', '0 !important']),
        );
      }
    });

    test('controls share one height variable', () {
      final String css = KBStyles.generate();
      for (final String selector in <String>[
        '.kb-search-input {',
        '.kb-hamburger {',
        '.copy-code-btn {',
      ]) {
        final int start = css.indexOf(selector);
        expect(start, greaterThanOrEqualTo(0), reason: selector);
        expect(
          css.substring(start, css.indexOf('}', start)),
          contains(
            'height: var(--kb-control-height, var(--control-height-md, 2.25rem))',
          ),
          reason: selector,
        );
      }
    });

    test('page navigation renders two cards that stack on mobile', () {
      final String css = KBStyles.generate();
      expect(
        css,
        contains('grid-template-columns: repeat(2, minmax(0, 1fr));'),
      );
      final int link = css.indexOf('.kb-page-nav-link {');
      expect(
        css.substring(link, css.indexOf('}', link)),
        contains('border-radius: var(--radius)'),
      );
      expect(
        css,
        contains(
          '.kb-main-area {\n  min-width: 0;\n  flex: 1 1 auto;\n  align-self: stretch;',
        ),
      );
    });

    test('mobile-only sidebar header outranks theme display rules', () {
      final String css = KBStyles.generate();
      expect(
        css,
        contains(
          '.sidebar-header.kb-sidebar-header-mobile-only {\n  display: none;',
        ),
      );
    });

    test('a page whose body opens with # Title renders one h1', () async {
      final Directory content = await Directory.systemTemp.createTemp(
        'arcane-lexicon-title-',
      );
      addTearDown(() => content.delete(recursive: true));
      await File('${content.path}/guide.md').writeAsString(
        '---\ntitle: Guide\nlayout: kb\n---\n\n# Guide\n\nBody text.\n',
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
      expect(page.data[ContentTitleExtension.dataKey], isTrue);
      expect(RegExp(r'<h1\b').allMatches(html), hasLength(1));
      expect(html, contains('<html lang="en">'));
    });

    test('content title extension detects a leading h1', () {
      expect(
        ContentTitleExtension.startsWithTitle(<Node>[
          const TextNode('\n'),
          const ElementNode('h1', <String, String>{}, <Node>[TextNode('A')]),
        ]),
        isTrue,
      );
      expect(
        ContentTitleExtension.startsWithTitle(<Node>[
          const ElementNode('p', <String, String>{}, <Node>[TextNode('A')]),
          const ElementNode('h1', <String, String>{}, <Node>[TextNode('B')]),
        ]),
        isFalse,
      );
    });
  });
}
