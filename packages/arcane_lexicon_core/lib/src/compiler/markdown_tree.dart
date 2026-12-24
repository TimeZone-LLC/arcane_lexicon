import 'dart:math' as math;

// ignore: implementation_imports
import 'package:html/src/token.dart' as html;
// ignore: implementation_imports
import 'package:html/src/tokenizer.dart' as html;
import 'package:markdown/markdown.dart' as md;

import 'inline_builder.dart' show isInlineComponent;

/// Markdown and embedded HTML as one element tree.
sealed class TreeNode {
  const TreeNode();

  String get text;
}

final class TreeText extends TreeNode {
  @override
  final String text;

  const TreeText(this.text);

  bool get isBlank => text.trim().isEmpty;
}

final class TreeElement extends TreeNode {
  /// Original spelling for tags in HTML blocks, lower case within text.
  final String tag;
  final Map<String, String> attributes;
  final List<TreeNode> children;

  const TreeElement(this.tag, this.attributes, this.children);

  @override
  String get text => textOf(children);

  Set<String> get classes => <String>{
    ...?attributes['class']
        ?.split(RegExp(r'\s+'))
        .where((String name) => name.isNotEmpty),
  };

  TreeElement withChildren(List<TreeNode> children) =>
      TreeElement(tag, attributes, children);

  static String textOf(List<TreeNode> nodes) =>
      nodes.map((TreeNode node) => node.text).join();
}

/// Parses a Markdown body without frontmatter. HTML comments are dropped.
List<TreeNode> parseMarkdownTree(String markdown) {
  final List<TreeNode> tree = _TreeReader().read(markdown);
  return _unwrapNestedLinks(_markCallouts(tree), insideLink: false);
}

class _HtmlText extends md.Text {
  _HtmlText(super.text);
}

/// Component tags with Markdown between them.
class _ComponentText extends md.Text {
  _ComponentText(super.text);
}

final RegExp _componentLine = RegExp(r'^\s*</?([A-Z][\w.]*)(?=[\s/>]|$)');

/// Keeps an HTML block apart from ordinary text, so that component tags in it
/// can enclose the Markdown that follows.
class _HtmlBlockSyntax extends md.HtmlBlockSyntax {
  const _HtmlBlockSyntax();

  static bool _isComponent(md.BlockParser parser) {
    final String? tag = _componentLine
        .firstMatch(parser.current.content)
        ?.group(1);
    return tag != null && !isInlineComponent(tag);
  }

  @override
  bool canParse(md.BlockParser parser) =>
      _isComponent(parser) || super.canParse(parser);

  @override
  bool canEndBlock(md.BlockParser parser) =>
      _isComponent(parser) || super.canEndBlock(parser);

  @override
  md.Node parse(md.BlockParser parser) => _isComponent(parser)
      ? _ComponentText(_componentLines(parser).join('\n'))
      : _HtmlText(
          parseChildLines(
            parser,
          ).map((md.Line line) => line.content).join('\n').trimRight(),
        );

  /// The lines up to the end tag of the component on the current line. One that
  /// never ends takes all of them.
  static List<String> _componentLines(md.BlockParser parser) {
    final List<String> lines = <String>[
      for (int i = 0; parser.peek(i) != null; i++) parser.peek(i)!.content,
    ];
    final String source = lines.join('\n');
    final List<String> open = <String>[];
    int end = source.length;
    for (final RegExpMatch match in _tagsIn(source)) {
      final String tag = match.namedGroup('name')!;
      if (match[0]!.startsWith('</')) {
        if (open.isNotEmpty && open.last == tag) open.removeLast();
      } else if (!match[0]!.endsWith('/>')) {
        open.add(tag);
      }
      if (open.isEmpty) {
        end = match.end;
        break;
      }
    }
    final int count = '\n'.allMatches(source.substring(0, end)).length + 1;
    for (int i = 0; i < count; i++) {
      parser.advance();
    }
    return lines.sublist(0, count);
  }
}

const Set<String> _voidTags = <String>{
  'area',
  'base',
  'br',
  'col',
  'embed',
  'hr',
  'img',
  'input',
  'link',
  'meta',
  'param',
  'source',
  'track',
  'wbr',
};

/// A fence, code in a line, or a tag, whichever comes first. Only the tag of a
/// component has a name.
final RegExp _componentTag = RegExp(
  r'^[ \t]*(`{3,}|~{3,})[^\n]*\n[^]*?(?:^[ \t]*\1[`~]*[ \t]*$|(?![^]))|'
  '`[^`\n]+`|'
  r"""</?(?<name>[A-Z][\w.]*)(?:"[^"]*"|'[^']*'|[^'">])*>""",
  multiLine: true,
);

/// The tags of components in [source] that are more than a part of a line.
Iterable<RegExpMatch> _tagsIn(String source) =>
    _componentTag.allMatches(source).where((RegExpMatch match) {
      final String? tag = match.namedGroup('name');
      return tag != null && !isInlineComponent(tag);
    });

final RegExp _blankLine = RegExp(r'\n[ \t]*\n');

final class _TreeReader {
  final md.Document _document = md.Document(
    blockSyntaxes: const <md.BlockSyntax>[_HtmlBlockSyntax()],
    extensionSet: md.ExtensionSet.gitHubWeb,
  );

  List<TreeNode> read(String markdown) => _build(_document.parse(markdown));

  List<TreeNode> _build(List<md.Node> nodes) {
    final List<TreeNode> top = <TreeNode>[];
    _addAll(nodes, <TreeElement>[
      TreeElement('', const <String, String>{}, top),
    ]);
    return top;
  }

  /// Puts [nodes] into the last of the [open] elements. Tags among them open
  /// and close more of these.
  void _addAll(List<md.Node> nodes, List<TreeElement> open) {
    for (final md.Node node in nodes) {
      switch (node) {
        case _ComponentText():
          _addComponents(node.text, open);
        case _HtmlText():
          _addTags(node.text, open);
          _addText('\n', open.last.children);
        case md.Text():
          node.text.contains('<') || node.text.contains('&')
              ? _addTags(node.text, open, inLine: true)
              : _addText(node.text, open.last.children);
        case md.Element():
          open.last.children.add(
            TreeElement(node.tag, <String, String>{
              'id': ?node.generatedId,
              for (final MapEntry<String, String> entry
                  in node.attributes.entries)
                entry.key: _decodeEntities(entry.value),
            }, _build(node.children ?? const <md.Node>[])),
          );
        default:
          throw FormatException('Unknown Markdown node ${node.runtimeType}');
      }
    }
  }

  void _addComponents(String source, List<TreeElement> open) {
    int from = 0;
    for (final RegExpMatch match in _tagsIn(source)) {
      _addMarkdown(source.substring(from, match.start), open);
      _addTags(match[0]!, open);
      from = match.end;
    }
    _addMarkdown(source.substring(from), open);
  }

  void _addMarkdown(String source, List<TreeElement> open) {
    if (source.trim().isEmpty) {
      _addText(source, open.last.children);
      return;
    }
    final List<md.Node> nodes = _document.parse(_withoutIndent(source));
    // One paragraph beside its tag is no more than the text of the component.
    if (nodes case [
      md.Element(tag: 'p', :final List<md.Node> children),
    ] when !_blankLine.hasMatch(source)) {
      _addAll(children, open);
    } else {
      _addAll(nodes, open);
    }
  }

  /// Reads tags into the stack of [open] elements, which later nodes continue
  /// to fill until the matching end tag. Tags [inLine] lose their case.
  static void _addTags(
    String source,
    List<TreeElement> open, {
    bool inLine = false,
  }) {
    final html.HtmlTokenizer tokenizer = html.HtmlTokenizer(
      source,
      lowercaseElementName: inLine,
    );
    while (tokenizer.moveNext()) {
      final html.Token token = tokenizer.current;
      switch (token) {
        case html.ParseErrorToken():
          if (!inLine &&
              token.data != 'expected-tag-name-but-got-question-mark') {
            throw FormatException('Invalid HTML (${token.data})', source);
          }
        case html.StartTagToken():
          final String tag = token.name ?? '';
          final TreeElement element = TreeElement(
            tag,
            token.data.map(
              (Object key, String value) =>
                  MapEntry<String, String>('$key', value),
            ),
            <TreeNode>[],
          );
          open.last.children.add(element);
          if (!token.selfClosing && !_voidTags.contains(tag)) open.add(element);
        case html.EndTagToken():
          if (open.last.tag == token.name) open.removeLast();
        case html.CharactersToken() || html.SpaceCharactersToken():
          _addText((token as html.StringToken).data, open.last.children);
        default:
          break;
      }
    }
  }
}

void _addText(String text, List<TreeNode> nodes) {
  if (nodes.lastOrNull case final TreeText before) {
    nodes.last = TreeText('${before.text}$text');
  } else {
    nodes.add(TreeText(text));
  }
}

/// Moves lines to the left by the space that all of them share. The first one
/// may have a tag before it, and does not count.
String _withoutIndent(String source) {
  final List<String> lines = source.split('\n');
  final Iterable<int> indents = lines
      .skip(1)
      .where((String line) => line.trim().isNotEmpty)
      .map((String line) => line.length - line.trimLeft().length);
  if (indents.isEmpty) return source.trimLeft();
  final int shared = indents.reduce(math.min);
  return <String>[
    lines.first.trimLeft(),
    for (final String line in lines.skip(1))
      line.length < shared ? '' : line.substring(shared),
  ].join('\n');
}

/// The Markdown parser escapes attribute values for direct HTML output.
String _decodeEntities(String value) => value
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

final RegExp _calloutMarker = RegExp(
  r'^\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\](?:[ \t]+([^\r\n]+))?(?:\r?\n)?',
  caseSensitive: false,
);

/// The Markdown parser leaves `> [!NOTE] Own title` as a quote. Gives such
/// quotes the element structure of an alert.
List<TreeNode> _markCallouts(List<TreeNode> nodes) => <TreeNode>[
  for (final TreeNode node in nodes)
    if (node is TreeElement)
      _markCallout(node) ?? node.withChildren(_markCallouts(node.children))
    else
      node,
];

TreeElement? _markCallout(TreeElement quote) {
  if (quote.tag != 'blockquote') return null;
  final TreeNode? first = quote.children.firstOrNull;
  if (first is! TreeElement || first.tag != 'p') return null;
  final TreeNode? opening = first.children.firstOrNull;
  if (opening is! TreeText) return null;
  final RegExpMatch? marker = _calloutMarker.firstMatch(opening.text);
  if (marker == null) return null;

  final String kind = marker.group(1)!.toLowerCase();
  final String rest = opening.text.substring(marker.end).trimLeft();
  final List<TreeNode> firstParagraph = <TreeNode>[
    if (rest.isNotEmpty) TreeText(rest),
    ...first.children.skip(1),
  ];
  return TreeElement(
    'div',
    <String, String>{'class': 'markdown-alert markdown-alert-$kind'},
    <TreeNode>[
      TreeElement(
        'p',
        const <String, String>{'class': 'markdown-alert-title'},
        <TreeNode>[TreeText(marker.group(2)?.trim() ?? '')],
      ),
      if (firstParagraph.isNotEmpty)
        first.withChildren(_markCallouts(firstParagraph)),
      ..._markCallouts(quote.children.skip(1).toList()),
    ],
  );
}

bool _isLink(TreeElement element) => switch (element.tag.toLowerCase()) {
  'a' => true,
  'banner' ||
  'card' ||
  'resource' ||
  'tile' => element.attributes['href']?.trim().isNotEmpty ?? false,
  _ => false,
};

/// Keeps the outer link only, since links cannot nest. The autolinker also
/// links an address used as link text.
List<TreeNode> _unwrapNestedLinks(
  List<TreeNode> nodes, {
  required bool insideLink,
}) {
  final List<TreeNode> result = <TreeNode>[];
  for (final TreeNode node in nodes) {
    if (node is! TreeElement) {
      result.add(node);
      continue;
    }
    final bool isLink = _isLink(node);
    final List<TreeNode> children = _unwrapNestedLinks(
      node.children,
      insideLink: insideLink || isLink,
    );
    if (isLink && insideLink) {
      result.addAll(children);
    } else {
      result.add(node.withChildren(children));
    }
  }
  return result;
}
