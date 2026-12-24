/// What search knows about one page.
final class SearchEntry {
  final String title;
  final String route;

  /// Name of the section that holds the page.
  final String category;
  final String? description;
  final String? excerpt;

  SearchEntry({
    required this.title,
    required this.route,
    required this.category,
    this.description,
    this.excerpt,
  });

  late final String _title = title.toLowerCase();
  late final String _text = '${description ?? ''} ${excerpt ?? ''}'
      .toLowerCase();
}

/// Shortest query that gives results.
const int minimumQueryLength = 2;

/// Finds the entries that contain every word of [query]. Titles that start
/// with the query come first, then titles that contain it, then titles that
/// contain all its words, then the rest. Within a group, entries keep the
/// order of [index].
List<SearchEntry> searchEntries(
  List<SearchEntry> index,
  String query, {
  int limit = 10,
}) {
  final String text = query.toLowerCase().trim();
  if (text.length < minimumQueryLength) return const <SearchEntry>[];
  final List<String> words = text.split(RegExp(r'\s+'));
  final List<List<SearchEntry>> groups = List<List<SearchEntry>>.generate(
    4,
    (_) => <SearchEntry>[],
  );
  for (final SearchEntry entry in index) {
    final int? rank = _rank(entry, text, words);
    if (rank != null) groups[rank].add(entry);
  }
  return groups.expand((List<SearchEntry> group) => group).take(limit).toList();
}

int? _rank(SearchEntry entry, String query, List<String> words) {
  final String title = entry._title;
  final bool matches = words.every(
    (String word) => title.contains(word) || entry._text.contains(word),
  );
  if (!matches) return null;
  if (title.startsWith(query)) return 0;
  if (title.contains(query)) return 1;
  return words.every(title.contains) ? 2 : 3;
}
