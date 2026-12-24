import '../model/block.dart';
import '../model/inline.dart';
import '../model/token.dart';
import 'component_builder.dart';
import 'highlight/highlight.dart';
import 'inline_builder.dart';
import 'markdown_tree.dart';

/// Parses a Markdown body without frontmatter into typed blocks.
List<Block> parseBlocks(String markdown) =>
    buildBlocks(parseMarkdownTree(markdown));

const Set<String> _blockTags = <String>{
  'address',
  'article',
  'aside',
  'blockquote',
  'center',
  'dd',
  'details',
  'dialog',
  'div',
  'dl',
  'dt',
  'fieldset',
  'figcaption',
  'figure',
  'footer',
  'form',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'header',
  'hr',
  'iframe',
  'li',
  'main',
  'menu',
  'nav',
  'ol',
  'p',
  'pre',
  'script',
  'search',
  'section',
  'style',
  'summary',
  'table',
  'tbody',
  'td',
  'template',
  'tfoot',
  'th',
  'thead',
  'tr',
  'ul',
  'video',
};

const Set<String> _inlineTags = <String>{
  'a',
  'abbr',
  'audio',
  'b',
  'bdi',
  'bdo',
  'big',
  'br',
  'button',
  'cite',
  'code',
  'data',
  'del',
  'dfn',
  'em',
  'font',
  'i',
  'img',
  'input',
  'ins',
  'label',
  'mark',
  'meter',
  'picture',
  'progress',
  'q',
  's',
  'samp',
  'select',
  'small',
  'source',
  'span',
  'strike',
  'strong',
  'sub',
  'sup',
  'svg',
  'textarea',
  'time',
  'tt',
  'u',
  'var',
  'wbr',
};

/// An unknown element is a block of its own directly between blocks, and part
/// of the line within text.
bool _isBlock(TreeNode node, {required bool betweenBlocks}) =>
    node is TreeElement &&
    (_blockTags.contains(node.tag) ||
        isBlockComponent(node.tag) ||
        betweenBlocks &&
            !_inlineTags.contains(node.tag) &&
            !isInlineComponent(node.tag) ||
        !isInlineComponent(node.tag) &&
            node.children.any(
              (TreeNode child) => _isBlock(child, betweenBlocks: false),
            ));

/// Text placed directly between blocks becomes tight paragraphs.
List<Block> buildBlocks(List<TreeNode> nodes) => _buildFlow(
  nodes,
  isBlock: (TreeNode node) => _isBlock(node, betweenBlocks: true),
  tight: true,
);

List<Block> _buildFlow(
  List<TreeNode> nodes, {
  required bool Function(TreeNode node) isBlock,
  required bool tight,
}) {
  final List<Block> blocks = <Block>[];
  final List<TreeNode> line = <TreeNode>[];

  void endLine() {
    final List<Inline> inlines = buildInlines(line);
    line.clear();
    if (inlines.isEmpty) return;
    blocks.add(switch (inlines) {
      [final ImageInline image] => ImageBlock(
        src: image.src,
        alt: image.alt,
        title: image.title,
        attributes: image.attributes,
      ),
      _ => ParagraphBlock(inlines, tight: tight),
    });
  }

  for (final TreeNode node in nodes) {
    if (isBlock(node)) {
      endLine();
      blocks.addAll(_buildElement(node as TreeElement));
    } else {
      line.add(node);
    }
  }
  endLine();
  return blocks;
}

List<Block> _buildElement(TreeElement element) {
  if (isBlockComponent(element.tag)) return <Block>[buildComponent(element)];
  final Set<String> attributes = element.attributes.keys.toSet();
  switch (element.tag) {
    case 'p' when attributes.isEmpty:
      return _buildFlow(
        element.children,
        isBlock: (TreeNode node) => _isBlock(node, betweenBlocks: false),
        tight: false,
      );
    case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6'
        when attributes.every((String name) => name == 'id'):
      return <Block>[
        HeadingBlock(
          buildInlines(element.children),
          level: int.parse(element.tag.substring(1)),
          id: element.attributes['id'],
        ),
      ];
    case 'hr' when attributes.isEmpty:
      return const <Block>[DividerBlock()];
    case 'blockquote' when attributes.isEmpty:
      return <Block>[QuoteBlock(buildBlocks(element.children))];
    case 'pre':
      return <Block>[_buildCode(element)];
  }
  return <Block>[
    _buildAlert(element) ??
        _buildList(element) ??
        _buildTable(element) ??
        HtmlBlock(
          element.tag,
          buildBlocks(element.children),
          attributes: element.attributes,
        ),
  ];
}

final RegExp _languageClass = RegExp(r'^lang(?:uage)?-(.+)$');
final RegExp _codeAttribute = RegExp(
  r'''([^\s=]+)(?:=(?:"([^"]*)"|'([^']*)'|(\S+)))?''',
);

CodeBlock _buildCode(TreeElement pre) {
  final TreeElement? code = pre.children.whereType<TreeElement>().firstOrNull;
  final Map<String, String> attributes = <String, String>{
    for (final RegExpMatch match in _codeAttribute.allMatches(
      pre.attributes['data-metadata'] ?? '',
    ))
      match.group(1)!: match.group(2) ?? match.group(3) ?? match.group(4) ?? '',
  };
  // A browser ignores a line break right after the tag.
  final String text = code == null
      ? pre.text.replaceFirst(RegExp(r'^\n'), '')
      : pre.text;
  final String source = text.endsWith('\n')
      ? text.substring(0, text.length - 1)
      : text;
  final String? language = code?.classes
      .map((String name) => _languageClass.firstMatch(name)?.group(1))
      .nonNulls
      .firstOrNull;
  return CodeBlock(
    source,
    language: language,
    title: attributes['title'],
    attributes: attributes,
    spans: _spansOf(source, language),
  );
}

/// Highlights whole lines, since some expressions look for the end of the last
/// one, and gives the spans of [code] alone.
List<CodeSpan> _spansOf(String code, String? language) {
  final List<CodeSpan> spans = highlightCode('$code\n', language: language);
  final CodeSpan last = spans.removeLast();
  return <CodeSpan>[
    ...spans,
    if (last.text != '\n')
      CodeSpan(last.text.substring(0, last.text.length - 1), last.kinds),
  ];
}

AlertBlock? _buildAlert(TreeElement element) {
  if (element.tag != 'div') return null;
  final Set<String> classes = element.classes;
  for (final AlertKind kind in AlertKind.values) {
    if (!classes.contains('markdown-alert-${kind.name}')) continue;
    bool isTitle(TreeNode node) =>
        node is TreeElement && node.classes.contains('markdown-alert-title');
    final String title = TreeElement.textOf(
      element.children.where(isTitle).toList(),
    ).trim();
    return AlertBlock(
      buildBlocks(<TreeNode>[
        for (final TreeNode child in element.children)
          if (!isTitle(child)) child,
      ]),
      kind: kind,
      title: title.isEmpty || title == kind.label ? null : title,
    );
  }
  return null;
}

/// The element children, or null when there is text between them.
List<TreeElement>? _elementsOf(TreeElement element) {
  final List<TreeElement> elements = <TreeElement>[];
  for (final TreeNode child in element.children) {
    switch (child) {
      case TreeText(isBlank: true):
        continue;
      case TreeText():
        return null;
      case TreeElement():
        elements.add(child);
    }
  }
  return elements;
}

ListBlock? _buildList(TreeElement element) {
  final bool ordered = element.tag == 'ol';
  if (!ordered && element.tag != 'ul') return null;
  final int? start = int.tryParse(element.attributes['start'] ?? '1');
  final List<TreeElement>? items = _elementsOf(element);
  final bool regular =
      start != null &&
      _hasOnly(element, const <String>{'start'}, 'contains-task-list') &&
      items != null &&
      items.every(
        (TreeElement item) =>
            item.tag == 'li' &&
            _hasOnly(item, const <String>{}, 'task-list-item'),
      );
  if (!regular) return null;
  return ListBlock(
    items.map(_buildListItem).toList(),
    ordered: ordered,
    start: start,
  );
}

bool _hasOnly(TreeElement element, Set<String> names, String className) =>
    element.attributes.entries.every(
      (MapEntry<String, String> entry) =>
          names.contains(entry.key) ||
          entry.key == 'class' && entry.value == className,
    );

/// A checkbox stands first in the item, or first in its first paragraph.
ListItem _buildListItem(TreeElement item) {
  final TreeNode? first = item.children.firstOrNull;
  if (first is TreeElement && _isCheckbox(first)) {
    return ListItem(
      buildBlocks(item.children.sublist(1)),
      checked: first.attributes.containsKey('checked'),
    );
  }
  if (first is TreeElement && first.tag == 'p') {
    final TreeNode? inner = first.children.firstOrNull;
    if (inner is TreeElement && _isCheckbox(inner)) {
      return ListItem(
        buildBlocks(<TreeNode>[
          first.withChildren(first.children.sublist(1)),
          ...item.children.skip(1),
        ]),
        checked: inner.attributes.containsKey('checked'),
      );
    }
  }
  return ListItem(buildBlocks(item.children));
}

bool _isCheckbox(TreeElement element) =>
    element.tag == 'input' && element.attributes['type'] == 'checkbox';

/// Null for a table with spans, styles or blocks in its cells.
TableBlock? _buildTable(TreeElement table) {
  if (table.tag != 'table' || table.attributes.isNotEmpty) return null;
  final List<List<TreeElement>>? head = _rowsOf(table, 'thead', 'th');
  final List<List<TreeElement>>? body = _rowsOf(table, 'tbody', 'td');
  if (head == null || body == null || head.length != 1) return null;
  final List<TreeElement> header = head.single;
  if (_elementsOf(table)!.length != (body.isEmpty ? 1 : 2)) return null;
  if (body.any((List<TreeElement> row) => row.length != header.length)) {
    return null;
  }
  TableCell cell(TreeElement source) =>
      TableCell(buildInlines(source.children));
  return TableBlock(
    alignments: <ColumnAlignment>[
      for (final TreeElement cell in header)
        ColumnAlignment.values.asNameMap()[cell.attributes['align']] ??
            ColumnAlignment.none,
    ],
    header: header.map(cell).toList(),
    rows: <List<TableCell>>[
      for (final List<TreeElement> row in body) row.map(cell).toList(),
    ],
  );
}

List<List<TreeElement>>? _rowsOf(
  TreeElement table,
  String section,
  String cellTag,
) {
  final List<List<TreeElement>> result = <List<TreeElement>>[];
  for (final TreeElement group in _elementsOf(table) ?? <TreeElement>[]) {
    if (group.tag != section) continue;
    if (group.attributes.isNotEmpty) return null;
    for (final TreeElement row in _elementsOf(group) ?? <TreeElement>[]) {
      final List<TreeElement>? cells = _elementsOf(row);
      final bool regular =
          row.tag == 'tr' &&
          row.attributes.isEmpty &&
          cells != null &&
          cells.every(
            (TreeElement cell) =>
                cell.tag == cellTag &&
                cell.attributes.keys.every((String key) => key == 'align') &&
                !cell.children.any(
                  (TreeNode node) => _isBlock(node, betweenBlocks: false),
                ),
          );
      if (!regular) return null;
      result.add(cells);
    }
  }
  return result;
}
