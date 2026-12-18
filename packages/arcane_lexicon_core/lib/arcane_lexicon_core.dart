/// Documentation models, local search and page navigation for all Dart hosts.
library;

/// A Markdown page. Its [id] begins with the collection name, for example
/// "lexicon/guide/basics/installation". The root index uses just "lexicon".
class LexiconPage {
  final String id;
  final String title;
  final String description;
  final String? author;
  final String? date;
  final String section;
  final String body;
  final String? component;

  /// Optional frontmatter icon name, resolved by the reader.
  final String? icon;
  final List<String> tags;

  /// Directory indexes resolve relative links against their own ID.
  final bool isIndex;

  const LexiconPage({
    required this.id,
    required this.title,
    required this.body,
    this.description = '',
    this.author,
    this.date,
    this.section = '',
    this.component,
    this.icon,
    this.tags = const [],
    this.isIndex = false,
  });
}

/// A collection of pages in reading order. A book needs no file system,
/// network, Markdown parser or platform bindings at runtime.
class LexiconBook {
  final List<LexiconPage> pages;
  final _byId = <String, LexiconPage>{};
  final _collections = <String>{};
  late final _index = pages.map(_SearchEntry.new).toList(growable: false);

  LexiconBook(List<LexiconPage> pages) : pages = List.unmodifiable(pages) {
    for (final page in pages) {
      final parts = page.id.split('/');
      if (parts.any((part) => part.isEmpty || part == '.' || part == '..')) {
        throw ArgumentError.value(page.id, 'id', 'Invalid page path');
      }
      if (_byId.containsKey(page.id)) {
        throw ArgumentError.value(page.id, 'id', 'Duplicate page');
      }
      _collections.add(parts.first);
      _byId[page.id] = page;
    }
  }

  /// All search terms must match. Title and component matches rank first.
  /// Ties and blank queries retain the original reading order.
  List<LexiconPage> search(String query) {
    final normalized = _normalize(query);
    if (normalized.isEmpty) return pages;
    final terms = normalized.split(' ').toSet();
    final hits = <({int rank, int position})>[];
    for (final (position, entry) in _index.indexed) {
      final rank = entry.rank(normalized, terms);
      if (rank > 0) hits.add((rank: rank, position: position));
    }
    hits.sort(
      (a, b) => a.rank == b.rank
          ? a.position.compareTo(b.position)
          : b.rank.compareTo(a.rank),
    );
    return [for (final hit in hits) pages[hit.position]];
  }

  /// Resolve Markdown links or site routes. A fragment or query changes
  /// location within the page, so the caller can handle it separately.
  /// External URLs and unknown destinations return null.
  LexiconPage? resolve(LexiconPage from, String href) {
    final uri = Uri.tryParse(href.trim());
    if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
    if (uri.path.isEmpty) return _byId[from.id];

    final parts = from.id.split('/');
    if (!from.isIndex && parts.length > 1) parts.removeLast();
    final List<String> segments;
    try {
      segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    } on FormatException {
      // An otherwise valid URI can still contain invalid UTF-8 escapes.
      return null;
    }
    if (uri.hasAbsolutePath) {
      parts.length = 1;
      if (segments.isNotEmpty) {
        final prefix = switch (segments.first) {
          'arcane_jaspr' => 'jaspr',
          'arcane_lexicon' => 'lexicon',
          final name => name,
        };
        if (_collections.contains(prefix)) {
          parts[0] = prefix;
          segments.removeAt(0);
        }
      }
    }
    for (final segment in segments) {
      if (segment.contains('/') || segment.contains(r'\')) return null;
      if (segment == '.') continue;
      if (segment == '..') {
        if (parts.length == 1) return null;
        parts.removeLast();
      } else {
        parts.add(segment);
      }
    }
    if (parts.length > 1) {
      parts.last = parts.last.replaceFirst(RegExp(r'\.(?:md|html)$'), '');
      if (parts.last == 'index') parts.removeLast();
    }
    return _byId[parts.join('/')];
  }
}

final _spacing = RegExp(r'[\s/_-]+');
String _normalize(String text) =>
    text.toLowerCase().replaceAll(_spacing, ' ').trim();

class _SearchEntry {
  final String title;
  final String component;
  final String metadata;
  final String body;

  _SearchEntry(LexiconPage page)
    : title = _normalize(page.title),
      component = _normalize(page.component ?? ''),
      metadata = _normalize(
        [page.id, page.section, page.description, ...page.tags].join(' '),
      ),
      body = _normalize(page.body);

  int rank(String query, Set<String> terms) {
    if (title == query) return 1000;
    if (component == query) return 900;
    var score = title.startsWith(query) ? 100 : 0;
    for (final term in terms) {
      if (title.contains(term) || component.contains(term)) {
        score += 20;
      } else if (metadata.contains(term)) {
        score += 5;
      } else if (body.contains(term)) {
        score++;
      } else {
        return 0;
      }
    }
    return score;
  }
}
