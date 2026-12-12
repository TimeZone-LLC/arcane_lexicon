import 'package:jaspr_content/jaspr_content.dart';

/// Records whether the page body opens with its own level-one heading.
///
/// Sets the `contentTitle` page data key so the layout can skip the
/// frontmatter title and keep a single `<h1>` per page.
class ContentTitleExtension implements PageExtension {
  /// Page data key holding the result.
  static const String dataKey = 'contentTitle';

  const ContentTitleExtension();

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async {
    page.apply(data: <String, Object?>{dataKey: startsWithTitle(nodes)});
    return nodes;
  }

  /// Whether the first non-blank node is an `h1` element.
  static bool startsWithTitle(List<Node> nodes) {
    for (Node node in nodes) {
      if (node is TextNode && node.text.trim().isEmpty) {
        continue;
      }
      return node is ElementNode && node.tag.toLowerCase() == 'h1';
    }
    return false;
  }
}
