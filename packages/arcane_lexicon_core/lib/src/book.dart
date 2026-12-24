import 'model/page.dart';
import 'navigation.dart';
import 'search.dart';

/// A compiled documentation site. It needs no file system, network or
/// Markdown parser.
final class LexiconBook {
  final NavTree nav;

  /// Every page in reading order.
  final List<LexiconPage> pages;
  final Map<String, LexiconPage> _pages = <String, LexiconPage>{};
  final Map<String, NavSection> _sections = <String, NavSection>{};

  LexiconBook(this.nav) : pages = List<LexiconPage>.unmodifiable(nav.allPages) {
    for (final LexiconPage page in pages) {
      if (_pages.containsKey(page.route)) {
        throw ArgumentError.value(page.route, 'route', 'Duplicate page');
      }
      _pages[page.route] = page;
    }
    void register(NavSection section) {
      _sections[section.route] = section;
      section.sections.forEach(register);
    }

    nav.sections.forEach(register);
  }

  LexiconPage? page(String route) => _pages[route];

  NavSection? section(String route) => _sections[route];

  /// The path from the home page to [page]. Empty for a landing page.
  List<Breadcrumb> breadcrumbs(LexiconPage page) {
    if (page.landing || page.route == '/') return const <Breadcrumb>[];
    final List<String> parts = page.route.substring(1).split('/');
    final List<Breadcrumb> result = <Breadcrumb>[
      const Breadcrumb(label: 'Home', route: '/'),
    ];
    String route = '';
    for (final String part in parts.take(parts.length - 1)) {
      route = '$route/$part';
      if (section(route) case final NavSection folder) {
        result.add(Breadcrumb(label: folder.title, route: folder.entry));
      }
    }
    return result..add(Breadcrumb(label: page.title));
  }

  /// The pages before and after [page] in reading order.
  ({LexiconPage? previous, LexiconPage? next}) neighbors(LexiconPage page) {
    final int position = pages.indexWhere(
      (LexiconPage other) => other.route == page.route,
    );
    return (
      previous: position > 0 ? pages[position - 1] : null,
      next: position >= 0 && position < pages.length - 1
          ? pages[position + 1]
          : null,
    );
  }

  /// The entries of `<SectionIndex />`, one per top-level section.
  late final List<SectionSummary> sectionIndex =
      List<SectionSummary>.unmodifiable(nav.sections.map(summarizeSection));

  /// Entries for [searchEntries], ordered by route.
  late final List<SearchEntry> searchIndex = List<SearchEntry>.unmodifiable(
    <SearchEntry>[
      for (final LexiconPage page in nav.pages) _entryOf(page, null),
      for (final NavSection section in _sections.values)
        for (final LexiconPage page in section.pages) _entryOf(page, section),
    ]..sort((SearchEntry a, SearchEntry b) => a.route.compareTo(b.route)),
  );

  List<SearchEntry> search(String query, {int limit = 10}) =>
      searchEntries(searchIndex, query, limit: limit);

  /// The page that [href] on the page [from] leads to. Accepts site paths and
  /// relative paths to pages or Markdown files, with or without query and
  /// fragment. [basePath] is the folder a site is served from, such as
  /// `/docs`. Returns null for other addresses and unknown pages.
  LexiconPage? resolve(LexiconPage from, String href, {String basePath = ''}) {
    final Uri? uri = Uri.tryParse(href.trim());
    if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
    if (uri.path.isEmpty) return page(from.route);

    final List<String> segments;
    final String path;
    try {
      path = Uri.decodeComponent(uri.path);
      segments = uri.pathSegments;
    } on FormatException {
      return null;
    }
    final List<String> target = <String>[];
    if (!uri.hasAbsolutePath) {
      target.addAll(from.route.split('/').where((String s) => s.isNotEmpty));
      if (!from.isIndex && target.isNotEmpty) target.removeLast();
    }
    final int skipped =
        basePath.isNotEmpty && path.startsWith('$basePath/') || path == basePath
        ? '/'.allMatches(basePath).length
        : 0;
    for (final String segment in segments.skip(skipped)) {
      if (segment.contains('/') || segment.contains(r'\')) return null;
      switch (segment) {
        case '' || '.':
          continue;
        case '..':
          if (target.isEmpty) return null;
          target.removeLast();
        default:
          target.add(segment);
      }
    }
    if (target.isNotEmpty) {
      target.last = target.last.replaceFirst(RegExp(r'\.(?:md|html)$'), '');
      if (target.last == 'index') target.removeLast();
    }
    return page('/${target.join('/')}');
  }
}

SearchEntry _entryOf(LexiconPage page, NavSection? section) => SearchEntry(
  title: page.title,
  route: page.route,
  category: section?.title ?? 'General',
  description: page.description,
  excerpt: page.excerpt,
);
