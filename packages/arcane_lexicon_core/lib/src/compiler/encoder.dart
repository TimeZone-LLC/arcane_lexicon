import 'dart:convert';

import '../model/block.dart';
import '../model/inline.dart';
import '../model/token.dart';

/// Writes blocks as compact JSON for `decodeBlocks`. Equal blocks always give
/// the same text.
String encodeBlocks(List<Block> blocks) => jsonEncode(_blocks(blocks));

List<Object?> _blocks(List<Block> blocks) => blocks.map(_block).toList();

List<Object?> _inlines(List<Inline> inlines) => inlines.map(_inline).toList();

/// Drops absent fields at the end, where they read as null anyway.
List<Object?> _short(List<Object?> values) {
  int length = values.length;
  while (values[length - 1] == null) {
    length--;
  }
  return values.sublist(0, length);
}

Map<String, String>? _attributes(Map<String, String> attributes) =>
    attributes.isEmpty ? null : attributes;

int _flag(bool value) => value ? 1 : 0;

Object _inline(Inline inline) => switch (inline) {
  TextInline() => inline.text,
  StrongInline() => <Object?>['b', ..._inlines(inline.children)],
  EmphasisInline() => <Object?>['i', ..._inlines(inline.children)],
  StrikethroughInline() => <Object?>['s', ..._inlines(inline.children)],
  CodeInline() => _short(<Object?>['c', inline.text, inline.color]),
  LinkInline() => <Object?>[
    'a',
    inline.href,
    inline.title,
    _attributes(inline.attributes),
    ..._inlines(inline.children),
  ],
  ImageInline() => _short(<Object?>[
    'img',
    inline.src,
    inline.alt,
    inline.title,
    _attributes(inline.attributes),
  ]),
  LineBreakInline() => const <Object?>['br'],
  HtmlInline() => <Object?>[
    'html',
    inline.tag,
    _attributes(inline.attributes),
    ..._inlines(inline.children),
  ],
  KbdInline() => <Object?>['kbd', inline.label],
  BadgeInline() => <Object?>[
    'badge',
    inline.tone?.name,
    ..._inlines(inline.children),
  ],
  IconInline() => <Object?>['icon', inline.icon, inline.size.name],
  TooltipInline() => <Object?>['tip', inline.tip, ..._inlines(inline.children)],
  FilePathInline() => <Object?>['path', inline.path, inline.icon],
};

List<Object?> _row(List<TableCell> cells) =>
    cells.map((TableCell cell) => _inlines(cell.content)).toList();

List<Object?> _item(ListItem item) => <Object?>[
  if (item.checked case final bool checked) _flag(checked),
  ..._blocks(item.children),
];

/// The length of each span and the letters of its kinds. A plain end is left
/// out.
String? _runs(List<CodeSpan> spans) {
  final StringBuffer runs = StringBuffer();
  for (final (int index, CodeSpan span) in spans.indexed) {
    if (index == spans.length - 1 && span.kinds.isEmpty) break;
    runs
      ..write(span.text.length)
      ..write(
        span.kinds.isEmpty
            ? '.'
            : span.kinds.map((TokenKind kind) => kind.letter).join(),
      );
  }
  return runs.isEmpty ? null : '$runs';
}

Object _block(Block block) => switch (block) {
  ParagraphBlock(tight: true, content: [final TextInline only]) => only.text,
  ParagraphBlock() => <Object?>[
    block.tight ? 't' : 'p',
    ..._inlines(block.content),
  ],
  HeadingBlock() => <Object?>[
    'h',
    block.level,
    block.id,
    ..._inlines(block.content),
  ],
  CodeBlock() => _short(<Object?>[
    'pre',
    block.code,
    block.language,
    _runs(block.spans),
    block.title,
    _attributes(block.attributes),
  ]),
  ListBlock() => <Object?>[
    if (block.ordered) ...<Object>['ol', block.start] else 'ul',
    ...block.items.map(_item),
  ],
  TableBlock() => <Object?>[
    'table',
    block.alignments
        .map(
          (ColumnAlignment alignment) =>
              alignment == ColumnAlignment.none ? '-' : alignment.name[0],
        )
        .join(),
    _row(block.header),
    ...block.rows.map(_row),
  ],
  QuoteBlock() => <Object?>['quote', ..._blocks(block.children)],
  AlertBlock() => <Object?>[
    'alert',
    block.kind.name,
    block.title,
    ..._blocks(block.children),
  ],
  DividerBlock() => const <Object?>['hr'],
  ImageBlock() => _short(<Object?>[
    'img',
    block.src,
    block.alt,
    block.title,
    _attributes(block.attributes),
  ]),
  HtmlBlock() => <Object?>[
    'html',
    block.tag,
    _attributes(block.attributes),
    ..._blocks(block.children),
  ],
  ComponentBlock() => <Object?>[
    ..._componentFields(block),
    if (block is TabsBlock)
      for (final TabItem tab in block.tabs)
        <Object?>[tab.label, ..._blocks(tab.children)]
    else
      ..._blocks(block.children),
  ],
};

List<Object?> _componentFields(ComponentBlock block) => switch (block) {
  SectionIndexBlock() => const <Object?>['index'],
  TabsBlock() => <Object?>['tabs', block.initialIndex],
  GroupBlock() => <Object?>['group', block.kind.name, block.columns],
  CardBlock() => <Object?>[
    'card',
    block.kind.name,
    block.title,
    block.label,
    block.href,
    block.icon,
  ],
  StepBlock() => <Object?>['step', block.title],
  DisclosureBlock() => <Object?>[
    'details',
    block.kind.name,
    block.title,
    _flag(block.initiallyOpen),
  ],
  BannerBlock() => <Object?>[
    'banner',
    block.title,
    block.tone.name,
    block.icon,
    block.href,
  ],
  PanelBlock() => <Object?>['panel', block.title, block.icon],
  FrameBlock() => <Object?>['frame', block.label, block.caption],
  UpdateBlock() => <Object?>['update', block.label, block.date],
  EndpointBlock() => <Object?>['endpoint', block.method, block.path],
  CodeGroupBlock() => <Object?>['codes', block.title],
  FieldBlock() => <Object?>[
    'field',
    block.name,
    block.type,
    _flag(block.isRequired),
    block.location,
  ],
  TreeFolderBlock() => <Object?>[
    'folder',
    block.name,
    _flag(block.initiallyOpen),
  ],
  TreeFileBlock() => <Object?>['file', block.name],
  ColorBlock() => <Object?>['color', block.label, block.value],
  ViewBlock() => <Object?>['view', block.title, block.icon],
};
