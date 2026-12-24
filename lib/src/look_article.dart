part of 'look.dart';

/// The text of a page and what surrounds it.
mixin _ArticleLook on _Look {
  late final BoxStyle main = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    grow: 1,
    alignSelf: BoxAlign.stretch,
    width: Length.full,
    minWidth: Length.zero,
  );

  late final BoxStyle content = const BoxStyle(
    display: BoxDisplay.grid,
    columns: Track.one,
    align: BoxAlign.start,
    columnGap: _columnGap,
    rowGap: _columnGap,
    grow: 1,
    width: Length.full,
    minWidth: Length.zero,
    maxWidth: Length.rem(90),
    margin: Insets.symmetric(horizontal: Length.auto),
    padding: Insets.symmetric(
      vertical: _columnGap,
      horizontal: LexiconSizes.articleGutter,
    ),
    on: <BoxOn>[
      BoxOn(_Look.drawer, BoxStyle(padding: Insets.all(Length.rem(1.25)))),
    ],
  );
  static const Length _columnGap = Length.clamp(
    Length.rem(1.75),
    Length.vw(3),
    Length.rem(3),
  );

  /// Leaves room for the contents list beside the page.
  late final BoxStyle contentWithList = const BoxStyle(
    on: <BoxOn>[
      BoxOn(
        BoxWhen.atLeast(LexiconSizes.contentsWidth),
        BoxStyle(
          columns: <Track>[
            Track.share(1),
            Track.between(Length.rem(12), Length.rem(17)),
          ],
        ),
      ),
    ],
  );

  late final BoxStyle article = const BoxStyle(
    grow: 1,
    width: Length.full,
    minWidth: Length.zero,
    maxWidth: Length.rem(68),
    margin: Insets.symmetric(horizontal: Length.auto),
  );

  // Breadcrumbs.

  late final BoxStyle breadcrumbs = BoxStyle(
    margin: const Insets.only(bottom: Length.px(24)),
    color: colors.muted,
    fontSize: LexiconSizes.small,
    on: const <BoxOn>[
      BoxOn(_Look.drawer, BoxStyle(margin: Insets.only(bottom: Length.px(8)))),
    ],
  );

  late final BoxStyle breadcrumbList = const BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    align: BoxAlign.center,
    columnGap: Length.rem(.5),
  );

  late final BoxStyle breadcrumb = const BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    columnGap: Length.rem(.5),
    minWidth: Length.zero,
  );

  late final BoxStyle breadcrumbLink = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    color: colors.muted,
    wordBreaking: WordBreaking.anywhere,
    transitions: _Look.eases(const <BoxChange>[BoxChange.color]),
    on: <BoxOn>[
      _Look.still,
      const BoxOn(
        _Look.drawer,
        BoxStyle(minWidth: LexiconSizes.touch, minHeight: LexiconSizes.touch),
      ),
      BoxOn(
        BoxWhen.hovered,
        _Look.underlined.under(BoxStyle(color: colors.text)),
      ),
      BoxOn(BoxWhen.pressed, BoxStyle(color: colors.accentText)),
    ],
  );

  late final BoxStyle breadcrumbHere = BoxStyle(
    color: colors.text,
    wordBreaking: WordBreaking.anywhere,
  );

  // Text.

  late final BoxStyle prose = BoxStyle(
    maxWidth: const Length.ch(72),
    color: colors.text,
    fontSize: const Length.rem(1),
    leading: 1.7,
    wordBreaking: WordBreaking.anywhere,
  );

  late final BoxStyle landingProse = const BoxStyle(maxWidth: Length.none);

  late final BoxStyle _heading = BoxStyle(
    fonts: fonts.heading,
    weight: 700,
    leading: 1.2,
    color: colors.text,
  );

  late final BoxStyle _pageTitle = const BoxStyle(
    margin: Insets.only(bottom: Length.px(24)),
    fontSize: Length.rem(2.25),
    leading: 1.1,
    on: <BoxOn>[BoxOn(_Look.drawer, BoxStyle(fontSize: Length.rem(1.75)))],
  );

  late final BoxStyle _sectionTitle = const BoxStyle(
    fontSize: Length.rem(1.75),
    minWidth: Length.zero,
    wordBreaking: WordBreaking.anywhere,
    on: <BoxOn>[BoxOn(_Look.drawer, BoxStyle(fontSize: Length.rem(1.25)))],
  );

  late final BoxStyle _partTitle = const BoxStyle(
    fontSize: Length.rem(1.25),
    weight: 600,
    minWidth: Length.zero,
    wordBreaking: WordBreaking.anywhere,
    on: <BoxOn>[BoxOn(_Look.drawer, BoxStyle(fontSize: Length.rem(1.0625)))],
  );

  late final BoxStyle _smallTitle = const BoxStyle(
    margin: Insets.only(top: Length.px(24), bottom: Length.px(8)),
    fontSize: Length.rem(1.0625),
    weight: 600,
  );

  late final List<List<BoxStyle>> _headings = <List<BoxStyle>>[
    <BoxStyle>[_heading, _pageTitle],
    <BoxStyle>[_heading, _sectionTitle],
    <BoxStyle>[_heading, _partTitle],
    <BoxStyle>[_heading, _smallTitle],
  ];

  /// The letters of a heading with a level of 1 to 6. The space around those
  /// with the levels 2 and 3 comes from [headingRow].
  List<BoxStyle> heading(int level) => _headings[level > 4 ? 3 : level - 1];

  late final BoxStyle _headingRow = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.baseline,
    columnGap: Length.rem(.5),
  );

  late final List<BoxStyle> _sectionRow = <BoxStyle>[
    _headingRow,
    const BoxStyle(
      margin: Insets.only(top: Length.px(48), bottom: Length.px(16)),
      on: <BoxOn>[
        BoxOn(_Look.drawer, BoxStyle(margin: Insets.only(top: Length.px(40)))),
      ],
    ),
  ];

  late final List<BoxStyle> _partRow = <BoxStyle>[
    _headingRow,
    const BoxStyle(
      margin: Insets.only(top: Length.px(32), bottom: Length.px(12)),
    ),
  ];

  List<BoxStyle> headingRow(int level) => level == 2 ? _sectionRow : _partRow;

  /// The link beside a heading that leads to the heading itself.
  late final BoxStyle headingLink = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    justify: BoxAlign.center,
    alignSelf: BoxAlign.center,
    shrink: 0,
    minWidth: const Length.px(24),
    minHeight: const Length.px(24),
    color: colors.muted,
    weight: 500,
    opacity: 0,
    transitions: _Look.eases(const <BoxChange>[BoxChange.opacity]),
    on: <BoxOn>[
      _Look.still,
      const BoxOn(
        _Look.drawer,
        BoxStyle(
          minWidth: LexiconSizes.touch,
          minHeight: LexiconSizes.touch,
          margin: Insets.symmetric(vertical: Length.px(-8)),
        ),
      ),
      BoxOn(
        BoxWhen.hovered,
        BoxStyle(
          color: colors.accent,
          decoration: TextDecoration.underline,
          decorationWidth: 2,
          decorationGap: const Length.em(.2),
        ),
      ),
      const BoxOn(
        BoxWhen.any(<BoxWhen>[
          BoxWhen.around(LookGroups.heading, BoxState.hovered),
          BoxWhen.focused,
        ]),
        BoxStyle(opacity: 1),
      ),
    ],
  );

  late final BoxStyle paragraph = BoxStyle(
    margin: const Insets.only(bottom: Length.rem(1)),
    color: colors.text,
  );

  late final BoxStyle strong = BoxStyle(weight: 700, color: colors.text);
  late final BoxStyle emphasis = const BoxStyle(slant: FontStyle.italic);
  late final BoxStyle struck = const BoxStyle(
    decoration: TextDecoration.lineThrough,
  );

  late final BoxStyle link = BoxStyle(
    color: colors.accentText,
    weight: 500,
    decoration: TextDecoration.underline,
    decorationWidth: 1,
    decorationGap: const Length.em(.2),
    transitions: _Look.eases(const <BoxChange>[BoxChange.decorationWidth]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(
        BoxWhen.hovered,
        BoxStyle(color: colors.accent, opacity: .8, decorationWidth: 2),
      ),
    ],
  );

  /// The arrow after a link that leaves the site. It is part of the line, so
  /// the last word never parts from it.
  late final BoxStyle externalMark = const BoxStyle(
    margin: Insets.only(left: Length.em(.15)),
    padding: Insets.only(left: Length.em(.8)),
    background: TextInk(),
    mask: <BoxFill>[
      DrawingFill(
        <String>['M7 7h10v10', 'M7 17 17 7'],
        stroke: 2.5,
        place: FillPlace(
          width: Length.em(.7),
          x: Length.percent(50),
          y: Length.percent(50),
          repeat: false,
        ),
      ),
    ],
  );

  late final BoxStyle inlineCode = BoxStyle(
    padding: const Insets.symmetric(
      vertical: Length.em(.1),
      horizontal: Length.em(.35),
    ),
    corners: corners,
    border: BoxLines.all(line),
    background: colors.surface,
    color: colors.text,
    fonts: fonts.mono,
    fontSize: const Length.em(.875),
    weight: 500,
    leading: 1.7,
  );

  late final BoxStyle list = const BoxStyle(
    margin: Insets.only(bottom: Length.rem(1)),
    padding: Insets.only(left: Length.rem(1.5)),
  );

  late final BoxStyle listItem = BoxStyle(
    margin: const Insets.only(bottom: Length.rem(.25)),
    color: colors.text,
    markerColor: colors.muted,
  );

  late final BoxStyle followingItem = const BoxStyle(
    margin: Insets.only(top: Length.px(6)),
  );

  late final BoxStyle quote = BoxStyle(
    margin: const Insets.symmetric(vertical: Length.px(24)),
    padding: const Insets.only(left: Length.px(20)),
    border: BoxLines.only(left: BoxLine(2, colors.line)),
    color: colors.muted,
  );

  late final BoxStyle rule = BoxStyle(
    margin: const Insets.symmetric(vertical: Length.px(48)),
    border: BoxLines.only(top: line),
  );

  late final BoxStyle image = const BoxStyle(
    maxWidth: Length.full,
    height: Length.auto,
  );

  // Code blocks.

  late final BoxStyle codeFrame = const BoxStyle(
    position: BoxPosition.relative,
    margin: Insets.symmetric(
      vertical: Length.max(<Length>[Length.rem(1.5), Length.px(24)]),
    ),
  );

  late final BoxStyle codeBlock = BoxStyle(
    position: BoxPosition.relative,
    overflowX: BoxOverflow.auto,
    padding: const Insets.symmetric(
      vertical: Length.px(16),
      horizontal: Length.px(20),
    ),
    corners: corners,
    border: BoxLines.all(line),
    background: colors.surface,
    fonts: fonts.mono,
    fontSize: LexiconSizes.small,
    leading: 1.6,
    whiteSpace: WhiteSpace.pre,
  );

  late final BoxStyle codeText = BoxStyle(color: colors.text, leading: 1.7);

  late final BoxStyle codeActions = const BoxStyle(
    position: BoxPosition.absolute,
    top: Length.rem(.5),
    right: Length.rem(.5),
    layer: 1,
    display: BoxDisplay.flex,
  );

  late final BoxStyle copied = BoxStyle(color: colors.accentText);

  late final BoxStyle _codeLiteral = BoxStyle(color: colors.accentText);
  late final BoxStyle _codeComment = BoxStyle(
    color: colors.muted,
    slant: FontStyle.italic,
  );
  late final BoxStyle _codePlain = BoxStyle(color: colors.text);

  /// How a piece of code differs from the text around it, or null where it
  /// looks the same.
  BoxStyle? codeToken(TokenKind kind) => switch (kind) {
    TokenKind.string ||
    TokenKind.attr ||
    TokenKind.literal ||
    TokenKind.number ||
    TokenKind.type => _codeLiteral,
    TokenKind.comment => _codeComment,
    TokenKind.keyword ||
    TokenKind.section ||
    TokenKind.link ||
    TokenKind.selectorTag ||
    TokenKind.function ||
    TokenKind.params ||
    TokenKind.title ||
    TokenKind.titleClass ||
    TokenKind.titleFunction ||
    TokenKind.titleInherited ||
    TokenKind.variable ||
    TokenKind.constant ||
    TokenKind.languageVariable ||
    TokenKind.classDeclaration ||
    TokenKind.builtIn => _codePlain,
    _ => null,
  };

  // Tooltips.

  late final BoxStyle tooltipAnchor = const BoxStyle(
    position: BoxPosition.relative,
    display: BoxDisplay.inlineFlex,
  );

  late final BoxStyle tooltip = BoxStyle(
    position: BoxPosition.absolute,
    bottom: Length.full,
    left: const Length.percent(50),
    layer: 9999,
    width: Length.maxContent,
    maxWidth: const Length.min(<Length>[
      Length.px(320),
      Length.sum(<Length>[Length.vw(100), Length.px(-16)]),
    ]),
    margin: const Insets.only(bottom: Length.px(8)),
    padding: const Insets.symmetric(
      vertical: Length.px(6),
      horizontal: Length.px(12),
    ),
    corners: corners,
    shadows: <Shade>[Shade(colors.shadow, y: 4, blur: 6, spread: -1)],
    background: colors.surface,
    color: colors.text,
    fontSize: const Length.px(12),
    weight: 500,
    leading: 1.4,
    wordBreaking: WordBreaking.anywhere,
    catchesPointer: false,
    transform: const <BoxTransform>[Shift(x: Length.percent(-50))],
    opacity: 0,
    visible: false,
    transitions: _Look.eases(const <BoxChange>[
      BoxChange.opacity,
      BoxChange.visibility,
    ]),
    on: const <BoxOn>[_Look.still],
  );

  late final BoxStyle tooltipShown = const BoxStyle(opacity: 1, visible: true);

  late final BoxStyle tooltipArrow = BoxStyle(
    position: BoxPosition.absolute,
    bottom: const Length.px(-4),
    left: const Length.percent(50),
    width: const Length.px(8),
    height: const Length.px(8),
    margin: const Insets.only(left: Length.px(-4)),
    background: colors.surface,
    transform: const <BoxTransform>[Turn(45)],
  );

  // Alerts.

  late final BoxStyle alert = BoxStyle(
    margin: const Insets.symmetric(vertical: Length.px(24)),
    padding: const Insets.symmetric(
      vertical: Length.px(16),
      horizontal: Length.px(20),
    ),
    corners: corners,
    border: BoxLines.all(line),
    background: colors.surface,
    color: colors.text,
  );

  BoxStyle alertTitle(AlertKind kind) => _alertTitle.under(
    BoxStyle(
      color: switch (kind) {
        AlertKind.warning || AlertKind.caution => colors.warning,
        _ => colors.text,
      },
    ),
  );

  late final BoxStyle _alertTitle = const BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: Length.rem(.45),
    fontSize: Length.rem(1),
    weight: 500,
    leading: 1.55,
    tracking: Length.px(.35),
    textTransform: TextTransform.uppercase,
  );

  late final BoxStyle alertText = BoxStyle(
    margin: const Insets.only(top: Length.px(8)),
    color: colors.text,
    fontSize: const Length.rem(1),
    leading: 1.55,
  );

  // Tables.

  late final BoxStyle tableFrame = BoxStyle(
    maxWidth: Length.full,
    overflowX: BoxOverflow.auto,
    margin: const Insets.symmetric(vertical: Length.px(24)),
    corners: corners,
    border: BoxLines.all(line),
    wordBreaking: WordBreaking.normal,
  );

  late final BoxStyle table = const BoxStyle(
    width: Length.full,
    tableLines: TableLines.collapse,
    fontSize: LexiconSizes.small,
  );

  late final BoxStyle tableCell = BoxStyle(
    padding: const Insets.symmetric(
      vertical: Length.px(12),
      horizontal: Length.px(16),
    ),
    border: BoxLines.all(line),
    color: colors.muted,
    textAlign: TextAlign.left,
    lineSeat: LineSeat.top,
  );

  late final BoxStyle tableHeading = BoxStyle(
    border: BoxLines.only(bottom: lineStrong),
    background: colors.surface,
    weight: 600,
    whiteSpace: WhiteSpace.nowrap,
  );

  late final BoxStyle lastRowCell = const BoxStyle(
    border: BoxLines.only(bottom: BoxLine.none),
  );

  // The list of sections on a home page.

  late final BoxStyle sectionIndex = const BoxStyle(
    display: BoxDisplay.grid,
    columns: <Track>[
      Track.fitting(Length.min(<Length>[Length.full, Length.rem(13)])),
    ],
    columnGap: Length.rem(1),
    rowGap: Length.rem(1),
    margin: Insets.only(top: Length.rem(1.5)),
  );

  late final BoxStyle sectionCard = BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    rowGap: const Length.rem(.5),
    padding: const Insets.all(Length.px(24)),
    corners: corners,
    border: BoxLines.all(line),
    background: colors.surface,
    color: colors.text,
  );

  late final BoxStyle sectionCardTitle = BoxStyle(
    color: colors.text,
    fonts: fonts.heading,
    fontSize: const Length.rem(1.25),
    weight: 600,
    leading: 1.2,
  );

  late final BoxStyle sectionCardTitleLink = BoxStyle(
    color: colors.text,
    weight: 600,
    decoration: TextDecoration.none,
    decorationGap: const Length.em(.2),
    on: <BoxOn>[
      const BoxOn(
        _Look.drawer,
        BoxStyle(
          display: BoxDisplay.inlineFlex,
          align: BoxAlign.center,
          minHeight: LexiconSizes.touch,
        ),
      ),
      BoxOn(
        BoxWhen.hovered,
        BoxStyle(
          color: colors.accent,
          opacity: .8,
          decoration: TextDecoration.underline,
        ),
      ),
    ],
  );

  late final BoxStyle sectionCardCount = BoxStyle(
    color: colors.muted,
    fontSize: LexiconSizes.small,
  );

  late final BoxStyle sectionCardText = BoxStyle(color: colors.muted);

  late final BoxStyle sectionCardLinks = const BoxStyle(
    margin: Insets.only(top: Length.rem(.25)),
  );

  late final BoxStyle sectionCardLink = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    minHeight: const Length.px(36),
    color: colors.text,
    weight: 500,
    decoration: TextDecoration.none,
    on: <BoxOn>[
      const BoxOn(_Look.drawer, BoxStyle(minHeight: LexiconSizes.touch)),
      BoxOn(BoxWhen.hovered, BoxStyle(color: colors.accentText, opacity: .8)),
    ],
  );

  // Below the text.

  late final BoxStyle pageDetails = BoxStyle(
    display: BoxDisplay.flex,
    wrap: true,
    align: BoxAlign.center,
    columnGap: const Length.rem(1),
    rowGap: const Length.rem(1),
    margin: const Insets.only(top: Length.rem(2)),
    padding: const Insets.only(top: Length.rem(1)),
    border: BoxLines.only(top: line),
  );

  late final BoxStyle pageDetail = BoxStyle(
    display: BoxDisplay.inlineFlex,
    align: BoxAlign.center,
    columnGap: const Length.rem(.375),
    color: colors.muted,
    fontSize: LexiconSizes.small,
  );

  late final BoxStyle neighbors = const BoxStyle(
    display: BoxDisplay.grid,
    columns: Track.two,
    columnGap: Length.rem(1),
    rowGap: Length.rem(1),
    margin: Insets.only(top: Length.rem(2)),
    on: <BoxOn>[BoxOn(BoxWhen.atMost(640), BoxStyle(columns: Track.one))],
  );

  late final BoxStyle neighbor = BoxStyle(
    display: BoxDisplay.flex,
    align: BoxAlign.center,
    columnGap: const Length.rem(.75),
    minWidth: Length.zero,
    minHeight: LexiconSizes.control,
    padding: const Insets.symmetric(
      vertical: Length.rem(1),
      horizontal: Length.rem(1.25),
    ),
    corners: corners,
    border: BoxLines.all(line),
    background: colors.page,
    color: colors.text,
    transitions: _Look.eases(const <BoxChange>[
      BoxChange.background,
      BoxChange.color,
    ]),
    on: <BoxOn>[
      _Look.still,
      BoxOn(BoxWhen.hovered, BoxStyle(background: colors.raised)),
    ],
  );

  late final BoxStyle nextNeighbor = const BoxStyle(
    column: GridSpan.at(2),
    justify: BoxAlign.end,
    textAlign: TextAlign.right,
    on: <BoxOn>[BoxOn(BoxWhen.atMost(640), BoxStyle(column: GridSpan.auto))],
  );

  late final BoxStyle neighborArrow = BoxStyle(
    display: BoxDisplay.inlineFlex,
    shrink: 0,
    color: colors.muted,
  );

  late final BoxStyle neighborText = const BoxStyle(
    display: BoxDisplay.flex,
    direction: FlexDirection.column,
    rowGap: Length.rem(.25),
    minWidth: Length.zero,
  );

  late final BoxStyle neighborLabel = BoxStyle(
    color: colors.muted,
    fontSize: const Length.rem(.8125),
  );

  late final BoxStyle neighborTitle = const BoxStyle(
    weight: 500,
    wordBreaking: WordBreaking.anywhere,
  );
}
