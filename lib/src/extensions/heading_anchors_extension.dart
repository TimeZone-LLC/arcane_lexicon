import 'package:jaspr_content/jaspr_content.dart';

/// Adds a permalink after each section heading.
///
/// The link sits next to the heading inside a `.kb-heading` wrapper rather
/// than inside it, so the heading's text and accessible name stay the
/// heading alone. The page `h1` gets no link: the page URL already points at
/// it.
class KBHeadingAnchorsExtension implements PageExtension {
  /// Deepest heading level that gets a link.
  final int maxHeaderDepth;

  const KBHeadingAnchorsExtension({this.maxHeaderDepth = 3});

  static final RegExp _headerPattern = RegExp(r'^h(\d)$', caseSensitive: false);

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async => <Node>[
    for (Node node in nodes) _process(node, page.url),
  ];

  // Hrefs carry the page path: docs pages set <base href="/">, under which a
  // bare "#id" would resolve against the site root.
  Node _process(Node node, String pagePath) {
    if (node is! ElementNode) return node;
    String? depth = _headerPattern.firstMatch(node.tag)?.group(1);
    if (depth == null) {
      return ElementNode(
        node.tag,
        node.attributes,
        node.children?.map((Node child) => _process(child, pagePath)).toList(),
      );
    }

    int level = int.parse(depth);
    String? id = node.attributes['id'];
    if (level < 2 || level > maxHeaderDepth || id == null) return node;

    String label = node.innerText.trim();
    return ElementNode(
      'div',
      <String, String>{'class': 'kb-heading kb-heading-h$level'},
      <Node>[
        node,
        ElementNode(
          'a',
          <String, String>{
            'class': 'kb-heading-anchor',
            'href': '$pagePath#$id',
            'aria-label': 'Link to section: $label',
          },
          const <Node>[TextNode('#')],
        ),
      ],
    );
  }
}
