import 'model/block.dart';

/// One heading in the "On this page" list.
final class ContentsEntry {
  final String title;
  final String id;
  final List<ContentsEntry> children;

  const ContentsEntry({
    required this.title,
    required this.id,
    this.children = const <ContentsEntry>[],
  });
}

/// Lists level 2 headings with the level 3 headings below them, also those
/// nested in other blocks. Level 3 headings before the first level 2 heading
/// are left out, as are headings without an id or with the class `no_toc` and
/// those in tabs or folds, which may be out of sight.
List<ContentsEntry> contentsOf(List<Block> blocks) {
  final List<ContentsEntry> entries = <ContentsEntry>[];

  void visit(List<Block> blocks) {
    for (final Block block in blocks) {
      final ({int level, ContentsEntry entry})? heading = _headingOf(block);
      if (heading == null) {
        if (!_foldsAway(block)) visit(block.children);
      } else if (heading.level == 2) {
        entries.add(heading.entry);
      } else if (entries.isNotEmpty) {
        entries.last.children.add(heading.entry);
      }
    }
  }

  visit(blocks);
  return entries;
}

bool _foldsAway(Block block) =>
    block is TabsBlock ||
    block is DisclosureBlock ||
    block is TreeFolderBlock ||
    block is HtmlBlock && block.tag == 'details';

({int level, ContentsEntry entry})? _headingOf(Block block) {
  final (int level, String? id, String title)? heading = switch (block) {
    HeadingBlock(level: 2 || 3) => (block.level, block.id, block.text),
    HtmlBlock(tag: 'h2' || 'h3')
        when !(block.attributes['class'] ?? '').contains('no_toc') =>
      (
        int.parse(block.tag.substring(1)),
        block.attributes['id'],
        textOfBlocks(block.children),
      ),
    _ => null,
  };
  if (heading case (final int level, final String id, final String title)) {
    return (
      level: level,
      entry: ContentsEntry(title: title, id: id, children: <ContentsEntry>[]),
    );
  }
  return null;
}
