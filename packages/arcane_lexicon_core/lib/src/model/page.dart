import '../codec.dart';
import '../contents.dart';
import 'block.dart';

/// A published page.
final class LexiconPage {
  /// Site path such as `/game-servers/minecraft/commands`, or `/`.
  final String route;
  final String title;
  final String? description;

  /// A letter of the icon font, for the navigation.
  final String? icon;
  final String? author;
  final String? date;

  /// Date of the last change, as the page states it.
  final String? updated;

  /// Name of a live preview that the site shows above the text.
  final String? component;
  final List<String> tags;

  /// Whether the page source is a directory index. Relative links then start
  /// from the page itself instead of its parent.
  final bool isIndex;

  /// Whether the page is drawn without breadcrumbs, title and page navigation.
  final bool landing;

  /// The page's own choice about previous and next links.
  final bool? pageNav;

  /// Minutes.
  final int readingTime;

  /// Opening text for search, without markup.
  final String? excerpt;

  /// Blocks in the form that `encodeBlocks` writes.
  final String content;

  LexiconPage({
    required this.route,
    required this.title,
    this.description,
    this.icon,
    this.author,
    this.date,
    this.updated,
    this.component,
    this.tags = const <String>[],
    this.isIndex = false,
    this.landing = false,
    this.pageNav,
    this.readingTime = 1,
    this.excerpt,
    this.content = '[]',
  });

  /// The same page with other content.
  LexiconPage withContent(String content) => LexiconPage(
    route: route,
    title: title,
    description: description,
    icon: icon,
    author: author,
    date: date,
    updated: updated,
    component: component,
    tags: tags,
    isIndex: isIndex,
    landing: landing,
    pageNav: pageNav,
    readingTime: readingTime,
    excerpt: excerpt,
    content: content,
  );

  late final List<Block> blocks = decodeBlocks(content);

  late final List<ContentsEntry> contents = contentsOf(blocks);

  /// Whether the text begins with its own level 1 heading.
  bool get opensWithTitle => switch (blocks.firstOrNull) {
    HeadingBlock(level: 1) || HtmlBlock(tag: 'h1') => true,
    _ => false,
  };

  /// Whether to draw title and description above the text. Otherwise the text
  /// has its own title, and details such as the reading time follow it.
  bool get showsHeader => !landing && !opensWithTitle;

  bool showsPageNav({bool siteDefault = true}) =>
      !landing && (pageNav ?? siteDefault);
}
