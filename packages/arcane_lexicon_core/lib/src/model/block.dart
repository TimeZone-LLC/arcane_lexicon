import 'inline.dart';
import 'token.dart';

part 'component.dart';

/// One vertical piece of a page.
sealed class Block {
  const Block();

  /// Blocks nested directly inside this one, in reading order.
  List<Block> get children => const <Block>[];
}

/// Shared base of blocks whose only content is other blocks.
sealed class BlockContainer extends Block {
  @override
  final List<Block> children;

  const BlockContainer(this.children);
}

final class HeadingBlock extends Block {
  /// 1 to 6.
  final int level;

  /// Anchor name. Headings with the same text share one id.
  final String? id;
  final List<Inline> content;

  const HeadingBlock(this.content, {required this.level, this.id});

  String get text => Inline.textOf(content);

  /// Whether the heading carries a link to itself.
  bool get isLinkable => id != null && (level == 2 || level == 3);
}

final class ParagraphBlock extends Block {
  final List<Inline> content;

  /// Text placed straight into its container without paragraph spacing, as in
  /// a tight list item.
  final bool tight;

  const ParagraphBlock(this.content, {this.tight = false});
}

final class CodeBlock extends Block {
  /// Source without the newline before the closing fence.
  final String code;
  final String? language;
  final String? title;

  /// Everything after the language in the fence line, such as `title="a.yml"`.
  /// A name without a value maps to an empty string.
  final Map<String, String> attributes;
  final List<CodeSpan>? _spans;

  const CodeBlock(
    this.code, {
    this.language,
    this.title,
    this.attributes = const <String, String>{},
    List<CodeSpan>? spans,
  }) : _spans = spans;

  /// The [code] in runs of one meaning each. It is a single plain one where the
  /// compiler does not know the language.
  List<CodeSpan> get spans =>
      _spans ?? <CodeSpan>[if (code.isNotEmpty) CodeSpan(code)];
}

enum ListKind { bullet, numbered, task }

final class ListBlock extends Block {
  final List<ListItem> items;
  final bool ordered;

  /// Number of the first item of a numbered list.
  final int start;

  const ListBlock(this.items, {this.ordered = false, this.start = 1});

  ListKind get kind => items.any((ListItem item) => item.checked != null)
      ? ListKind.task
      : ordered
      ? ListKind.numbered
      : ListKind.bullet;

  /// Whether the items are set without paragraph spacing.
  bool get tight => !items
      .expand((ListItem item) => item.children)
      .any((Block block) => block is ParagraphBlock && !block.tight);

  @override
  List<Block> get children => <Block>[
    for (final ListItem item in items) ...item.children,
  ];
}

final class ListItem {
  final List<Block> children;

  /// Checkbox state, or null for an item without a checkbox.
  final bool? checked;

  const ListItem(this.children, {this.checked});
}

enum ColumnAlignment { none, left, center, right }

final class TableBlock extends Block {
  /// One entry per column.
  final List<ColumnAlignment> alignments;
  final List<TableCell> header;
  final List<List<TableCell>> rows;

  const TableBlock({
    required this.alignments,
    required this.header,
    required this.rows,
  });
}

final class TableCell {
  final List<Inline> content;

  const TableCell(this.content);

  String get text => Inline.textOf(content);
}

final class QuoteBlock extends BlockContainer {
  const QuoteBlock(super.children);
}

enum AlertKind {
  note('Note'),
  tip('Tip'),
  important('Important'),
  warning('Warning'),
  caution('Caution');

  final String label;

  const AlertKind(this.label);
}

final class AlertBlock extends BlockContainer {
  final AlertKind kind;

  /// Title written by the author, or null when the page names none.
  final String? title;

  const AlertBlock(super.children, {required this.kind, this.title});

  /// The title to show.
  String get label => title ?? kind.label;
}

final class DividerBlock extends Block {
  const DividerBlock();
}

/// An image that stands alone between blocks.
final class ImageBlock extends Block {
  final String src;
  final String alt;
  final String? title;

  /// Attributes of an HTML image other than those above, such as `width`.
  final Map<String, String> attributes;

  const ImageBlock({
    required this.src,
    this.alt = '',
    this.title,
    this.attributes = const <String, String>{},
  });
}

/// An HTML element that is neither Markdown nor a known component. Site
/// components are found by [tag], which keeps its original case.
final class HtmlBlock extends BlockContainer {
  final String tag;
  final Map<String, String> attributes;

  const HtmlBlock(
    this.tag,
    super.children, {
    this.attributes = const <String, String>{},
  });
}

/// The visible text of [blocks], one line per text block.
String textOfBlocks(List<Block> blocks) {
  final List<String> lines = <String>[];

  void visit(List<Block> blocks) {
    for (final Block block in blocks) {
      switch (block) {
        case HeadingBlock():
          lines.add(block.text);
        case ParagraphBlock():
          lines.add(Inline.textOf(block.content));
        case CodeBlock():
          lines.add(block.code);
        case TableBlock():
          for (final List<TableCell> row in <List<TableCell>>[
            block.header,
            ...block.rows,
          ]) {
            lines.add(row.map((TableCell cell) => cell.text).join(' '));
          }
        default:
          visit(block.children);
      }
    }
  }

  visit(blocks);
  return lines.where((String line) => line.isNotEmpty).join('\n');
}
