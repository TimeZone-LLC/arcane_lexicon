import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'blocks.dart';
import 'code_block.dart';
import 'disclosure.dart';
import 'icons.dart';
import 'scope.dart';
import 'section_index.dart';
import 'tabs.dart';

/// Draws the components that a page names with a tag, such as `<Card>`.
final class ComponentDrawing {
  final BlockDrawing blocks;
  final ReaderScope scope;
  final LexiconLook look;

  /// How many sets of tabs it has drawn.
  int _tabSets = 0;

  ComponentDrawing(this.blocks) : scope = blocks.scope, look = blocks.look;

  /// [edges] come after the look of the component itself.
  Widget draw(ComponentBlock block, int depth, List<BoxStyle> edges) =>
      switch (block) {
        SectionIndexBlock() => const SectionIndex(),
        GroupBlock() => _group(block, depth, edges),
        CardBlock() => _rows(<Widget>[_card(block, depth)], edges),
        StepBlock() => _steps(<Block>[block], depth, edges),
        DisclosureBlock() => _rows(<Widget>[_disclosure(block, depth)], edges),
        TabsBlock() => _tabs(block, depth, edges),
        BannerBlock() => _banner(block, depth, edges),
        PanelBlock() => _panel(block, depth, edges),
        FrameBlock() => _frame(block, depth, edges),
        UpdateBlock() => _update(block, depth, edges),
        EndpointBlock() => _endpoint(block, edges),
        CodeGroupBlock() => _codeGroup(block, depth, edges),
        FieldBlock() => _rows(<Widget>[_field(block, depth)], edges),
        TreeFolderBlock() ||
        TreeFileBlock() => _tree(<Block>[block], depth, edges),
        ColorBlock() => _rows(<Widget>[_color(block, depth)], edges),
        ViewBlock() => _view(block, depth, edges),
      };

  Widget _group(GroupBlock block, int depth, List<BoxStyle> edges) =>
      switch (block.kind) {
        GroupKind.cards ||
        GroupKind.tiles ||
        GroupKind.resources ||
        GroupKind.accordions ||
        GroupKind.fields ||
        GroupKind.colors => _rows(_members(block.children, depth), edges),
        GroupKind.columns => StyledBox(
          styles: <BoxStyle>[look.columns(block.columns), ...edges],
          children: <Widget>[
            for (final Block child in block.children)
              if (child case GroupBlock(kind: GroupKind.column))
                _column(child.children, depth)
              else
                _column(<Block>[child], depth),
          ],
        ),
        GroupKind.column => _column(block.children, depth),
        GroupKind.steps => _steps(block.children, depth, edges),
        GroupKind.tree => _tree(block.children, depth, edges),
      };

  Widget _rows(List<Widget> rows, List<BoxStyle> edges) =>
      StyledBox(styles: <BoxStyle>[look.rows, ...edges], children: rows);

  /// Draws the parts of a group without the lines that they have alone.
  List<Widget> _members(List<Block> members, int depth) => <Widget>[
    for (final Block member in members)
      ...switch (member) {
        CardBlock() => <Widget>[_card(member, depth)],
        DisclosureBlock() => <Widget>[_disclosure(member, depth)],
        FieldBlock() => <Widget>[_field(member, depth)],
        ColorBlock() => <Widget>[_color(member, depth)],
        _ => blocks.all(<Block>[member], depth: depth),
      },
  ];

  /// The text of a component in the box [style], or nothing without a text.
  List<Widget> _text(List<Block> text, int depth, BoxStyle style) => <Widget>[
    if (text.isNotEmpty)
      StyledBox(
        styles: <BoxStyle>[style],
        children: blocks.all(
          text,
          depth: depth,
          paragraph: look.componentText,
          trims: true,
        ),
      ),
  ];

  /// Whole blocks inside a component, in the look that they have on a page.
  Widget _content(List<Block> content, int depth, BoxStyle style) => StyledBox(
    styles: <BoxStyle>[style],
    children: blocks.all(content, depth: depth, trims: true),
  );

  Widget _line(String text, BoxStyle style, {bool links = false}) =>
      StyledBox.text(
        text,
        tag: BoxTag.div,
        styles: <BoxStyle>[style, if (links) look.linkTitle],
      );

  Widget _icon(String letter, IconSize size, [BoxStyle? style]) => ReaderLetter(
    letter,
    styles: <BoxStyle>[look.iconSize(size.pixels), ?style],
  );

  Widget _card(CardBlock block, int depth) {
    final String? href = block.href;
    final String? icon = block.icon;
    return StyledBox(
      tag: href == null ? BoxTag.div : BoxTag.a,
      href: href == null ? null : scope.linkTo(href),
      groups: <String>[if (href != null) LookGroups.card],
      styles: look.card(block.kind, hasIcon: icon != null),
      children: <Widget>[
        if (icon != null)
          _icon(
            icon,
            block.kind == CardKind.resource ? IconSize.sm : IconSize.md,
            look.cardIcon,
          ),
        StyledBox(
          styles: <BoxStyle>[look.cardCopy],
          children: <Widget>[
            if (block.label case final String label)
              _line(label, look.cardLabel),
            _line(block.title, look.cardTitle(block.kind), links: href != null),
            ..._text(block.children, depth, look.cardText(block.kind)),
          ],
        ),
      ],
    );
  }

  Widget _column(List<Block> children, int depth) =>
      _content(children, depth, look.column);

  Widget _steps(List<Block> children, int depth, List<BoxStyle> edges) {
    final StepBlock? last = children.whereType<StepBlock>().lastOrNull;
    int number = 0;
    return StyledBox(
      tag: BoxTag.ol,
      styles: <BoxStyle>[look.steps, ...edges],
      children: <Widget>[
        for (final Block child in children)
          if (child is StepBlock)
            _step(child, ++number, depth, leadsOn: child != last)
          else
            StyledBox(
              tag: BoxTag.li,
              children: blocks.all(<Block>[child], depth: depth, trims: true),
            ),
      ],
    );
  }

  /// With [leadsOn] a line goes from its number to the next one.
  Widget _step(
    StepBlock step,
    int number,
    int depth, {
    required bool leadsOn,
  }) => StyledBox(
    tag: BoxTag.li,
    styles: <BoxStyle>[look.step],
    children: <Widget>[
      StyledBox.text('$number', styles: <BoxStyle>[look.stepNumber]),
      if (leadsOn)
        StyledBox(
          semantics: BoxSemantics.decoration,
          styles: <BoxStyle>[look.stepLine],
        ),
      StyledBox(
        styles: <BoxStyle>[look.stepMain],
        children: <Widget>[
          _line(step.title, look.stepTitle),
          ..._text(step.children, depth, look.stepText),
        ],
      ),
    ],
  );

  Widget _disclosure(DisclosureBlock block, int depth) => ReaderFold(
    title: block.title,
    startsOpen: block.initiallyOpen,
    styles: <BoxStyle>[look.row],
    titleStyles: <BoxStyle>[look.disclosureTitle],
    children: _text(block.children, depth, look.disclosureText),
  );

  Widget _tabs(TabsBlock block, int depth, List<BoxStyle> edges) => ReaderTabs(
    id: 'tabs:${++_tabSets}',
    initialIndex: block.initialIndex,
    styles: <BoxStyle>[look.tabs, ...edges],
    panelStyle: look.tabPanel,
    tabs: <ReaderTab>[
      for (final TabItem tab in block.tabs)
        ReaderTab(
          tab.label,
          blocks.all(tab.children, depth: depth, trims: true),
        ),
    ],
  );

  Widget _codeGroup(CodeGroupBlock block, int depth, List<BoxStyle> edges) {
    final List<Widget> title = <Widget>[
      if (block.title case final String title)
        _line(title, look.codeGroupTitle),
    ];
    final List<String> names = <String>[
      for (final Block child in block.children)
        if (child case CodeBlock(:final String? title, :final String? language))
          ?title ?? language,
    ];
    final bool hasTabs =
        names.length > 1 &&
        names.length == block.children.length &&
        names.toSet().length == names.length;
    if (hasTabs) {
      return StyledBox(
        styles: <BoxStyle>[look.codeGroup, ...edges],
        children: <Widget>[
          ...title,
          ReaderTabs(
            id: 'tabs:${++_tabSets}',
            panelStyle: look.codePanel,
            tabs: <ReaderTab>[
              for (final (int index, Block child) in block.children.indexed)
                ReaderTab(names[index], <Widget>[
                  _groupedCode(child as CodeBlock),
                ]),
            ],
          ),
        ],
      );
    }
    return StyledBox(
      styles: <BoxStyle>[look.codeGroup, ...edges],
      children: <Widget>[
        ...title,
        for (final (int index, Block child) in block.children.indexed)
          if (child is CodeBlock)
            _groupedCode(child, follows: index > 0)
          else
            ...blocks.all(<Block>[child], depth: depth),
      ],
    );
  }

  Widget _groupedCode(CodeBlock block, {bool follows = false}) => CodeView(
    block,
    frame: <BoxStyle>[look.groupedCode, if (follows) look.nextGroupedCode],
    box: <BoxStyle>[look.groupedCodeText],
  );

  Widget _banner(BannerBlock block, int depth, List<BoxStyle> edges) {
    final String? href = block.href;
    return StyledBox(
      tag: href == null ? BoxTag.div : BoxTag.a,
      href: href == null ? null : scope.linkTo(href),
      groups: <String>[if (href != null) LookGroups.card],
      styles: <BoxStyle>[look.banner, ...edges],
      children: <Widget>[
        _titled(
          block.title,
          look.bannerTitle,
          icon: block.icon,
          iconStyle: look.bannerIcon(block.tone),
          links: href != null,
        ),
        ..._text(block.children, depth, look.bannerText),
      ],
    );
  }

  Widget _titled(
    String title,
    BoxStyle style, {
    required String? icon,
    required BoxStyle iconStyle,
    bool links = false,
  }) => StyledBox(
    styles: <BoxStyle>[style, if (links) look.linkTitle],
    children: <Widget>[
      if (icon != null) _icon(icon, IconSize.sm, iconStyle),
      StyledBox.text(title),
    ],
  );

  Widget _panel(PanelBlock block, int depth, List<BoxStyle> edges) => StyledBox(
    styles: <BoxStyle>[look.panel, ...edges],
    children: <Widget>[
      if (block.title case final String title)
        _titled(
          title,
          look.panelTitle,
          icon: block.icon,
          iconStyle: look.panelIcon,
        ),
      ..._text(block.children, depth, look.panelText),
    ],
  );

  Widget _view(ViewBlock block, int depth, List<BoxStyle> edges) => StyledBox(
    styles: <BoxStyle>[look.view, ...edges],
    children: <Widget>[
      _titled(
        block.title,
        look.viewTitle,
        icon: block.icon,
        iconStyle: look.panelIcon,
      ),
      _content(block.children, depth, look.viewContent),
    ],
  );

  Widget _frame(FrameBlock block, int depth, List<BoxStyle> edges) => StyledBox(
    tag: BoxTag.figure,
    styles: <BoxStyle>[look.figure, ...edges],
    children: <Widget>[
      if (block.label case final String label) _line(label, look.figureLabel),
      _content(block.children, depth, look.figureContent),
      if (block.caption case final String caption)
        StyledBox.text(
          caption,
          tag: BoxTag.figcaption,
          styles: <BoxStyle>[look.figureCaption],
        ),
    ],
  );

  Widget _update(UpdateBlock block, int depth, List<BoxStyle> edges) =>
      StyledBox(
        styles: <BoxStyle>[look.update, ...edges],
        children: <Widget>[
          StyledBox(
            styles: <BoxStyle>[look.updateHead],
            children: <Widget>[
              _icon(ArcaneIcon.clock().character, IconSize.sm, look.panelIcon),
              StyledBox.text(block.label),
              if (block.date case final String date)
                StyledBox.text(date, styles: <BoxStyle>[look.updateDate]),
            ],
          ),
          ..._text(block.children, depth, look.updateText),
        ],
      );

  Widget _endpoint(EndpointBlock block, List<BoxStyle> edges) => StyledBox(
    styles: <BoxStyle>[look.endpoint, ...edges],
    children: <Widget>[
      StyledBox.text(
        block.method,
        styles: <BoxStyle>[
          look.endpointMethod,
          BoxStyle(color: look.methodColor(block.method)),
        ],
      ),
      StyledBox.text(
        block.path,
        tag: BoxTag.code,
        styles: <BoxStyle>[look.endpointPath],
      ),
    ],
  );

  Widget _field(FieldBlock block, int depth) => StyledBox(
    styles: <BoxStyle>[look.field],
    children: <Widget>[
      StyledBox(
        styles: <BoxStyle>[look.fieldHead],
        children: <Widget>[
          StyledBox.text(block.name, styles: <BoxStyle>[look.fieldName]),
          StyledBox.text(block.type, styles: <BoxStyle>[look.fieldType]),
          if (block.location case final String location)
            StyledBox.text(location, styles: <BoxStyle>[look.fieldLocation]),
          if (block.isRequired)
            StyledBox.text('required', styles: <BoxStyle>[look.fieldRequired]),
        ],
      ),
      ..._text(block.children, depth, look.fieldText),
    ],
  );

  Widget _tree(List<Block> entries, int depth, List<BoxStyle> edges) =>
      StyledBox(
        tag: BoxTag.ul,
        styles: <BoxStyle>[look.rows, ...edges],
        children: _entries(entries, depth, <BoxStyle>[look.row]),
      );

  List<Widget> _entries(
    List<Block> entries,
    int depth, [
    List<BoxStyle> styles = const <BoxStyle>[],
  ]) => <Widget>[
    for (final Block entry in entries)
      StyledBox(
        tag: BoxTag.li,
        styles: styles,
        children: switch (entry) {
          TreeFolderBlock() => <Widget>[_folder(entry, depth)],
          TreeFileBlock() => _file(entry, depth),
          _ => blocks.all(<Block>[entry], depth: depth),
        },
      ),
  ];

  Widget _folder(TreeFolderBlock block, int depth) => ReaderFold(
    title: block.name,
    startsOpen: block.initiallyOpen,
    titleStyles: <BoxStyle>[look.treeFolderTitle],
    children: <Widget>[
      StyledBox(
        tag: BoxTag.ul,
        styles: <BoxStyle>[look.treeBranch],
        children: _entries(block.children, depth),
      ),
    ],
  );

  List<Widget> _file(TreeFileBlock block, int depth) => <Widget>[
    StyledBox(
      styles: <BoxStyle>[look.treeFile],
      children: <Widget>[
        _icon(ArcaneIcon.fileText().character, IconSize.sm),
        StyledBox.text(block.name),
      ],
    ),
    ..._text(block.children, depth, look.treeFileText),
  ];

  Widget _color(ColorBlock block, int depth) => StyledBox(
    styles: <BoxStyle>[look.color],
    children: <Widget>[
      StyledBox(
        styles: <BoxStyle>[
          look.colorField,
          BoxStyle(background: Color(block.argb)),
        ],
      ),
      StyledBox(
        styles: <BoxStyle>[look.colorCopy],
        children: <Widget>[
          _line(block.label, look.colorName),
          _line(block.value, look.colorValue),
          ..._text(block.children, depth, look.colorText),
        ],
      ),
    ],
  );
}
