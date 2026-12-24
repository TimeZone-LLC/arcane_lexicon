part of 'block.dart';

/// A component tag such as `<Card>`. Attribute defaults are already applied.
sealed class ComponentBlock extends BlockContainer {
  const ComponentBlock([super.children = const <Block>[]]);
}

/// `<SectionIndex />`. Its entries come from `LexiconBook.sectionIndex`.
final class SectionIndexBlock extends ComponentBlock {
  const SectionIndexBlock();
}

enum GroupKind {
  cards('CardGroup'),
  columns('Columns'),
  column('Column'),
  tiles('Tiles'),
  steps('Steps'),
  accordions('AccordionGroup'),
  resources('ResourceGrid'),
  fields('FieldGroup'),
  tree('Tree'),
  colors('Color');

  final String tag;

  const GroupKind(this.tag);
}

/// A tag that only arranges its children, such as `<CardGroup>` or `<Steps>`.
final class GroupBlock extends ComponentBlock {
  final GroupKind kind;

  /// Column count of `<Columns>`, 1 to 4.
  final int columns;

  const GroupBlock(super.children, {required this.kind, this.columns = 1});
}

enum CardKind {
  card('Card'),
  tile('Tile'),
  resource('Resource');

  final String tag;

  const CardKind(this.tag);
}

/// `<Card>`, `<Tile>` or `<Resource>`.
final class CardBlock extends ComponentBlock {
  final CardKind kind;
  final String title;

  /// Small line above the title of a resource.
  final String? label;
  final String? href;

  /// A letter of the icon font.
  final String? icon;

  const CardBlock(
    super.children, {
    required this.kind,
    required this.title,
    this.label,
    this.href,
    this.icon,
  });

  bool get isExternal => href != null && isExternalHref(href!);
}

final class StepBlock extends ComponentBlock {
  final String title;

  const StepBlock(super.children, {required this.title});
}

enum DisclosureKind {
  accordion('Accordion'),
  expandable('Expandable');

  final String tag;

  const DisclosureKind(this.tag);
}

/// `<Accordion>` or `<Expandable>`.
final class DisclosureBlock extends ComponentBlock {
  final DisclosureKind kind;
  final String title;
  final bool initiallyOpen;

  const DisclosureBlock(
    super.children, {
    required this.kind,
    required this.title,
    this.initiallyOpen = false,
  });
}

final class TabsBlock extends ComponentBlock {
  final List<TabItem> tabs;
  final int initialIndex;

  const TabsBlock(this.tabs, {this.initialIndex = 0});

  @override
  List<Block> get children => <Block>[
    for (final TabItem tab in tabs) ...tab.children,
  ];
}

final class TabItem {
  final String label;
  final List<Block> children;

  const TabItem(this.children, {required this.label});
}

final class BannerBlock extends ComponentBlock {
  final String title;

  final Tone tone;

  /// A letter of the icon font.
  final String icon;
  final String? href;

  const BannerBlock(
    super.children, {
    required this.title,
    required this.tone,
    required this.icon,
    this.href,
  });

  bool get isExternal => href != null && isExternalHref(href!);
}

final class PanelBlock extends ComponentBlock {
  final String? title;

  /// A letter of the icon font.
  final String? icon;

  const PanelBlock(super.children, {this.title, this.icon});
}

final class FrameBlock extends ComponentBlock {
  final String? label;
  final String? caption;

  const FrameBlock(super.children, {this.label, this.caption});
}

final class UpdateBlock extends ComponentBlock {
  final String label;
  final String? date;

  const UpdateBlock(super.children, {required this.label, this.date});
}

final class EndpointBlock extends ComponentBlock {
  /// HTTP method in upper case.
  final String method;
  final String path;

  const EndpointBlock({required this.method, required this.path});
}

final class CodeGroupBlock extends ComponentBlock {
  final String? title;

  const CodeGroupBlock(super.children, {this.title});
}

/// `<ParamField>` or `<ResponseField>`.
final class FieldBlock extends ComponentBlock {
  final String name;
  final String type;
  final bool isRequired;

  /// Where a request parameter goes, such as `query` or `body`. Null for a
  /// response field.
  final String? location;

  const FieldBlock(
    super.children, {
    required this.name,
    required this.type,
    this.isRequired = false,
    this.location,
  });
}

final class TreeFolderBlock extends ComponentBlock {
  final String name;
  final bool initiallyOpen;

  const TreeFolderBlock(
    super.children, {
    required this.name,
    this.initiallyOpen = false,
  });
}

final class TreeFileBlock extends ComponentBlock {
  final String name;

  const TreeFileBlock(super.children, {required this.name});
}

final class ColorBlock extends ComponentBlock {
  final String label;

  /// `#rgb` or `#rrggbb`, each also with an alpha value at the end.
  final String value;

  const ColorBlock(super.children, {required this.label, required this.value});

  /// The color as 0xAARRGGBB.
  int get argb => argbOf(value)!;

  /// Reads [value], or gives null for text that is no color.
  static int? argbOf(String value) {
    if (!_hexColor.hasMatch(value)) return null;
    final String digits = value.length < 6
        ? value.substring(1).split('').map((String digit) => digit * 2).join()
        : value.substring(1);
    final String alpha = digits.length == 8 ? digits.substring(6) : 'ff';
    return int.parse('$alpha${digits.substring(0, 6)}', radix: 16);
  }

  static final RegExp _hexColor = RegExp(
    r'^#(?:[0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$',
    caseSensitive: false,
  );
}

final class ViewBlock extends ComponentBlock {
  final String title;

  /// A letter of the icon font.
  final String? icon;

  const ViewBlock(super.children, {required this.title, this.icon});
}
