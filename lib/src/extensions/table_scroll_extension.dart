import 'package:jaspr_content/jaspr_content.dart';

/// Wraps each Markdown table in a horizontally scrolling region, so a wide
/// table scrolls inside its own box on narrow screens and never widens the
/// page. The region is focusable so keyboard users can scroll it.
class KBTableScrollExtension implements PageExtension {
  const KBTableScrollExtension();

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async =>
      <Node>[for (Node node in nodes) _process(node)];

  Node _process(Node node) {
    if (node is! ElementNode) return node;
    if (node.tag.toLowerCase() == 'table') {
      return ElementNode('div', const <String, String>{
        'class': 'kb-table-scroll',
        'tabindex': '0',
        'role': 'region',
        'aria-label': 'Table',
      }, <Node>[node]);
    }
    return ElementNode(
      node.tag,
      node.attributes,
      node.children?.map(_process).toList(),
    );
  }
}
