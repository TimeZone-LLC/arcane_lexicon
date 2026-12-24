/// Opening text of a Markdown body for search: no code blocks, no markup, at
/// most 600 characters. Null when nothing is left.
String? excerptOf(String markdown) {
  final String text = markdown
      .replaceAll(RegExp(r'```[\s\S]*?```'), ' ')
      .replaceAll(RegExp(r'<!--([\s\S]*?)-->'), ' ')
      .replaceAllMapped(_link, (Match match) => match.group(1)!)
      .replaceAll(RegExp('<[^>]+>'), ' ')
      .replaceAll(RegExp(r'[#>*_`|~-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (text.isEmpty) return null;
  return text.length <= 600 ? text : '${text.substring(0, 597).trimRight()}...';
}

/// Minutes to read a Markdown body without its code, at 200 words a minute.
int readingTimeOf(String markdown) {
  final int words = markdown
      .replaceAll(RegExp(r'```[\s\S]*?```'), '')
      .replaceAll(RegExp('`[^`]+`'), '')
      .replaceAll(RegExp(r'!\[.*?\]\(.*?\)'), '')
      .replaceAllMapped(_link, (Match match) => match.group(1)!)
      .replaceAll(RegExp(r'^#+\s*', multiLine: true), '')
      .replaceAllMapped(
        RegExp('[*_]{1,2}([^*_]+)[*_]{1,2}'),
        (Match match) => match.group(1)!,
      )
      .replaceAll(RegExp('<[^>]+>'), '')
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .length;
  return words <= 200 ? 1 : (words / 200).ceil();
}

final RegExp _link = RegExp(r'\[([^\]]+)\]\([^)]+\)');

/// `my-server_guide` becomes `My Server Guide`.
String titleFromSlug(String slug) => slug
    .split(RegExp('[-_ ]+'))
    .where((String word) => word.isNotEmpty)
    .map(
      (String word) => word[0].toUpperCase() + word.substring(1).toLowerCase(),
    )
    .join(' ');
