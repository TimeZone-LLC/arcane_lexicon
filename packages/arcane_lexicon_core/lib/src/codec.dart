import 'dart:convert';

import 'model/block.dart';
import 'model/inline.dart';
import 'model/token.dart';

/// Reads the blocks of a page from the text that `encodeBlocks` writes: JSON
/// arrays that start with a type code, followed by the fields in a fixed
/// order and then the nested content.
List<Block> decodeBlocks(String source) =>
    _blocks(jsonDecode(source) as List<Object?>);

List<Block> _blocks(Iterable<Object?> source) => source.map(_block).toList();

List<Inline> _inlines(Iterable<Object?> source) => source.map(_inline).toList();

/// Takes fields from the front of one array. Missing fields read as null.
/// Callers name their arguments in the order of the array, since Dart
/// evaluates arguments from first to last.
class _Fields {
  final List<Object?> _values;
  int _next = 1;

  _Fields(this._values);

  Object? _take() => _next < _values.length ? _values[_next++] : null;

  String text() => _take()! as String;

  String? optional() => _take() as String?;

  int number() => _take()! as int;

  bool flag() => _take() == 1;

  T choice<T extends Enum>(List<T> values) => values.byName(text());

  Map<String, String> attributes() => switch (_take()) {
    final Map<String, Object?> map => map.cast<String, String>(),
    _ => const <String, String>{},
  };

  Iterable<Object?> get rest => _values.skip(_next);

  List<Block> blocks() => _blocks(rest);

  List<Inline> inlines() => _inlines(rest);
}

Inline _inline(Object? source) {
  if (source is String) return TextInline(source);
  final List<Object?> values = source! as List<Object?>;
  final _Fields fields = _Fields(values);
  return switch (values.first) {
    'b' => StrongInline(fields.inlines()),
    'i' => EmphasisInline(fields.inlines()),
    's' => StrikethroughInline(fields.inlines()),
    'c' => CodeInline(fields.text(), color: fields.optional()),
    'a' => LinkInline(
      href: fields.text(),
      title: fields.optional(),
      attributes: fields.attributes(),
      fields.inlines(),
    ),
    'img' => ImageInline(
      src: fields.text(),
      alt: fields.text(),
      title: fields.optional(),
      attributes: fields.attributes(),
    ),
    'br' => const LineBreakInline(),
    'html' => HtmlInline(
      fields.text(),
      attributes: fields.attributes(),
      fields.inlines(),
    ),
    'kbd' => KbdInline(fields.text()),
    'badge' => BadgeInline(
      tone: Tone.values.asNameMap()[fields.optional()],
      fields.inlines(),
    ),
    'icon' => IconInline(
      fields.text(),
      size: fields.choice(IconInlineSize.values),
    ),
    'tip' => TooltipInline(tip: fields.optional(), fields.inlines()),
    'path' => FilePathInline(fields.text(), icon: fields.text()),
    final Object? code => throw FormatException('Unknown inline "$code"'),
  };
}

const Map<String, ColumnAlignment> _alignments = <String, ColumnAlignment>{
  '-': ColumnAlignment.none,
  'l': ColumnAlignment.left,
  'c': ColumnAlignment.center,
  'r': ColumnAlignment.right,
};

TableCell _cell(Object? source) =>
    TableCell(_inlines(source! as List<Object?>));

List<TableCell> _row(Object? source) =>
    (source! as List<Object?>).map(_cell).toList();

ListItem _item(Object? source) {
  final List<Object?> values = source! as List<Object?>;
  return switch (values.firstOrNull) {
    final int checked => ListItem(
      _blocks(values.skip(1)),
      checked: checked == 1,
    ),
    _ => ListItem(_blocks(values)),
  };
}

TabItem _tab(Object? source) {
  final List<Object?> values = source! as List<Object?>;
  return TabItem(_blocks(values.skip(1)), label: values.first! as String);
}

final RegExp _run = RegExp(r'(\d+)(\D+)');
final Map<String, TokenKind> _kinds = <String, TokenKind>{
  for (final TokenKind kind in TokenKind.values) kind.letter: kind,
};

/// The runs of code are a length each, with a letter per kind from the outside
/// in or a dot for plain text. The text after them is plain.
CodeBlock _code(_Fields fields) {
  final String code = fields.text();
  final String? language = fields.optional();
  final String? runs = fields.optional();
  final List<CodeSpan> spans = <CodeSpan>[];
  int start = 0;
  for (final RegExpMatch run in _run.allMatches(runs ?? '')) {
    final int end = start + int.parse(run.group(1)!);
    spans.add(
      CodeSpan(code.substring(start, end), <TokenKind>[
        if (run.group(2) case final String letters when letters != '.')
          for (final String letter in letters.split(''))
            _kinds[letter] ?? (throw FormatException('Unknown kind "$letter"')),
      ]),
    );
    start = end;
  }
  if (start < code.length) spans.add(CodeSpan(code.substring(start)));
  return CodeBlock(
    code,
    language: language,
    spans: spans,
    title: fields.optional(),
    attributes: fields.attributes(),
  );
}

Block _block(Object? source) {
  if (source is String) {
    return ParagraphBlock(<Inline>[TextInline(source)], tight: true);
  }
  final List<Object?> values = source! as List<Object?>;
  final _Fields fields = _Fields(values);
  return switch (values.first) {
    'p' => ParagraphBlock(fields.inlines()),
    't' => ParagraphBlock(fields.inlines(), tight: true),
    'h' => HeadingBlock(
      level: fields.number(),
      id: fields.optional(),
      fields.inlines(),
    ),
    'pre' => _code(fields),
    'ul' => ListBlock(fields.rest.map(_item).toList()),
    'ol' => ListBlock(
      ordered: true,
      start: fields.number(),
      fields.rest.map(_item).toList(),
    ),
    'table' => TableBlock(
      alignments: <ColumnAlignment>[
        for (final String letter in fields.text().split(''))
          _alignments[letter]!,
      ],
      header: _row(fields._take()),
      rows: fields.rest.map(_row).toList(),
    ),
    'quote' => QuoteBlock(fields.blocks()),
    'alert' => AlertBlock(
      kind: fields.choice(AlertKind.values),
      title: fields.optional(),
      fields.blocks(),
    ),
    'hr' => const DividerBlock(),
    'img' => ImageBlock(
      src: fields.text(),
      alt: fields.text(),
      title: fields.optional(),
      attributes: fields.attributes(),
    ),
    'html' => HtmlBlock(
      fields.text(),
      attributes: fields.attributes(),
      fields.blocks(),
    ),
    final Object? code => _component('$code', fields),
  };
}

ComponentBlock _component(String code, _Fields fields) => switch (code) {
  'index' => const SectionIndexBlock(),
  'group' => GroupBlock(
    kind: fields.choice(GroupKind.values),
    columns: fields.number(),
    fields.blocks(),
  ),
  'card' => CardBlock(
    kind: fields.choice(CardKind.values),
    title: fields.text(),
    label: fields.optional(),
    href: fields.optional(),
    icon: fields.optional(),
    fields.blocks(),
  ),
  'step' => StepBlock(title: fields.text(), fields.blocks()),
  'details' => DisclosureBlock(
    kind: fields.choice(DisclosureKind.values),
    title: fields.text(),
    initiallyOpen: fields.flag(),
    fields.blocks(),
  ),
  'tabs' => TabsBlock(
    initialIndex: fields.number(),
    fields.rest.map(_tab).toList(),
  ),
  'banner' => BannerBlock(
    title: fields.text(),
    tone: fields.choice(Tone.values),
    icon: fields.text(),
    href: fields.optional(),
    fields.blocks(),
  ),
  'panel' => PanelBlock(
    title: fields.optional(),
    icon: fields.optional(),
    fields.blocks(),
  ),
  'frame' => FrameBlock(
    label: fields.optional(),
    caption: fields.optional(),
    fields.blocks(),
  ),
  'update' => UpdateBlock(
    label: fields.text(),
    date: fields.optional(),
    fields.blocks(),
  ),
  'endpoint' => EndpointBlock(method: fields.text(), path: fields.text()),
  'codes' => CodeGroupBlock(title: fields.optional(), fields.blocks()),
  'field' => FieldBlock(
    name: fields.text(),
    type: fields.text(),
    isRequired: fields.flag(),
    location: fields.optional(),
    fields.blocks(),
  ),
  'folder' => TreeFolderBlock(
    name: fields.text(),
    initiallyOpen: fields.flag(),
    fields.blocks(),
  ),
  'file' => TreeFileBlock(name: fields.text(), fields.blocks()),
  'color' => ColorBlock(
    label: fields.text(),
    value: fields.text(),
    fields.blocks(),
  ),
  'view' => ViewBlock(
    title: fields.text(),
    icon: fields.optional(),
    fields.blocks(),
  ),
  _ => throw FormatException('Unknown block "$code"'),
};
