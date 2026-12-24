import '../model/inline.dart';
import 'component_attributes.dart';
import 'icon_names.dart';
import 'markdown_tree.dart';
import 'whitespace.dart';

/// Turns the nodes of one text block into inlines. Block elements, which only
/// occur here inside headings and table cells, become [HtmlInline].
List<Inline> buildInlines(List<TreeNode> nodes) =>
    _convertAll(collapseWhitespace(nodes, isAtom: _isAtom));

/// Whether [tag] is a component drawn within a line of text.
bool isInlineComponent(String tag) => const <String>{
  'badge',
  'filepath',
  'icon',
  'kbd',
  'key',
  'tooltip',
}.contains(tag.toLowerCase());

bool _isAtom(TreeElement element) =>
    element.tag == 'img' ||
    _isPlainCode(element) ||
    const <String>{
      'filepath',
      'icon',
      'kbd',
      'key',
    }.contains(element.tag.toLowerCase());

bool _isPlainCode(TreeElement element) =>
    element.tag == 'code' &&
    element.children.every(
      (TreeNode child) => child is TreeText || _swatchColor(child) != null,
    );

final RegExp _swatchStyle = RegExp(r'^background-color:(.+);$');

String? _swatchColor(TreeNode node) =>
    node is TreeElement && node.tag == 'span' && node.children.isEmpty
    ? _swatchStyle.firstMatch(node.attributes['style'] ?? '')?.group(1)
    : null;

List<Inline> _convertAll(List<TreeNode> nodes) => <Inline>[
  for (final TreeNode node in nodes)
    ...switch (node) {
      TreeText(text: '') => const <Inline>[],
      TreeText() => <Inline>[TextInline(node.text)],
      TreeElement(tag: 'p') => _convertAll(node.children),
      TreeElement() => <Inline>[?_convert(node)],
    },
];

Inline? _convert(TreeElement element) {
  final Attributes attributes = Attributes(element.attributes);
  switch (element.tag.toLowerCase()) {
    case 'kbd' || 'key':
      return KbdInline(
        _orDefault(
          attributes['key'] ?? attributes['label'] ?? element.text.trim(),
          'key',
        ),
      );
    case 'filepath':
      return FilePathInline(
        _orDefault(
          attributes['value'] ?? attributes['path'] ?? element.text.trim(),
          './path',
        ),
        icon: attributes.icon ?? iconNamed('file-text'),
      );
    case 'icon':
      return _icon(attributes);
    case 'badge':
      return BadgeInline(
        _convertAll(element.children),
        tone: attributes.tone('color'),
      );
    case 'tooltip':
      return TooltipInline(
        _convertAll(element.children),
        tip: attributes.nonEmpty('tip') ?? attributes.nonEmpty('text'),
      );
  }
  return switch (element.tag) {
    'br' => const LineBreakInline(),
    'img' => _image(element.attributes),
    'code' when _isPlainCode(element) => CodeInline(
      element.text,
      color: element.children.map(_swatchColor).nonNulls.firstOrNull,
    ),
    'a' when element.attributes.containsKey('href') => LinkInline(
      _convertAll(element.children),
      href: element.attributes['href']!,
      title: element.attributes['title'],
      attributes: _without(element.attributes, const <String>{'href', 'title'}),
    ),
    _ => _formatted(element),
  };
}

Inline _formatted(TreeElement element) {
  final List<Inline> children = _convertAll(element.children);
  if (element.attributes.isEmpty) {
    switch (element.tag) {
      case 'strong' || 'b':
        return StrongInline(children);
      case 'em' || 'i':
        return EmphasisInline(children);
      case 'del' || 's' || 'strike':
        return StrikethroughInline(children);
    }
  }
  return HtmlInline(element.tag, children, attributes: element.attributes);
}

ImageInline _image(Map<String, String> attributes) => ImageInline(
  src: attributes['src'] ?? '',
  alt: attributes['alt'] ?? '',
  title: attributes['title'],
  attributes: _without(attributes, const <String>{'src', 'alt', 'title'}),
);

IconInline? _icon(Attributes attributes) {
  final String? name = attributes.nonEmpty('name') ?? attributes['icon'];
  if (name == null || name.isEmpty) return null;
  final String? size = attributes['size']?.toLowerCase();
  return IconInline(
    iconNamed(name),
    size: IconInlineSize.values.firstWhere(
      (IconInlineSize value) => value.name == size,
      orElse: () => IconInlineSize.md,
    ),
  );
}

Map<String, String> _without(Map<String, String> source, Set<String> names) =>
    <String, String>{
      for (final MapEntry<String, String> entry in source.entries)
        if (!names.contains(entry.key)) entry.key: entry.value,
    };

String _orDefault(String value, String fallback) =>
    value.isEmpty ? fallback : value;
