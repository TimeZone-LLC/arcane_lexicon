import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'blocks.dart';
import 'icons.dart';
import 'scope.dart';
import 'tooltip.dart';

/// Draws the text inside a block.
final class InlineText {
  final ReaderScope scope;
  final LexiconLook look;

  /// How many words with a tooltip it has drawn.
  int _tips = 0;

  InlineText(this.scope) : look = scope.look;

  static const Widget _lineBreak = StyledBox(
    tag: BoxTag.span,
    styles: <BoxStyle>[BoxStyle(display: BoxDisplay.block)],
  );

  /// With [marksExternal] an arrow follows each link to another site.
  List<Widget> of(
    List<Inline> inlines, {
    bool marksExternal = true,
  }) => <Widget>[
    for (final Inline inline in inlines)
      switch (inline) {
        TextInline() => TextRun(inline.text),
        StrongInline() => _wrap(BoxTag.strong, look.strong, inline),
        EmphasisInline() => _wrap(BoxTag.em, look.emphasis, inline),
        StrikethroughInline() => _wrap(BoxTag.del, look.struck, inline),
        LinkInline() => _link(inline, marksExternal: marksExternal),
        CodeInline() => StyledBox.text(
          inline.text,
          tag: BoxTag.code,
          styles: <BoxStyle>[look.inlineCode],
        ),
        ImageInline() => picture(inline.src, inline.alt, inline.attributes),
        LineBreakInline() => _lineBreak,
        HtmlInline() => StyledBox(
          tag: tagOf(inline.tag) ?? BoxTag.span,
          children: of(inline.children, marksExternal: marksExternal),
        ),
        KbdInline() => StyledBox.text(
          inline.label,
          tag: BoxTag.kbd,
          styles: <BoxStyle>[look.key],
        ),
        BadgeInline() => _wrap(BoxTag.span, look.badge(inline.tone), inline),
        IconInline() => ReaderLetter(
          inline.icon,
          styles: <BoxStyle>[
            look.inlineIcon,
            look.iconSize(_sizes[inline.size]!.pixels),
          ],
        ),
        TooltipInline() => _Explained(
          inline.tip,
          id: 'tip:${++_tips}',
          children: of(inline.children),
        ),
        FilePathInline() => StyledBox(
          tag: BoxTag.code,
          styles: <BoxStyle>[look.filePath],
          children: <Widget>[
            ReaderLetter(
              inline.icon,
              styles: <BoxStyle>[
                look.filePathIcon,
                look.iconSize(IconSize.xs.pixels),
              ],
            ),
            TextRun(inline.path),
          ],
        ),
      },
  ];

  static const Map<IconInlineSize, IconSize> _sizes =
      <IconInlineSize, IconSize>{
        IconInlineSize.xs: IconSize.xs,
        IconInlineSize.sm: IconSize.sm,
        IconInlineSize.md: IconSize.md,
        IconInlineSize.lg: IconSize.lg,
        IconInlineSize.xl: IconSize.xl,
        IconInlineSize.xl2: IconSize.xl2,
      };

  Widget _wrap(BoxTag tag, BoxStyle style, InlineContainer inline) => StyledBox(
    tag: tag,
    styles: <BoxStyle>[style],
    children: of(inline.children),
  );

  Widget _link(LinkInline link, {required bool marksExternal}) => StyledBox(
    tag: BoxTag.a,
    href: scope.linkTo(link.href),
    title: link.title,
    styles: <BoxStyle>[look.link],
    children: <Widget>[
      ...of(link.children, marksExternal: false),
      if (marksExternal && _leavesSite(link.href))
        StyledBox(
          tag: BoxTag.span,
          semantics: BoxSemantics.decoration,
          styles: <BoxStyle>[look.externalMark],
        ),
    ],
  );

  static bool _leavesSite(String href) =>
      href.startsWith('https://') ||
      href.startsWith('http://') ||
      href.startsWith('//');

  Widget picture(String source, String alt, Map<String, String> attributes) =>
      StyledImage(
        scope.pictureAt(source),
        alt: alt,
        width: double.tryParse(attributes['width'] ?? ''),
        height: double.tryParse(attributes['height'] ?? ''),
        lazy: true,
        styles: <BoxStyle>[look.image],
      );
}

/// Words with a tooltip. The browser itself shows it on a page without
/// scripts.
class _Explained extends StatelessWidget {
  final String? tip;
  final String id;
  final List<Widget> children;

  const _Explained(this.tip, {required this.id, required this.children});

  @override
  Widget build(BuildContext context) {
    final String? tip = this.tip;
    if (tip == null) return StyledBox(tag: BoxTag.span, children: children);
    return ReaderTip(
      tip,
      id: id,
      child: StyledBox(
        tag: BoxTag.span,
        tabIndex: 0,
        title: context.isServer ? tip : null,
        semantics: BoxSemantics(describedBy: id),
        styles: <BoxStyle>[ReaderScope.of(context).look.explained],
        children: children,
      ),
    );
  }
}
