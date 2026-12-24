/// Draws the pages of a documentation site on a server or at build time.
library;

import 'package:arcane_ui_jaspr/styled.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'arcane_lexicon.dart';
import 'src/reader/scope.dart' show ReaderIds;
import 'src/transfer.dart';

/// What search engines, link previews and browser tabs show.
final class SiteHead {
  /// The address of the site without its base path, such as
  /// `https://docs.example.com`.
  final String origin;

  /// For pages that have no description of their own.
  final String description;

  /// The path of the picture in link previews.
  final String? socialImage;

  /// The color of the browser around the page.
  final String? themeColor;

  /// Fonts to load before the text needs them. All of them are WOFF2 files.
  final List<String> preloadFonts;

  /// Links to icons and style sheets, and whatever else the site needs.
  final List<Component> children;

  const SiteHead({
    required this.origin,
    required this.description,
    this.socialImage,
    this.themeColor,
    this.preloadFonts = const <String>[],
    this.children = const <Component>[],
  });
}

/// The page of [book] at the requested address. In a static build it asks for
/// every page.
class LexiconPages extends AsyncStatelessComponent {
  final LexiconSite site;
  final LexiconBook book;
  final SiteHead head;

  /// The compiled browser app, which calls `runReader`.
  final String script;

  const LexiconPages({
    required this.site,
    required this.book,
    required this.head,
    this.script = 'main.client.dart.js',
    super.key,
  });

  @override
  Future<Component> build(BuildContext context) async {
    final String? route = site.routeOf(
      Uri.parse('${site.basePath}${context.url}'),
    );
    final LexiconPage? page = route == null ? null : book.page(route);
    if (page == null) {
      context.setStatusCode(404, responseBody: 'Page not found');
      return const Component.empty();
    }
    if (page.route == book.pages.first.route) {
      // The build ends when no page is left, so all are known before the first
      // one is done.
      await Future.wait(<Future<void>>[
        for (final LexiconPage page in book.pages)
          ServerApp.requestRouteGeneration(page.route),
      ]);
    }
    return Document(
      lang: 'en',
      base: site.basePath,
      title: titleOf(page),
      head: _headOf(page),
      body: Component.fragment(<Component>[
        div(id: TransferIds.reader, <Component>[
          StyledApp(
            child: LexiconReader(
              site: site,
              library: BookLibrary(book),
              page: page,
            ),
          ),
        ]),
        const Component.element(
          tag: 'script',
          children: <Component>[RawText(_showCurrent)],
        ),
        _data(TransferIds.nav, encodeNav(book.nav)),
        _data(TransferIds.page, page.content, <String, String>{
          TransferIds.route: page.route,
        }),
      ]),
    );
  }

  /// Scrolls the sidebar to the current page before the first paint. The app
  /// does the same for every page after it.
  static const String _showCurrent =
      "(function(s,l){if(!s||!l)return;"
      "var a=s.getBoundingClientRect(),b=l.getBoundingClientRect();"
      "if(b.top<a.top||b.bottom>a.bottom)"
      "s.scrollTop+=b.top-a.top-s.clientHeight/3"
      "})(document.getElementById('${ReaderIds.sidebar}'),"
      "document.getElementById('${ReaderIds.currentLink}'))";

  /// The text of the browser tab.
  String titleOf(LexiconPage page) =>
      page.route == '/' ? site.name : '${page.title} - ${site.name}';

  List<Component> _headOf(LexiconPage page) {
    final String title = titleOf(page);
    final String description = page.description ?? head.description;
    final String address = '${head.origin}${site.addressOf(page.route)}';
    Component property(String name, String content) =>
        meta(attributes: <String, String>{'property': name}, content: content);
    return <Component>[
      meta(name: 'description', content: description),
      link(rel: 'canonical', href: address),
      property('og:type', page.route == '/' ? 'website' : 'article'),
      property('og:site_name', site.name),
      property('og:title', title),
      property('og:description', description),
      property('og:url', address),
      if (head.socialImage case final String image)
        property('og:image', '${head.origin}${site.basePath}$image'),
      const meta(name: 'twitter:card', content: 'summary'),
      if (head.themeColor case final String color)
        meta(name: 'theme-color', content: color),
      for (final String font in head.preloadFonts)
        link(
          rel: 'preload',
          href: '${site.basePath}$font',
          as: 'font',
          type: 'font/woff2',
          attributes: const <String, String>{'crossorigin': ''},
        ),
      ...head.children,
      Component.element(
        tag: 'script',
        attributes: <String, String>{'src': script, 'defer': ''},
      ),
    ];
  }

  static Component _data(
    String id,
    String json, [
    Map<String, String> attributes = const <String, String>{},
  ]) => Component.element(
    tag: 'script',
    id: id,
    attributes: <String, String>{'type': 'application/json', ...attributes},
    // A closing tag in the text would end the element.
    children: <Component>[RawText(json.replaceAll('<', r'\u003c'))],
  );
}
