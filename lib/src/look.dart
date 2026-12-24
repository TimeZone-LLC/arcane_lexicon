import 'package:arcane_lexicon_core/arcane_lexicon_core.dart'
    show AlertKind, CardKind, Tone, TokenKind;
import 'package:arcane_ui/arcane_ui.dart';

part 'look_article.dart';
part 'look_components.dart';
part 'look_frame.dart';

final class LexiconColors {
  final Color page;

  /// Cards, controls, code and the current entry of a list.
  final Color surface;

  /// Popups, and surfaces under the pointer.
  final Color raised;
  final Color line;
  final Color lineStrong;

  /// The frame of the search field and the icon buttons.
  final Color controlLine;
  final Color text;
  final Color muted;
  final Color accent;

  /// The accent where it is read as text.
  final Color accentText;
  final Color selection;

  /// What went well, in badges and banners.
  final Color success;

  /// The titles of warnings.
  final Color warning;
  final Color danger;

  /// Covers the page behind the open sidebar of a small screen.
  final Color scrim;
  final Color shadow;

  const LexiconColors({
    required this.page,
    required this.surface,
    required this.raised,
    required this.line,
    required this.lineStrong,
    required this.controlLine,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentText,
    required this.selection,
    this.success = const Color(0xFF4ADE80),
    this.warning = const Color(0xFFFBBF24),
    this.danger = const Color(0xFFF87171),
    this.scrim = const Tint(0x000000, .6),
    this.shadow = const Tint(0x000000, .1),
  });
}

final class LexiconFonts {
  final List<String> body;
  final List<String> heading;
  final List<String> mono;
  final List<String> icons;

  /// For the search field. Null leaves it in [body].
  final List<String>? field;

  const LexiconFonts({
    required this.body,
    required this.heading,
    this.mono = const <String>['ui-monospace', 'Menlo', 'monospace'],
    this.icons = const <String>['lucide', 'sans-serif'],
    this.field,
  });
}

/// The look of a documentation site. A site passes its colors and fonts, and
/// can extend the class to replace single styles.
class LexiconLook extends _Look with _FrameLook, _ArticleLook, _ComponentLook {
  @override
  final LexiconColors colors;
  @override
  final LexiconFonts fonts;

  /// The rounding of every card, control and frame.
  @override
  final BoxCorners corners;

  /// Whether the controls that the platform draws are the dark ones.
  final bool dark;

  LexiconLook({
    required this.colors,
    required this.fonts,
    this.corners = const BoxCorners.all(Length.px(10)),
    this.dark = true,
  });
}

/// What the parts of a look have in common.
abstract class _Look {
  LexiconColors get colors;
  LexiconFonts get fonts;
  BoxCorners get corners;

  /// From here down the sidebar is a drawer and controls grow for fingers.
  static const BoxWhen drawer = BoxWhen.atMost(LexiconSizes.drawerWidth);
  static const BoxWhen beside = BoxWhen.atLeast(LexiconSizes.drawerWidth + 1);

  static const Duration quick = Duration(milliseconds: 150);

  static const BoxOn still = BoxOn(
    BoxWhen.reducedMotion,
    BoxStyle(transitions: <BoxTransition>[]),
  );

  static List<BoxTransition> eases(List<BoxChange> changes) => <BoxTransition>[
    BoxTransition(changes, duration: quick),
  ];

  late final BoxLine line = BoxLine(1, colors.line);
  late final BoxLine lineStrong = BoxLine(1, colors.lineStrong);

  /// Marks the box that the keyboard is on.
  late final BoxStyle focus = BoxStyle(
    outline: BoxLine(2, colors.accent),
    outlineGap: 2,
  );

  /// A line under a text link while the pointer is on it.
  static const BoxStyle underlined = BoxStyle(
    decoration: TextDecoration.underline,
    decorationWidth: 1,
    decorationGap: Length.em(.25),
  );
}

abstract final class LexiconSizes {
  /// The widest window that has the sidebar in a drawer.
  static const double drawerWidth = 900;

  /// The narrowest window with a contents list beside the page.
  static const double contentsWidth = 1201;
  static const double topBar = 64;

  static const Length gutter = Length.clamp(
    Length.px(16),
    Length.vw(3),
    Length.px(32),
  );
  static const Length articleGutter = Length.clamp(
    Length.rem(1.5),
    Length.vw(4),
    Length.rem(3.5),
  );
  static const Length small = Length.rem(.875);

  /// A control that is easy to press.
  static const Length control = Length.rem(2.75);
  static const Length touch = Length.px(44);
}
