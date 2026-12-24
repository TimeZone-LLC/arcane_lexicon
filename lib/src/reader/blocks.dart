import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'code_block.dart';
import 'component_blocks.dart';
import 'icons.dart';
import 'inlines.dart';
import 'scope.dart';

/// Draws the blocks of a page one below the other.
class ArticleBlocks extends StatelessWidget {
  final List<Block> blocks;

  const ArticleBlocks(this.blocks, {super.key});

  @override
  Widget build(BuildContext context) =>
      StyledBox(children: BlockDrawing(ReaderScope.of(context)).all(blocks));
}

/// Draws blocks wherever they stand on a page.
final class BlockDrawing {
  final ReaderScope scope;
  final LexiconLook look;
  final InlineText text;
  late final ComponentDrawing _components = ComponentDrawing(this);

  BlockDrawing(this.scope) : look = scope.look, text = InlineText(scope);

  /// [depth] counts the bullet lists around the blocks, and [paragraph] is the
  /// look of the paragraphs among them. With [trims] they begin and end
  /// without the space that they keep to other blocks.
  List<Widget> all(
    List<Block> blocks, {
    int depth = 0,
    BoxStyle? paragraph,
    bool trims = false,
  }) => <Widget>[
    for (final (int index, Block block) in blocks.indexed)
      ..._draw(block, depth, paragraph ?? look.paragraph, <BoxStyle>[
        if (trims && index == 0) look.firstInComponent,
        if (trims && index == blocks.length - 1) look.lastInComponent,
      ]),
  ];

  /// [edges] come after the look of the block itself.
  List<Widget> _draw(
    Block block,
    int depth,
    BoxStyle paragraph,
    List<BoxStyle> edges,
  ) => switch (block) {
    HeadingBlock() => <Widget>[_heading(block, edges)],
    ParagraphBlock(tight: true) => text.of(block.content),
    ParagraphBlock() => <Widget>[
      StyledBox(
        tag: BoxTag.p,
        styles: <BoxStyle>[paragraph, ...edges],
        children: text.of(block.content),
      ),
    ],
    CodeBlock() => <Widget>[CodeView(block, frame: edges)],
    ListBlock() => <Widget>[_list(block, depth, edges)],
    TableBlock() => <Widget>[_table(block, edges)],
    QuoteBlock() => <Widget>[
      StyledBox(
        tag: BoxTag.blockquote,
        styles: <BoxStyle>[look.quote, ...edges],
        children: all(block.children, depth: depth),
      ),
    ],
    AlertBlock() => <Widget>[_alert(block, depth, edges)],
    DividerBlock() => <Widget>[
      StyledBox(tag: BoxTag.hr, styles: <BoxStyle>[look.rule, ...edges]),
    ],
    ImageBlock() => <Widget>[
      text.picture(block.src, block.alt, block.attributes),
    ],
    HtmlBlock() => <Widget>[
      StyledBox(
        tag: tagOf(block.tag) ?? BoxTag.div,
        id: block.attributes['id'],
        children: all(block.children, depth: depth),
      ),
    ],
    ComponentBlock() => <Widget>[_components.draw(block, depth, edges)],
  };

  Widget _heading(HeadingBlock block, List<BoxStyle> edges) {
    final BoxTag tag = tagOf('h${block.level}')!;
    final Widget title = StyledBox(
      tag: tag,
      id: block.id,
      styles: <BoxStyle>[
        ...look.heading(block.level),
        if (!block.isLinkable) ...edges,
      ],
      children: text.of(block.content, marksExternal: false),
    );
    if (!block.isLinkable) return title;
    return StyledBox(
      groups: const <String>[LookGroups.heading],
      styles: <BoxStyle>[...look.headingRow(block.level), ...edges],
      children: <Widget>[
        title,
        StyledBox.text(
          '#',
          tag: BoxTag.a,
          href: scope.placeOf(block.id!),
          semantics: BoxSemantics(label: 'Link to section: ${block.text}'),
          styles: <BoxStyle>[look.headingLink],
        ),
      ],
    );
  }

  static const List<BoxStyle> _bullets = <BoxStyle>[
    BoxStyle(marker: BoxMarker.disc),
    BoxStyle(marker: BoxMarker.circle),
    BoxStyle(marker: BoxMarker.square),
  ];
  static const BoxStyle _numbers = BoxStyle(marker: BoxMarker.number);

  Widget _list(ListBlock block, int depth, List<BoxStyle> edges) => StyledBox(
    tag: block.ordered ? BoxTag.ol : BoxTag.ul,
    styles: <BoxStyle>[
      look.list,
      block.ordered ? _numbers : _bullets[depth.clamp(0, 2)],
      ...edges,
    ],
    children: <Widget>[
      for (final (int index, ListItem item) in block.items.indexed)
        StyledBox(
          tag: BoxTag.li,
          number: block.ordered && index == 0 && block.start != 1
              ? block.start
              : null,
          styles: <BoxStyle>[
            look.listItem,
            if (index > 0) look.followingItem,
            if (item.checked != null) look.task,
          ],
          children: <Widget>[
            if (item.checked case final bool done) _mark(done: done),
            ...all(item.children, depth: depth + 1),
          ],
        ),
    ],
  );

  Widget _mark({required bool done}) => StyledBox(
    tag: BoxTag.span,
    semantics: BoxSemantics(role: BoxRole.img, label: done ? 'Done' : 'Open'),
    styles: <BoxStyle>[look.taskMark, if (done) look.taskDone],
    children: <Widget>[
      if (done)
        StyledDrawing(ReaderDrawings.check, styles: <BoxStyle>[look.taskCheck]),
    ],
  );

  Widget _alert(AlertBlock block, int depth, List<BoxStyle> edges) => StyledBox(
    styles: <BoxStyle>[look.alert, ...edges],
    children: <Widget>[
      StyledBox.text(
        block.label,
        tag: BoxTag.p,
        styles: <BoxStyle>[look.alertTitle(block.kind)],
      ),
      ...all(
        <Block>[
          for (final Block child in block.children)
            child is ParagraphBlock ? ParagraphBlock(child.content) : child,
        ],
        depth: depth,
        paragraph: look.alertText,
      ),
    ],
  );

  static const Map<ColumnAlignment, BoxStyle> _alignments =
      <ColumnAlignment, BoxStyle>{
        ColumnAlignment.left: BoxStyle(textAlign: TextAlign.left),
        ColumnAlignment.center: BoxStyle(textAlign: TextAlign.center),
        ColumnAlignment.right: BoxStyle(textAlign: TextAlign.right),
      };

  Widget _table(TableBlock block, List<BoxStyle> edges) {
    Widget row(List<TableCell> cells, BoxTag tag, List<BoxStyle> styles) =>
        StyledBox(
          tag: BoxTag.tr,
          children: <Widget>[
            for (final (int column, TableCell cell) in cells.indexed)
              StyledBox(
                tag: tag,
                styles: <BoxStyle>[
                  look.tableCell,
                  ...styles,
                  ?_alignments[block.alignments.elementAtOrNull(column)],
                ],
                children: text.of(cell.content),
              ),
          ],
        );
    return StyledBox(
      // The keyboard scrolls a table that is wider than the page.
      tabIndex: 0,
      semantics: const BoxSemantics(role: BoxRole.region, label: 'Table'),
      styles: <BoxStyle>[look.tableFrame, ...edges],
      children: <Widget>[
        StyledBox(
          tag: BoxTag.table,
          styles: <BoxStyle>[look.table],
          children: <Widget>[
            StyledBox(
              tag: BoxTag.thead,
              children: <Widget>[
                row(block.header, BoxTag.th, <BoxStyle>[look.tableHeading]),
              ],
            ),
            StyledBox(
              tag: BoxTag.tbody,
              children: <Widget>[
                for (final (int index, List<TableCell> cells)
                    in block.rows.indexed)
                  row(cells, BoxTag.td, <BoxStyle>[
                    if (index == block.rows.length - 1) look.lastRowCell,
                  ]),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

final Map<String, BoxTag> _tags = BoxTag.values.asNameMap();

/// The tag of an HTML element, or null for one that boxes do not know.
BoxTag? tagOf(String name) => _tags[name];
