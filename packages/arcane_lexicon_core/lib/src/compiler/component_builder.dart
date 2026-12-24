import '../model/block.dart';
import '../model/inline.dart';
import 'block_builder.dart';
import 'component_attributes.dart';
import 'icon_names.dart';
import 'markdown_tree.dart';

const Set<String> _exactTags = <String>{
  'Accordion',
  'AccordionGroup',
  'Banner',
  'Card',
  'CardGroup',
  'CodeGroup',
  'Color',
  'Color.Item',
  'Column',
  'Columns',
  'Expandable',
  'FieldGroup',
  'Frame',
  'Panel',
  'ParamField',
  'ResponseField',
  'SectionIndex',
  'Step',
  'Steps',
  'Tabs',
  'Tile',
  'Tiles',
  'Tree',
  'Tree.File',
  'Tree.Folder',
  'Update',
  'View',
};

/// Tags known in any case, which includes their lower-case form within text.
const Set<String> _anyCaseTags = <String>{
  'caution',
  'check',
  'endpoint',
  'important',
  'info',
  'note',
  'resource',
  'resourcegrid',
  'tip',
  'warning',
};

bool isBlockComponent(String tag) =>
    _exactTags.contains(tag) || _anyCaseTags.contains(tag.toLowerCase());

Block buildComponent(TreeElement element) {
  final Attributes attributes = Attributes(element.attributes);
  final List<Block> children = buildBlocks(element.children);

  GroupBlock group(GroupKind kind) => GroupBlock(children, kind: kind);

  FieldBlock field({required String name, String? location}) => FieldBlock(
    children,
    name: name,
    type: attributes['type'] ?? 'string',
    isRequired: attributes.flag('required'),
    location: location,
  );

  switch (element.tag) {
    case 'SectionIndex':
      return const SectionIndexBlock();
    case 'CardGroup':
      return group(GroupKind.cards);
    case 'Column':
      return group(GroupKind.column);
    case 'Tiles':
      return group(GroupKind.tiles);
    case 'Steps':
      return group(GroupKind.steps);
    case 'AccordionGroup':
      return group(GroupKind.accordions);
    case 'FieldGroup':
      return group(GroupKind.fields);
    case 'Tree':
      return group(GroupKind.tree);
    case 'Color':
      return group(GroupKind.colors);
    case 'Columns':
      return GroupBlock(
        children,
        kind: GroupKind.columns,
        columns: attributes.integer('cols', fallback: 2, min: 1, max: 4),
      );
    case 'Card':
      return CardBlock(
        children,
        kind: CardKind.card,
        title: attributes['title'] ?? 'Card',
        href: attributes.nonEmpty('href'),
        icon: attributes.icon,
      );
    case 'Tile':
      return CardBlock(
        children,
        kind: CardKind.tile,
        title: attributes['title'] ?? 'Tile',
        href: attributes.nonEmpty('href'),
        icon: attributes.icon,
      );
    case 'Step':
      return StepBlock(children, title: attributes['title'] ?? 'Step');
    case 'Accordion':
      return DisclosureBlock(
        children,
        kind: DisclosureKind.accordion,
        title: attributes['title'] ?? 'Section',
        initiallyOpen:
            attributes.flag('defaultopen') || attributes.flag('open'),
      );
    case 'Expandable':
      return DisclosureBlock(
        children,
        kind: DisclosureKind.expandable,
        title: attributes['title'] ?? 'Details',
        initiallyOpen: attributes.flag('defaultopen'),
      );
    case 'Tabs':
      return _buildTabs(element);
    case 'Banner':
      return _buildBanner(attributes, children);
    case 'Panel':
      return PanelBlock(
        children,
        title: attributes.nonEmpty('title'),
        icon: attributes.icon,
      );
    case 'Frame':
      return FrameBlock(
        children,
        label: attributes.nonEmpty('label'),
        caption: attributes.nonEmpty('caption'),
      );
    case 'Update':
      return UpdateBlock(
        children,
        label: attributes['label'] ?? 'Updated',
        date: attributes.nonEmpty('date'),
      );
    case 'CodeGroup':
      return CodeGroupBlock(children, title: attributes.nonEmpty('title'));
    case 'ParamField':
      final String location = _parameterLocation(attributes);
      return field(
        name:
            attributes.nonEmpty(location) ??
            attributes.nonEmpty('name') ??
            'field',
        location: location,
      );
    case 'ResponseField':
      return field(name: attributes['name'] ?? 'field');
    case 'Tree.Folder':
      return TreeFolderBlock(
        children,
        name: attributes['name'] ?? 'folder',
        initiallyOpen: attributes.flag('defaultopen'),
      );
    case 'Tree.File':
      return TreeFileBlock(
        children,
        name: attributes['name'] ?? attributes['label'] ?? 'file',
      );
    case 'Color.Item':
      final String value =
          attributes['value'] ?? attributes['hex'] ?? '#6b7280';
      if (ColorBlock.argbOf(value) == null) {
        throw FormatException('Unknown color "$value", expected #rrggbb');
      }
      return ColorBlock(
        children,
        label: attributes['label'] ?? attributes['name'] ?? value,
        value: value,
      );
    case 'View':
      return ViewBlock(
        children,
        title: attributes['title'] ?? attributes['name'] ?? 'View',
        icon: attributes.icon,
      );
  }

  switch (element.tag.toLowerCase()) {
    case 'resourcegrid':
      return group(GroupKind.resources);
    case 'resource':
      return CardBlock(
        children,
        kind: CardKind.resource,
        title: attributes['title'] ?? 'Resource',
        label: attributes.nonEmpty('label'),
        href: attributes.nonEmpty('href'),
        icon: attributes.icon ?? iconNamed('book-open'),
      );
    case 'endpoint':
      final String path =
          attributes['path'] ?? attributes['url'] ?? element.text.trim();
      return EndpointBlock(
        method: (attributes['method'] ?? 'GET').toUpperCase(),
        path: path.isEmpty ? '/' : path,
      );
    case final String tag:
      return _buildCallout(tag, attributes, children);
  }
}

TabsBlock _buildTabs(TreeElement element) {
  final List<TreeElement> items = element.children
      .whereType<TreeElement>()
      .where((TreeElement child) => child.tag == 'TabItem')
      .toList();
  if (items.isEmpty) throw const FormatException('<Tabs> needs a <TabItem>');
  final int initial = items.indexWhere(
    (TreeElement item) =>
        item.attributes['value'] == element.attributes['defaultvalue'],
  );
  return TabsBlock(<TabItem>[
    for (final TreeElement item in items)
      TabItem(
        buildBlocks(item.children),
        label: item.attributes['label'] ?? '',
      ),
  ], initialIndex: initial < 0 ? 0 : initial);
}

BannerBlock _buildBanner(Attributes attributes, List<Block> children) {
  final Tone tone = attributes.tone('type') ?? Tone.info;
  return BannerBlock(
    children,
    title: attributes['title'] ?? 'Notice',
    tone: tone,
    icon:
        attributes.icon ??
        iconNamed(switch (tone) {
          Tone.info => 'info',
          Tone.success => 'check-circle',
          Tone.warning => 'triangle-alert',
          Tone.danger => 'octagon-alert',
        }),
    href: attributes.nonEmpty('href'),
  );
}

String _parameterLocation(Attributes attributes) =>
    const <String>[
      'path',
      'body',
      'header',
      'query',
    ].where(attributes.has).firstOrNull ??
    attributes['in'] ??
    'query';

final RegExp _markerPrefix = RegExp(
  r'^\[!(?:NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*',
  caseSensitive: false,
);

AlertBlock _buildCallout(
  String tag,
  Attributes attributes,
  List<Block> children,
) {
  final AlertKind kind = switch (tag) {
    'info' => AlertKind.note,
    'check' => AlertKind.tip,
    _ => AlertKind.values.byName(tag),
  };
  final String title =
      (attributes['title'] ?? tag[0].toUpperCase() + tag.substring(1))
          .replaceFirst(_markerPrefix, '')
          .trim();
  return AlertBlock(
    children,
    kind: kind,
    title: title.isEmpty || title == kind.label ? null : title,
  );
}
