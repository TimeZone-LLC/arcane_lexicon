part of 'look.dart';

/// The components that authors write as tags in Markdown: open rows between
/// lines, without surfaces of their own.
mixin _ComponentLook on _Look {
  static const Insets _apart = Insets.symmetric(vertical: Length.rem(1.5));
  static const BoxWhen _narrow = BoxWhen.atMost(700);

  /// A paragraph in a component, in the color of the component.
  late final BoxStyle componentText = const BoxStyle(
    margin: Insets.only(bottom: Length.rem(.5)),
  );

  /// Take away the space above and below what a component begins and ends with.
  late final BoxStyle firstInComponent = const BoxStyle(
    margin: Insets.only(top: Length.zero),
  );
  late final BoxStyle lastInComponent = const BoxStyle(
    margin: Insets.only(bottom: Length.zero),
  );

  Color toneColor(Tone tone) => switch (tone) {
    Tone.info => colors.accentText,
    Tone.success => colors.success,
    Tone.warning => colors.warning,
    Tone.danger => colors.danger,
  };

  /// A letter of the icon font in another size than [LexiconLook.icon] has.
  BoxStyle iconSize(double pixels) => BoxStyle(
    width: Length.px(pixels),
    height: Length.px(pixels),
    fontSize: Length.px(pixels),
  );

  /// Rows with a line above the first one and below each.
  late final BoxStyle rows = BoxStyle(
    margin: _apart,
    border: BoxLines.only(top: line),
  );
  late final BoxStyle row = BoxStyle(border: BoxLines.only(bottom: line));

  /// A block between two lines.
  late final BoxStyle _ruled = BoxStyle(
    margin: _apart,
    border: BoxLines.only(top: line, bottom: line),
  );

  /// A small title in capitals.
  late final BoxStyle _label = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.72),
    weight: 700,
    leading: 1.2,
    tracking: const Length.em(.03),
    textTransform: TextTransform.uppercase,
  );

  // Cards, tiles and resources.

  late final BoxStyle _card = BoxStyle(
    display: BoxDisplay.grid,
    columns: Track.one,
    align: BoxAlign.start,
    columnGap: const Length.rem(.75),
    border: BoxLines.only(bottom: line),
    color: colors.text,
  );
  static const BoxStyle _cardWithIcon = BoxStyle(
    columns: <Track>[Track.sized(Length.rem(1.5)), Track.share(1)],
  );
  static const BoxStyle _resourceWithIcon = BoxStyle(
    columns: <Track>[Track.sized(Length.rem(1.25)), Track.share(1)],
  );

  List<BoxStyle> card(CardKind kind, {required bool hasIcon}) => <BoxStyle>[
    _card,
    BoxStyle(
      padding: Insets.symmetric(
        vertical: Length.rem(switch (kind) {
          CardKind.card => 1,
          CardKind.tile => .9,
          CardKind.resource => .82,
        }),
      ),
    ),
    if (hasIcon) kind == CardKind.resource ? _resourceWithIcon : _cardWithIcon,
  ];

  late final BoxStyle cardIcon = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    color: colors.muted,
  );

  late final BoxStyle cardCopy = const BoxStyle(minWidth: Length.zero);

  late final BoxStyle cardLabel = _label.under(
    const BoxStyle(
      margin: Insets.only(bottom: Length.rem(.25)),
      fontSize: Length.rem(.68),
    ),
  );

  /// The title of a whole component that is a link.
  late final BoxStyle linkTitle = BoxStyle(
    transitions: _Look.eases(const <BoxChange>[BoxChange.color]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(
        const BoxWhen.around(LookGroups.card, BoxState.hovered),
        BoxStyle(color: colors.accentText),
      ),
      BoxOn(
        const BoxWhen.around(LookGroups.card, BoxState.pressed),
        BoxStyle(color: colors.accent),
      ),
    ],
  );

  BoxStyle cardTitle(CardKind kind) => BoxStyle(
    fontSize: Length.rem(switch (kind) {
      CardKind.card => .98,
      CardKind.tile => .94,
      CardKind.resource => .92,
    }),
    weight: kind == CardKind.resource ? 700 : 600,
    leading: 1.3,
  );

  BoxStyle cardText(CardKind kind) => BoxStyle(
    margin: Insets.only(
      top: kind == CardKind.card ? Length.zero : const Length.rem(.35),
    ),
    color: colors.muted,
    fontSize: Length.rem(kind == CardKind.card ? .9 : .86),
    leading: 1.5,
  );

  // Columns.

  BoxStyle columns(int count) => BoxStyle(
    display: BoxDisplay.grid,
    columns: List<Track>.filled(count, const Track.share(1)),
    columnGap: const Length.rem(.9),
    rowGap: const Length.rem(.9),
    margin: _apart,
    on: const <BoxOn>[BoxOn(_Look.drawer, BoxStyle(columns: Track.one))],
  );
  late final BoxStyle column = const BoxStyle(minWidth: Length.zero);

  // Steps.

  late final BoxStyle steps = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    rowGap: Length.rem(.9),
    margin: _apart,
  );

  late final BoxStyle step = const BoxStyle(
    position: BoxPosition.relative,
    display: BoxDisplay.grid,
    columns: <Track>[Track.sized(Length.rem(2.4)), Track.share(1)],
    columnGap: Length.rem(.75),
    on: <BoxOn>[
      BoxOn(_narrow, BoxStyle(columns: Track.one, rowGap: Length.rem(.5))),
    ],
  );

  late final BoxStyle stepNumber = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    width: Length.rem(2.1),
    height: Length.rem(2.1),
    fontSize: Length.rem(.9),
    weight: 700,
    leading: 1,
    on: <BoxOn>[
      BoxOn(
        _narrow,
        BoxStyle(justify: BoxAlign.start, height: Length.rem(1.25)),
      ),
    ],
  );

  /// Leads from one step to the next.
  late final BoxStyle stepLine = BoxStyle(
    position: BoxPosition.absolute,
    top: const Length.rem(2.1),
    bottom: const Length.rem(-.9),
    left: const Length.rem(1.05),
    width: const Length.px(1),
    background: colors.lineStrong,
    on: const <BoxOn>[BoxOn(_narrow, BoxStyle(display: BoxDisplay.none))],
  );

  late final BoxStyle stepMain = const BoxStyle(
    minWidth: Length.zero,
    padding: Insets.only(top: Length.rem(.42), bottom: Length.rem(.85)),
  );

  late final BoxStyle stepTitle = const BoxStyle(
    margin: Insets.only(bottom: Length.rem(.45)),
    fontSize: Length.rem(.96),
    weight: 600,
    leading: 1.3,
  );

  late final BoxStyle stepText = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.9),
    leading: 1.55,
  );

  // Accordions and expandables.

  late final BoxStyle disclosureTitle = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.spaceBetween,
    columnGap: const Length.rem(.75),
    padding: const Insets.symmetric(vertical: Length.rem(.85)),
    fontSize: const Length.rem(.95),
    weight: 600,
    leading: 1.35,
    cursor: BoxCursor.pointer,
    textPicking: TextPicking.none,
    transitions: _Look.eases(const <BoxChange>[BoxChange.color]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(BoxWhen.hovered, BoxStyle(color: colors.accentText)),
    ],
  );

  late final BoxStyle disclosureText = BoxStyle(
    padding: const Insets.only(bottom: Length.rem(1)),
    color: colors.muted,
    fontSize: const Length.rem(.9),
    leading: 1.55,
  );

  late final BoxStyle chevron = BoxStyle(
    display: BoxDisplay.flex,
    shrink: 0,
    color: colors.muted,
    transitions: _Look.eases(const <BoxChange>[BoxChange.transform]),
    on: const <BoxOn>[_Look.still],
  );
  late final BoxStyle chevronOpen = const BoxStyle(
    transform: <BoxTransform>[Turn(180)],
  );

  // Tabs.

  /// Without tabs to press, every part shows under its title.
  static const BoxWhen _allParts = BoxWhen.any(<BoxWhen>[
    BoxWhen.print,
    BoxWhen.scriptless,
  ]);

  late final BoxStyle tabs = const BoxStyle(margin: _apart);

  late final BoxStyle tabList = BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    columnGap: const Length.rem(1.25),
    border: BoxLines.only(bottom: line),
    on: const <BoxOn>[BoxOn(_allParts, BoxStyle(display: BoxDisplay.none))],
  );

  late final BoxStyle tab = BoxStyle(
    minHeight: LexiconSizes.touch,
    margin: const Insets.only(bottom: Length.px(-1)),
    padding: const Insets.symmetric(vertical: Length.rem(.6)),
    border: const BoxLines.only(bottom: BoxLine(2, Color(0x00000000))),
    color: colors.muted,
    fontSize: LexiconSizes.small,
    weight: 700,
    leading: 1.3,
    cursor: BoxCursor.pointer,
    transitions: _Look.eases(const <BoxChange>[
      BoxChange.border,
      BoxChange.color,
    ]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(
        BoxWhen.hovered,
        BoxStyle(
          border: BoxLines.only(bottom: BoxLine(2, colors.lineStrong)),
          color: colors.text,
        ),
      ),
      BoxOn(
        BoxWhen.selected,
        BoxStyle(
          border: BoxLines.only(bottom: BoxLine(2, colors.accent)),
          color: colors.accentText,
        ),
      ),
    ],
  );

  late final BoxStyle tabPanel = const BoxStyle(
    padding: Insets.only(top: Length.rem(1)),
  );
  late final BoxStyle codePanel = const BoxStyle(
    on: <BoxOn>[
      BoxOn(_allParts, BoxStyle(padding: Insets.only(top: Length.rem(.75)))),
    ],
  );
  late final BoxStyle tabPanelClosed = const BoxStyle(
    display: BoxDisplay.none,
    on: <BoxOn>[BoxOn(_allParts, BoxStyle(display: BoxDisplay.block))],
  );
  late final BoxStyle tabPanelTitle = const BoxStyle(
    display: BoxDisplay.none,
    margin: Insets.only(bottom: Length.rem(.5)),
    weight: 700,
    on: <BoxOn>[BoxOn(_allParts, BoxStyle(display: BoxDisplay.block))],
  );

  // Code groups.

  late final BoxStyle codeGroup = _ruled;

  late final BoxStyle codeGroupTitle = _label.under(
    BoxStyle(
      padding: const Insets.symmetric(vertical: Length.rem(.5)),
      border: BoxLines.only(bottom: line),
      fontSize: const Length.rem(.78),
      leading: 1,
    ),
  );

  late final BoxStyle groupedCode = const BoxStyle(margin: Insets.zero);
  late final BoxStyle groupedCodeText = const BoxStyle(
    corners: BoxCorners.square,
    border: BoxLines.none,
  );
  late final BoxStyle nextGroupedCode = BoxStyle(
    border: BoxLines.only(top: line),
  );

  // Banners.

  late final BoxStyle banner = _ruled.under(
    BoxStyle(
      display: BoxDisplay.block,
      margin: const Insets.symmetric(vertical: Length.rem(1.25)),
      padding: const Insets.symmetric(vertical: Length.rem(.8)),
      color: colors.text,
    ),
  );

  late final BoxStyle bannerTitle = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: Length.rem(.5),
    fontSize: Length.rem(.91),
    weight: 700,
    leading: 1.25,
  );

  BoxStyle bannerIcon(Tone tone) => BoxStyle(color: toneColor(tone));

  late final BoxStyle bannerText = BoxStyle(
    margin: const Insets.only(top: Length.rem(.5)),
    color: colors.muted,
    fontSize: const Length.rem(.88),
    leading: 1.55,
  );

  // Panels, views, frames and updates.

  late final BoxStyle panel = _ruled.under(
    const BoxStyle(padding: Insets.symmetric(vertical: Length.rem(.95))),
  );

  late final BoxStyle panelTitle = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: Length.rem(.45),
    margin: Insets.only(bottom: Length.rem(.6)),
    fontSize: Length.rem(.9),
    weight: 700,
    leading: 1.2,
  );

  late final BoxStyle panelIcon = BoxStyle(color: colors.muted);

  late final BoxStyle panelText = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.9),
    leading: 1.55,
  );

  late final BoxStyle view = _ruled;

  late final BoxStyle viewTitle = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: const Length.rem(.45),
    padding: const Insets.symmetric(vertical: Length.rem(.6)),
    border: BoxLines.only(bottom: line),
    fontSize: const Length.rem(.86),
    weight: 700,
    leading: 1.2,
  );

  late final BoxStyle viewContent = const BoxStyle(
    padding: Insets.symmetric(vertical: Length.rem(.8)),
  );

  late final BoxStyle figure = _ruled;

  late final BoxStyle figureLabel = _label.under(
    const BoxStyle(padding: Insets.only(top: Length.rem(.5))),
  );

  late final BoxStyle figureContent = const BoxStyle(
    padding: Insets.symmetric(vertical: Length.rem(.9)),
  );

  late final BoxStyle figureCaption = BoxStyle(
    padding: const Insets.only(top: Length.rem(.55), bottom: Length.rem(.65)),
    border: BoxLines.only(top: line),
    color: colors.muted,
    fontSize: const Length.rem(.82),
    leading: 1.45,
  );

  late final BoxStyle update = _ruled.under(
    const BoxStyle(padding: Insets.symmetric(vertical: Length.rem(.85))),
  );

  late final BoxStyle updateHead = const BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    align: BoxAlign.center,
    columnGap: Length.rem(.5),
    margin: Insets.only(bottom: Length.rem(.5)),
    fontSize: Length.rem(.88),
    weight: 700,
    leading: 1.2,
  );

  late final BoxStyle updateDate = BoxStyle(
    margin: const Insets.only(left: Length.auto),
    color: colors.muted,
    fontSize: const Length.rem(.78),
    weight: 400,
  );

  late final BoxStyle updateText = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.88),
    leading: 1.55,
  );

  // Endpoints and fields.

  late final BoxStyle endpoint = BoxStyle(
    display: BoxDisplay.flex,
    margin: const Insets.symmetric(vertical: Length.rem(1)),
    border: BoxLines.all(line),
    background: colors.surface,
    fonts: fonts.mono,
    leading: 1.4,
    on: const <BoxOn>[
      BoxOn(_narrow, BoxStyle(direction: FlexDirection.column)),
    ],
  );

  Color methodColor(String method) => switch (method) {
    'GET' => colors.success,
    'PUT' || 'PATCH' => colors.warning,
    'DELETE' => colors.danger,
    _ => colors.accentText,
  };

  late final BoxStyle endpointMethod = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    shrink: 0,
    minWidth: const Length.rem(4.5),
    padding: const Insets.symmetric(
      vertical: Length.rem(.55),
      horizontal: Length.rem(.7),
    ),
    border: BoxLines.only(right: line),
    fontSize: const Length.rem(.76),
    weight: 800,
    on: <BoxOn>[
      BoxOn(
        _narrow,
        BoxStyle(
          border: BoxLines.only(right: BoxLine.none, bottom: line),
        ),
      ),
    ],
  );

  late final BoxStyle endpointPath = const BoxStyle(
    minWidth: Length.zero,
    padding: Insets.symmetric(
      vertical: Length.rem(.55),
      horizontal: Length.rem(.75),
    ),
    fontSize: Length.rem(.86),
    wordBreaking: WordBreaking.anywhere,
  );

  late final BoxStyle field = row.under(
    const BoxStyle(padding: Insets.symmetric(vertical: Length.rem(.75))),
  );

  late final BoxStyle fieldHead = const BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    align: BoxAlign.center,
    columnGap: Length.rem(.6),
    rowGap: Length.rem(.35),
  );

  late final BoxStyle fieldName = BoxStyle(
    fonts: fonts.mono,
    fontSize: const Length.rem(.89),
    weight: 700,
    leading: 1.3,
  );

  late final BoxStyle fieldType = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.74),
    leading: 1.3,
  );

  late final BoxStyle fieldLocation = _label.under(
    BoxStyle(color: colors.accentText),
  );
  late final BoxStyle fieldRequired = _label.under(
    BoxStyle(color: colors.danger),
  );

  late final BoxStyle fieldText = BoxStyle(
    margin: const Insets.only(top: Length.rem(.5)),
    color: colors.muted,
    fontSize: const Length.rem(.87),
    leading: 1.55,
  );

  // File trees.

  late final BoxStyle treeFolderTitle = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.spaceBetween,
    columnGap: const Length.rem(.4),
    padding: const Insets.symmetric(
      vertical: Length.rem(.55),
      horizontal: Length.rem(.7),
    ),
    fontSize: const Length.rem(.87),
    weight: 600,
    leading: 1.25,
    cursor: BoxCursor.pointer,
    textPicking: TextPicking.none,
    transitions: _Look.eases(const <BoxChange>[BoxChange.color]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(BoxWhen.hovered, BoxStyle(color: colors.accentText)),
    ],
  );

  late final BoxStyle treeBranch = const BoxStyle(
    padding: Insets.only(
      right: Length.rem(.6),
      bottom: Length.rem(.6),
      left: Length.rem(.95),
    ),
  );

  late final BoxStyle treeFile = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: const Length.rem(.38),
    padding: const Insets.symmetric(
      vertical: Length.rem(.42),
      horizontal: Length.rem(.7),
    ),
    color: colors.muted,
    fontSize: const Length.rem(.84),
    leading: 1.3,
  );

  late final BoxStyle treeFileText = BoxStyle(
    padding: const Insets.only(
      right: Length.rem(.7),
      bottom: Length.rem(.42),
      left: Length.rem(2.1),
    ),
    color: colors.muted,
    fontSize: const Length.rem(.84),
    leading: 1.5,
  );

  // Colors.

  late final BoxStyle color = row.under(
    const BoxStyle(
      display: BoxDisplay.grid,
      columns: <Track>[Track.sized(Length.rem(4)), Track.share(1)],
    ),
  );

  late final BoxStyle colorField = BoxStyle(
    minHeight: const Length.rem(3.1),
    border: BoxLines.only(left: line, right: line),
  );

  late final BoxStyle colorCopy = const BoxStyle(
    minWidth: Length.zero,
    padding: Insets.symmetric(
      vertical: Length.rem(.6),
      horizontal: Length.rem(.7),
    ),
  );

  late final BoxStyle colorName = const BoxStyle(
    fontSize: Length.rem(.84),
    weight: 700,
    leading: 1.2,
  );

  late final BoxStyle colorValue = BoxStyle(
    margin: const Insets.only(top: Length.rem(.24)),
    color: colors.muted,
    fonts: fonts.mono,
    fontSize: const Length.rem(.78),
    leading: 1.2,
  );

  late final BoxStyle colorText = BoxStyle(
    margin: const Insets.only(top: Length.rem(.45)),
    color: colors.muted,
    fontSize: const Length.rem(.82),
    leading: 1.5,
  );

  // Parts of a line.

  BoxStyle badge(Tone? tone) => _label.under(
    BoxStyle(
      color: tone == null ? colors.text : toneColor(tone),
      weight: 600,
      tracking: const Length.em(.02),
    ),
  );

  late final BoxStyle key = BoxStyle(
    position: BoxPosition.relative,
    top: const Length.em(-.08),
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    minWidth: const Length.rem(1.45),
    minHeight: const Length.rem(1.35),
    padding: const Insets.symmetric(
      vertical: Length.rem(.12),
      horizontal: Length.rem(.36),
    ),
    border: BoxLines.all(line),
    background: colors.surface,
    fonts: fonts.mono,
    fontSize: const Length.em(.78),
    weight: 600,
    leading: 1,
  );

  late final BoxStyle filePath = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    columnGap: const Length.rem(.32),
    padding: const Insets.symmetric(
      vertical: Length.rem(.18),
      horizontal: Length.rem(.4),
    ),
    border: BoxLines.all(line),
    background: colors.surface,
    fonts: fonts.mono,
    fontSize: const Length.em(.86),
    leading: 1.15,
  );

  late final BoxStyle filePathIcon = BoxStyle(color: colors.muted, shrink: 0);

  late final BoxStyle inlineIcon = const BoxStyle(lineSeat: LineSeat.middle);

  /// Text with a tooltip.
  late final BoxStyle explained = BoxStyle(
    border: BoxLines.only(bottom: BoxLine(1, colors.muted, LineStyle.dashed)),
  );

  // Task lists.

  late final BoxStyle task = const BoxStyle(
    position: BoxPosition.relative,
    marker: BoxMarker.none,
  );

  late final BoxStyle taskMark = BoxStyle(
    position: BoxPosition.absolute,
    top: const Length.rem(.4),
    left: const Length.rem(-1.5),
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    width: const Length.rem(.95),
    height: const Length.rem(.95),
    border: BoxLines.all(BoxLine(1, colors.controlLine)),
  );

  late final BoxStyle taskCheck = const BoxStyle(
    width: Length.px(12),
    height: Length.px(12),
  );

  late final BoxStyle taskDone = BoxStyle(
    border: BoxLines.all(BoxLine(1, colors.accent)),
    color: colors.accentText,
  );

  /// The app widget that a page names in its frontmatter.
  late final BoxStyle demo = const BoxStyle(margin: _apart);
}
