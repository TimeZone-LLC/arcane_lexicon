import 'package:jaspr_content/jaspr_content.dart';

/// Unwraps a link nested inside another link.
///
/// The Markdown autolinker also links the bare address or URL used as link
/// text, which nests one `<a>` in another. Browsers split that into an empty
/// outer link plus the inner one, leaving an empty tab stop. The inner link
/// is replaced by its content, so the outer link keeps the text.
class KBNestedLinksExtension implements PageExtension {
  const KBNestedLinksExtension();

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async =>
      _process(nodes, insideLink: false);

  List<Node> _process(List<Node> nodes, {required bool insideLink}) {
    List<Node> result = <Node>[];
    for (Node node in nodes) {
      if (node is! ElementNode) {
        result.add(node);
        continue;
      }
      bool isLink = node.tag.toLowerCase() == 'a';
      List<Node>? children = node.children == null
          ? null
          : _process(node.children!, insideLink: insideLink || isLink);
      if (isLink && insideLink) {
        result.addAll(children ?? const <Node>[]);
      } else {
        result.add(ElementNode(node.tag, node.attributes, children));
      }
    }
    return result;
  }
}
