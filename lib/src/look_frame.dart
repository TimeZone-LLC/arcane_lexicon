part of 'look.dart';

/// Names that boxes follow through [BoxWhen.around].
abstract final class LookGroups {
  static const String brand = 'brand';
  static const String section = 'section';
  static const String summary = 'summary';
  static const String result = 'result';
  static const String heading = 'heading';
  static const String card = 'card';
}

/// The page, its bars, the sidebar and the contents list.
mixin _FrameLook on _Look {
  late final BoxStyle page = BoxStyle(
    background: colors.page,
    color: colors.text,
    fonts: fonts.body,
  );

  late final BoxStyle selection = BoxStyle(
    background: colors.selection,
    color: colors.text,
  );

  late final PageScrollbar scrollbar = PageScrollbar(
    thumb: colors.accent,
    track: colors.page,
  );

  late final BoxStyle icon = BoxStyle(
    display: BoxDisplay.inlineBlock,
    width: const Length.px(16),
    height: const Length.px(16),
    fonts: fonts.icons,
    fontSize: const Length.px(16),
    slant: FontStyle.normal,
    weight: 400,
    leading: 1,
  );

  /// A drawing that grows with the text size of the reader.
  late final BoxStyle drawing = const BoxStyle(
    width: Length.rem(1),
    height: Length.rem(1),
    shrink: 0,
  );

  late final BoxStyle skipLink = BoxStyle(
    position: BoxPosition.absolute,
    top: const Length.rem(.5),
    left: const Length.rem(.5),
    layer: 1000,
    minHeight: LexiconSizes.touch,
    padding: const Insets.symmetric(
      vertical: Length.rem(.75),
      horizontal: Length.rem(1),
    ),
    corners: corners,
    background: colors.surface,
    color: colors.text,
    weight: 600,
    transform: const <BoxTransform>[Shift(y: Length.percent(-200))],
    on: const <BoxOn>[
      BoxOn(BoxWhen.focused, BoxStyle(transform: <BoxTransform>[])),
    ],
  );

  late final BoxStyle frame = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    minHeight: Length.vh(100),
  );

  // Top bar.

  late final BoxStyle topBar = BoxStyle(
    position: BoxPosition.sticky,
    top: Length.zero,
    layer: 50,
    width: Length.full,
    height: const Length.px(LexiconSizes.topBar),
    border: BoxLines.only(bottom: line),
    background: colors.page,
  );

  late final BoxStyle topBarRow = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: Length.px(24),
    rowGap: Length.px(24),
    width: Length.full,
    height: Length.px(LexiconSizes.topBar),
    minHeight: Length.px(LexiconSizes.topBar),
    padding: Insets.symmetric(horizontal: LexiconSizes.gutter),
  );

  late final BoxStyle topBarStart = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: Length.rem(.875),
    grow: 1,
    shrink: 1,
    minWidth: Length.zero,
    on: <BoxOn>[BoxOn(_Look.drawer, BoxStyle(columnGap: Length.px(12)))],
  );

  late final BoxStyle topBarEnd = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.end,
    columnGap: Length.px(24),
    minWidth: Length.zero,
    margin: Insets.only(left: Length.auto),
  );

  late final BoxStyle topBarLinks = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: Length.px(24),
    minWidth: Length.zero,
    margin: Insets.only(left: Length.rem(.25)),
    on: <BoxOn>[
      BoxOn(BoxWhen.atMost(1024), BoxStyle(display: BoxDisplay.none)),
    ],
  );

  late final BoxStyle _barLink = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    minWidth: LexiconSizes.touch,
    minHeight: LexiconSizes.control,
    color: colors.muted,
    weight: 500,
    whiteSpace: WhiteSpace.nowrap,
    transitions: _Look.eases(const <BoxChange>[BoxChange.color]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(
        BoxWhen.hovered,
        _Look.underlined.under(BoxStyle(color: colors.text)),
      ),
      BoxOn(BoxWhen.pressed, BoxStyle(color: colors.accentText)),
    ],
  );

  late final List<BoxStyle> topBarLink = <BoxStyle>[
    _barLink,
    const BoxStyle(fontSize: LexiconSizes.small, leading: 1),
  ];

  /// The name of a site that brings no brand of its own.
  late final BoxStyle brand = const BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    minHeight: LexiconSizes.touch,
    fontSize: Length.px(18),
    weight: 700,
    leading: 1,
    on: <BoxOn>[BoxOn(BoxWhen.hovered, _Look.underlined)],
  );

  late final BoxStyle iconButton = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    width: LexiconSizes.control,
    height: LexiconSizes.control,
    corners: corners,
    border: BoxLines.all(BoxLine(1, colors.controlLine)),
    background: colors.surface,
    color: colors.text,
    cursor: BoxCursor.pointer,
    transitions: _Look.eases(const <BoxChange>[
      BoxChange.background,
      BoxChange.border,
      BoxChange.color,
    ]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(
        BoxWhen.hovered,
        BoxStyle(border: BoxLines.all(lineStrong), background: colors.raised),
      ),
      BoxOn(
        BoxWhen.pressed,
        BoxStyle(
          border: BoxLines.all(BoxLine(1, colors.accentText)),
          background: colors.surface,
        ),
      ),
    ],
  );

  late final List<BoxStyle> menuButton = <BoxStyle>[
    iconButton,
    const BoxStyle(
      on: <BoxOn>[BoxOn(_Look.beside, BoxStyle(display: BoxDisplay.none))],
    ),
  ];

  // Search.

  late final BoxStyle topSearch = const BoxStyle(
    position: BoxPosition.relative,
    width: Length.min(<Length>[Length.rem(20), Length.vw(30)]),
    on: <BoxOn>[BoxOn(_Look.drawer, BoxStyle(display: BoxDisplay.none))],
  );

  late final BoxStyle drawerSearch = const BoxStyle(
    position: BoxPosition.relative,
    grow: 1,
    basis: Length.full,
    minWidth: Length.zero,
  );

  late final BoxStyle searchFrame = const BoxStyle(
    position: BoxPosition.relative,
  );

  late final BoxStyle searchField = BoxStyle(
    width: Length.full,
    height: LexiconSizes.control,
    padding: const Insets.only(
      top: Length.zero,
      right: Length.rem(.75),
      bottom: Length.zero,
      left: Length.rem(2),
    ),
    corners: corners,
    border: BoxLines.all(BoxLine(1, colors.controlLine)),
    outline: const BoxLine(2, Color(0x00000000)),
    outlineGap: 1,
    background: colors.surface,
    color: colors.text,
    fonts: fonts.field,
    fontSize: const Length.rem(1),
    transitions: _Look.eases(const <BoxChange>[
      BoxChange.border,
      BoxChange.outline,
    ]),
    on: <BoxOn>[
      _Look.still,
      const BoxOn(
        BoxWhen.coarsePointer,
        BoxStyle(fontSize: Length.max(<Length>[Length.px(16), Length.em(1)])),
      ),
      BoxOn(
        BoxWhen.focused,
        BoxStyle(
          border: BoxLines.all(BoxLine(1, colors.accent)),
          outline: BoxLine(2, colors.accent),
          outlineGap: 2,
          background: colors.page,
        ),
      ),
    ],
  );

  late final BoxStyle searchHint = BoxStyle(color: colors.muted);

  late final BoxStyle searchIcon = BoxStyle(
    position: BoxPosition.absolute,
    top: const Length.percent(50),
    left: const Length.rem(.625),
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    transform: const <BoxTransform>[Shift(y: Length.percent(-50))],
    color: colors.muted,
    catchesPointer: false,
  );

  late final BoxStyle searchResults = BoxStyle(
    position: BoxPosition.absolute,
    top: const Length.sum(<Length>[Length.full, Length.rem(.25)]),
    left: Length.zero,
    right: Length.zero,
    layer: 70,
    maxHeight: const Length.rem(22),
    overflowY: BoxOverflow.auto,
    corners: corners,
    border: BoxLines.all(lineStrong),
    background: colors.raised,
  );

  late final BoxStyle searchResult = BoxStyle(
    display: BoxDisplay.block,
    padding: const Insets.symmetric(
      vertical: Length.rem(.625),
      horizontal: Length.rem(.75),
    ),
    border: BoxLines.only(bottom: line),
    transitions: _Look.eases(const <BoxChange>[BoxChange.background]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(
        const BoxWhen.any(<BoxWhen>[BoxWhen.hovered, BoxWhen.selected]),
        BoxStyle(background: colors.raised),
      ),
    ],
  );

  late final BoxStyle lastResult = const BoxStyle(
    border: BoxLines.only(bottom: BoxLine.none),
  );

  late final BoxStyle resultTitle = BoxStyle(
    color: colors.text,
    weight: 500,
    on: <BoxOn>[
      BoxOn(
        const BoxWhen.around(LookGroups.result, BoxState.selected),
        BoxStyle(color: colors.accentText),
      ),
    ],
  );

  late final BoxStyle resultSection = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.75),
  );

  late final BoxStyle resultText = BoxStyle(
    margin: const Insets.only(top: Length.px(4)),
    maxLines: 2,
    color: colors.muted,
    fontSize: LexiconSizes.small,
    leading: 1.4,
  );

  late final BoxStyle noResults = BoxStyle(
    padding: const Insets.all(Length.rem(.75)),
    color: colors.muted,
    textAlign: TextAlign.center,
  );

  // Sidebar.

  late final BoxStyle body = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.start,
    grow: 1,
    basis: Length.percent(0),
    minHeight: Length.zero,
  );

  late final BoxStyle sidebar = BoxStyle(
    position: BoxPosition.sticky,
    top: const Length.px(LexiconSizes.topBar),
    layer: 30,
    shrink: 0,
    alignSelf: BoxAlign.start,
    width: const Length.min(<Length>[Length.full, Length.px(280)]),
    height: const Length.sum(<Length>[
      Length.dvh(100),
      Length.px(-LexiconSizes.topBar),
    ]),
    minHeight: Length.zero,
    maxHeight: const Length.sum(<Length>[
      Length.dvh(100),
      Length.px(-LexiconSizes.topBar),
    ]),
    overflowX: BoxOverflow.hidden,
    overflowY: BoxOverflow.auto,
    holdsScrollX: true,
    holdsScrollY: true,
    border: BoxLines.only(right: line),
    background: colors.page,
    on: <BoxOn>[
      BoxOn(
        _Look.drawer,
        BoxStyle(
          position: BoxPosition.fixed,
          bottom: Length.zero,
          left: Length.zero,
          width: const Length.min(<Length>[Length.rem(22), Length.vw(88)]),
          maxWidth: const Length.vw(92),
          transform: const <BoxTransform>[Shift(x: Length.percent(-100))],
          transitions: _Look.eases(const <BoxChange>[BoxChange.transform]),
          on: const <BoxOn>[_Look.still],
        ),
      ),
    ],
  );

  /// The drawer after a press on the menu button.
  late final BoxStyle sidebarOpen = const BoxStyle(
    on: <BoxOn>[
      BoxOn(_Look.drawer, BoxStyle(transform: <BoxTransform>[Shift()])),
    ],
  );

  late final BoxStyle scrim = BoxStyle(
    display: BoxDisplay.none,
    on: <BoxOn>[
      BoxOn(
        _Look.drawer,
        BoxStyle(
          display: BoxDisplay.block,
          position: BoxPosition.fixed,
          top: Length.zero,
          right: Length.zero,
          bottom: Length.zero,
          left: Length.zero,
          layer: 29,
          background: colors.scrim,
          opacity: 0,
          visible: false,
          transitions: _Look.eases(const <BoxChange>[
            BoxChange.opacity,
            BoxChange.visibility,
          ]),
          on: const <BoxOn>[_Look.still],
        ),
      ),
    ],
  );

  late final BoxStyle scrimOpen = const BoxStyle(
    on: <BoxOn>[BoxOn(_Look.drawer, BoxStyle(opacity: 1, visible: true))],
  );

  late final BoxStyle sidebarPanel = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    width: Length.full,
    minHeight: Length.zero,
    padding: Insets.only(
      top: Length.px(14),
      right: Length.sum(<Length>[LexiconSizes.gutter, Length.px(-12)]),
      bottom: Length.px(32),
      left: Length.sum(<Length>[LexiconSizes.gutter, Length.px(-12)]),
    ),
  );

  late final BoxStyle sidebarTools = BoxStyle(
    display: BoxDisplay.none,
    direction: FlexDirection.column,
    margin: const Insets.only(bottom: Length.rem(.5)),
    padding: const Insets.all(Length.rem(.625)),
    corners: corners,
    border: BoxLines.all(line),
    background: colors.surface,
    on: const <BoxOn>[BoxOn(_Look.drawer, BoxStyle(display: BoxDisplay.flex))],
  );

  late final BoxStyle sidebarToolRow = const BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    align: BoxAlign.center,
    columnGap: Length.rem(.5),
    rowGap: Length.rem(.5),
  );

  late final BoxStyle sidebarRule = BoxStyle(
    display: BoxDisplay.none,
    width: Length.full,
    height: const Length.px(1),
    background: colors.line,
    on: const <BoxOn>[BoxOn(_Look.drawer, BoxStyle(display: BoxDisplay.block))],
  );

  late final BoxStyle sidebarNav = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    rowGap: Length.rem(.375),
    padding: Insets.only(
      top: Length.rem(.375),
      right: Length.rem(.125),
      bottom: Length.rem(.625),
      left: Length.rem(.125),
    ),
  );

  late final BoxStyle navSection = const BoxStyle(
    margin: Insets.only(bottom: Length.rem(.375)),
  );

  late final BoxStyle nestedNavSection = const BoxStyle(
    position: BoxPosition.relative,
    margin: Insets.only(top: Length.px(3), bottom: Length.rem(.375)),
  );

  late final BoxStyle navTree = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    rowGap: Length.rem(.25),
    margin: Insets.only(top: Length.rem(.25)),
  );

  /// How far the pages of a section are indented, by its depth.
  BoxStyle navIndent(int depth) =>
      BoxStyle(padding: Insets.only(left: Length.px(depth == 0 ? 12 : 24)));

  /// Pulls a nested section back to the edge of the pages beside it.
  late final BoxStyle nestedNavFold = const BoxStyle(
    width: Length.full,
    margin: Insets.only(left: Length.rem(-.75)),
  );

  late final BoxStyle _navRow = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: const Length.rem(.5),
    corners: corners,
    fontSize: LexiconSizes.small,
    leading: 1.35,
    cursor: BoxCursor.pointer,
    transitions: _Look.eases(const <BoxChange>[
      BoxChange.color,
      BoxChange.background,
    ]),
    minHeight: const Length.px(36),
    on: <BoxOn>[
      _Look.still,
      const BoxOn(_Look.drawer, BoxStyle(minHeight: LexiconSizes.control)),
      BoxOn(
        BoxWhen.hovered,
        BoxStyle(background: colors.surface, color: colors.text),
      ),
    ],
  );

  late final BoxStyle _navPressed = BoxStyle(
    on: <BoxOn>[
      BoxOn(
        BoxWhen.pressed,
        BoxStyle(background: colors.raised, color: colors.text),
      ),
    ],
  );

  late final List<BoxStyle> navLink = <BoxStyle>[
    BoxStyle(color: colors.muted, weight: 500),
    _navRow,
    BoxStyle(
      padding: const Insets.only(
        top: Length.rem(.375),
        right: Length.rem(.625),
        bottom: Length.rem(.375),
        left: Length.px(10),
      ),
      on: <BoxOn>[
        BoxOn(
          BoxWhen.current,
          BoxStyle(
            background: colors.surface,
            color: colors.accentText,
            on: <BoxOn>[
              BoxOn(BoxWhen.hovered, BoxStyle(background: colors.raised)),
            ],
          ),
        ),
      ],
    ),
    _navPressed,
  ];

  late final List<BoxStyle> navSummary = <BoxStyle>[
    BoxStyle(color: colors.text, weight: 600, textPicking: TextPicking.none),
    _navRow,
    const BoxStyle(
      padding: Insets.only(
        top: Length.rem(.5),
        right: Length.rem(.75),
        bottom: Length.rem(.5),
        left: Length.px(10),
      ),
    ),
    _navPressed,
  ];

  late final BoxStyle navIcon = const BoxStyle(shrink: 0);

  late final BoxStyle nestedNavSummary = const BoxStyle(
    opacity: .9,
    margin: Insets.only(left: Length.rem(.75)),
    padding: Insets.only(
      top: Length.rem(.25),
      right: Length.rem(.5),
      bottom: Length.rem(.25),
    ),
  );

  late final BoxStyle navChevron = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    width: const Length.px(14),
    height: const Length.px(14),
    margin: const Insets.only(left: Length.auto),
    opacity: .6,
    transform: const <BoxTransform>[Turn(-90)],
    transitions: _Look.eases(const <BoxChange>[BoxChange.transform]),
    on: const <BoxOn>[
      _Look.still,
      BoxOn(
        BoxWhen.around(LookGroups.summary, BoxState.hovered),
        BoxStyle(opacity: 1),
      ),
    ],
  );

  late final BoxStyle navChevronOpen = const BoxStyle(
    opacity: 1,
    transform: <BoxTransform>[Turn(0)],
  );

  // Contents list.

  late final BoxStyle contents = const BoxStyle(
    position: BoxPosition.sticky,
    top: Length.rem(5),
    alignSelf: BoxAlign.start,
    width: Length.full,
    maxHeight: Length.sum(<Length>[Length.vh(100), Length.rem(-6)]),
    overflowY: BoxOverflow.auto,
    holdsScrollX: true,
    holdsScrollY: true,
    on: <BoxOn>[
      BoxOn(
        BoxWhen.atMost(LexiconSizes.contentsWidth - 1),
        BoxStyle(display: BoxDisplay.none),
      ),
    ],
  );

  late final BoxStyle contentsScroll = const BoxStyle(
    maxHeight: Length.sum(<Length>[
      Length.dvh(100),
      Length.px(-2 * LexiconSizes.topBar),
    ]),
    overflowY: BoxOverflow.auto,
    holdsScrollX: true,
    holdsScrollY: true,
    padding: Insets.all(Length.px(16)),
  );

  late final BoxStyle contentsTitle = BoxStyle(
    margin: const Insets.only(bottom: Length.px(16)),
    color: colors.text,
    fontSize: const Length.rem(.75),
    weight: 700,
    textTransform: TextTransform.uppercase,
    tracking: const Length.px(.35),
  );

  late final BoxStyle contentsEntries = const BoxStyle(
    position: BoxPosition.relative,
    margin: Insets.only(left: Length.rem(.25)),
    padding: Insets.only(left: Length.rem(.75)),
  );

  late final BoxStyle contentsEntry = const BoxStyle(
    position: BoxPosition.relative,
  );

  late final BoxStyle nestedContentsEntry = const BoxStyle(
    padding: Insets.only(left: Length.em(.75)),
  );

  /// The line that connects the entries.
  late final BoxStyle contentsTrunk = BoxStyle(
    position: BoxPosition.absolute,
    top: Length.zero,
    bottom: Length.zero,
    left: const Length.rem(-.5),
    width: const Length.px(1),
    background: colors.line,
  );

  late final BoxStyle contentsTrunkEnd = const BoxStyle(
    bottom: Length.auto,
    height: Length.percent(50),
  );

  late final BoxStyle contentsBranch = BoxStyle(
    position: BoxPosition.absolute,
    top: const Length.percent(50),
    left: const Length.rem(-.5),
    width: const Length.rem(.375),
    height: const Length.px(1),
    background: colors.line,
  );

  late final BoxStyle contentsLink = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    margin: const Insets.only(left: Length.rem(.125)),
    padding: const Insets.only(
      top: Length.rem(.5),
      right: Length.rem(.75),
      bottom: Length.rem(.5),
      left: Length.rem(.625),
    ),
    corners: corners,
    color: colors.muted,
    fontSize: LexiconSizes.small,
    weight: 500,
    leading: 1.3,
    transitions: _Look.eases(const <BoxChange>[BoxChange.color]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(BoxWhen.hovered, BoxStyle(color: colors.text)),
      BoxOn(
        const BoxWhen.any(<BoxWhen>[BoxWhen.pressed, BoxWhen.current]),
        BoxStyle(color: colors.accentText),
      ),
    ],
  );

  // Footer.

  late final BoxStyle footer = BoxStyle(border: BoxLines.only(top: line));

  late final BoxStyle footerRow = BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    align: BoxAlign.center,
    columnGap: const Length.rem(2),
    rowGap: const Length.rem(.5),
    width: Length.full,
    maxWidth: const Length.rem(90),
    margin: const Insets.symmetric(horizontal: Length.auto),
    padding: const Insets.symmetric(
      vertical: Length.rem(2),
      horizontal: LexiconSizes.articleGutter,
    ),
    color: colors.muted,
    fontSize: LexiconSizes.small,
    on: const <BoxOn>[
      BoxOn(
        _Look.drawer,
        BoxStyle(
          padding: Insets.symmetric(
            vertical: Length.rem(1.5),
            horizontal: Length.rem(1.25),
          ),
        ),
      ),
    ],
  );

  late final BoxStyle footerText = const BoxStyle(
    grow: 1,
    basis: Length.rem(18),
  );

  late final BoxStyle footerLinks = const BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    columnGap: Length.rem(1.5),
  );

  late final List<BoxStyle> footerLink = <BoxStyle>[_barLink];

  late final BoxStyle copyright = const BoxStyle(grow: 1, basis: Length.full);
}
