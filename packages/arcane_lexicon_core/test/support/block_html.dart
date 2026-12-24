import 'dart:convert';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';

/// Plain HTML for typed blocks, with the class names of Lexicon 4 only where
/// [canonicalHtml] tells wrappers from content by them.
String blocksToHtml(List<Block> blocks, {LexiconBook? book}) =>
    _BlockHtml(book).blocks(blocks);

class _BlockHtml {
  final LexiconBook? book;

  const _BlockHtml(this.book);

  static const HtmlEscape _escape = HtmlEscape();

  String _tag(
    String name,
    String content, [
    Map<String, String?> attributes = const <String, String?>{},
  ]) {
    final String written = <String>[
      for (final MapEntry<String, String?> entry in attributes.entries)
        if (entry.value case final String value)
          ' ${entry.key}="${_escape.convert(value)}"',
    ].join();
    return '<$name$written>$content</$name>';
  }

  String _text(String text) => _escape.convert(text);

  String _wrap(String content) => '<div class="kb-x">$content</div>';

  String _label(String? text) => text == null ? '' : _wrap(_text(text));

  String blocks(List<Block> blocks) => blocks.map(_block).join();

  String _block(Block block) => switch (block) {
    HeadingBlock() => _tag('h${block.level}', _line(block.content), {
      'id': block.id,
    }),
    ParagraphBlock(tight: true) => _line(block.content),
    ParagraphBlock() => _tag('p', _line(block.content)),
    CodeBlock() => _tag(
      'pre',
      _tag('code', _text(block.code), {
        'class': block.language == null ? null : 'language-${block.language}',
      }),
    ),
    ListBlock() => _tag(
      block.ordered ? 'ol' : 'ul',
      block.items.map(_item).join(),
      {'start': block.start == 1 ? null : '${block.start}'},
    ),
    TableBlock() => _table(block),
    QuoteBlock() => _tag('blockquote', blocks(block.children)),
    AlertBlock() => _tag(
      'div',
      _tag('p', _text(block.label), {'class': 'markdown-alert-title'}) +
          blocks(block.children),
      {'class': 'markdown-alert-${block.kind.name}'},
    ),
    DividerBlock() => '<hr>',
    ImageBlock() => _tag('p', _line([_inlineImage(block)])),
    HtmlBlock() => _tag(block.tag, blocks(block.children), block.attributes),
    ComponentBlock() => _component(block),
  };

  ImageInline _inlineImage(ImageBlock block) => ImageInline(
    src: block.src,
    alt: block.alt,
    title: block.title,
    attributes: block.attributes,
  );

  String _item(ListItem item) => _tag(
    'li',
    '${switch (item.checked) {
      null => '',
      true => '<input type="checkbox" checked="true">',
      false => '<input type="checkbox">',
    }}${blocks(item.children)}',
  );

  String _table(TableBlock table) {
    String row(String tag, List<TableCell> cells) => _tag(
      'tr',
      <String>[
        for (final (int column, TableCell cell) in cells.indexed)
          _tag(tag, _line(cell.content), {
            'align': table.alignments[column] == ColumnAlignment.none
                ? null
                : table.alignments[column].name,
          }),
      ].join(),
    );
    final String body = table.rows
        .map((List<TableCell> cells) => row('td', cells))
        .join();
    return _tag(
      'table',
      _tag('thead', row('th', table.header)) +
          (body.isEmpty ? '' : _tag('tbody', body)),
    );
  }

  String _linked(String? href, String content) =>
      href == null ? _wrap(content) : _tag('a', _wrap(content), {'href': href});

  String _details(String title, bool open, List<Block> children) => _tag(
    'details',
    _tag('summary', _wrap(_text(title))) + _wrap(blocks(children)),
    {'open': open ? '' : null},
  );

  String _component(ComponentBlock block) {
    final String children = blocks(block.children);
    return switch (block) {
      SectionIndexBlock() => _sectionIndex(),
      GroupBlock(kind: GroupKind.tree) => _tag('ul', children),
      GroupBlock() => _wrap(children),
      CardBlock() => _linked(
        block.href ?? (block.kind == CardKind.card ? '#' : null),
        '${_label(block.label)}${_label(block.title)}${_wrap(children)}',
      ),
      StepBlock() => _label(block.title) + _wrap(children),
      DisclosureBlock() => _details(
        block.title,
        block.initiallyOpen,
        block.children,
      ),
      TabsBlock() =>
        block.tabs.map((TabItem tab) => _wrap(blocks(tab.children))).join(),
      BannerBlock() => _linked(
        block.href,
        _label(block.title) + _wrap(children),
      ),
      PanelBlock() => _label(block.title) + _wrap(children),
      FrameBlock() =>
        _label(block.label) + _wrap(children) + _label(block.caption),
      UpdateBlock() =>
        _label(block.label) + _label(block.date) + _wrap(children),
      EndpointBlock() => _label(block.method) + _label(block.path),
      CodeGroupBlock() => _label(block.title) + _wrap(children),
      FieldBlock() =>
        _label(block.name) +
            _label(block.location) +
            _label(block.type) +
            _label(block.isRequired ? 'required' : null) +
            _wrap(children),
      TreeFolderBlock() => _tag(
        'li',
        _tag(
          'details',
          _tag('summary', _label(block.name)) + _tag('ul', children),
          {'open': block.initiallyOpen ? '' : null},
        ),
      ),
      TreeFileBlock() => _tag('li', _label(block.name) + _wrap(children)),
      ColorBlock() =>
        _label(block.label) + _label(block.value) + _wrap(children),
      ViewBlock() => _label(block.title) + _wrap(children),
    };
  }

  String _sectionIndex() => _tag(
    'ul',
    <String>[
      for (final SectionSummary summary
          in book?.sectionIndex ?? const <SectionSummary>[])
        _tag(
          'li',
          <String>[
            _tag(
              'h3',
              _tag('a', _text(summary.title), {'href': summary.route}),
            ),
            _tag('p', _text(summary.countLabel)),
            if (summary.description case final String text)
              _tag('p', _text(text)),
            _tag(
              'ul',
              <String>[
                for (final SectionLink link in summary.links)
                  _tag(
                    'li',
                    _tag('a', _text(link.label), {'href': link.route}) +
                        _text(link.countLabel ?? ''),
                  ),
              ].join(),
            ),
          ].join(),
        ),
    ].join(),
  );

  String _line(List<Inline> inlines) => inlines.map(_inline).join();

  String _inline(Inline inline) => switch (inline) {
    TextInline() => _text(inline.text),
    StrongInline() => _tag('strong', _line(inline.children)),
    EmphasisInline() => _tag('em', _line(inline.children)),
    StrikethroughInline() => _tag('del', _line(inline.children)),
    LinkInline() => _tag('a', _line(inline.children), {
      'href': inline.href,
      'title': inline.title,
      ...inline.attributes,
    }),
    CodeInline() || FilePathInline() => _tag('code', _text(inline.text)),
    ImageInline() => _tag('img', '', {
      'src': inline.src,
      'alt': inline.alt,
      'title': inline.title,
      ...inline.attributes,
    }).replaceFirst('</img>', ''),
    LineBreakInline() => '<br>',
    HtmlInline() => _tag(inline.tag, _line(inline.children), inline.attributes),
    KbdInline() => _tag('kbd', _text(inline.label)),
    BadgeInline() => _tag('span', _line(inline.children)),
    TooltipInline() => _tag('span', _line(inline.children)),
    IconInline() => '',
  };
}
