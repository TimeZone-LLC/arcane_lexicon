import 'markdown_tree.dart';

final RegExp _spaces = RegExp(r'[ \t\n\r\f]+');

/// Collapses whitespace in one line box the way a browser does: runs become
/// one space, also across element boundaries, and none remain at the start,
/// at the end or around a line break. Nodes for which [isAtom] holds count as
/// one visible character and keep their content.
List<TreeNode> collapseWhitespace(
  List<TreeNode> nodes, {
  required bool Function(TreeElement element) isAtom,
}) {
  final List<String> texts = <String>[];
  int? trailing;
  bool afterSpace = true;

  void trimTrailing() {
    final int? position = trailing;
    if (position != null) {
      final String text = texts[position];
      texts[position] = text.substring(0, text.length - 1);
    }
    trailing = null;
  }

  void visit(List<TreeNode> nodes) {
    for (final TreeNode node in nodes) {
      switch (node) {
        case TreeText():
          String text = node.text.replaceAll(_spaces, ' ');
          if (afterSpace && text.startsWith(' ')) text = text.substring(1);
          texts.add(text);
          if (text.isEmpty) continue;
          afterSpace = text.endsWith(' ');
          trailing = afterSpace ? texts.length - 1 : null;
        case TreeElement(tag: 'br'):
          trimTrailing();
          afterSpace = true;
        case TreeElement() when isAtom(node):
          trailing = null;
          afterSpace = false;
        case TreeElement():
          visit(node.children);
      }
    }
  }

  int next = 0;
  List<TreeNode> rebuild(List<TreeNode> nodes) => <TreeNode>[
    for (final TreeNode node in nodes)
      switch (node) {
        TreeText() => TreeText(texts[next++]),
        TreeElement() when isAtom(node) => node,
        TreeElement() => node.withChildren(rebuild(node.children)),
      },
  ];

  visit(nodes);
  trimTrailing();
  return rebuild(nodes);
}
