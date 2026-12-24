import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'blocks.dart';
import 'icons.dart';
import 'scope.dart';

/// The text of the page with its breadcrumbs, details and neighbors.
class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key});

  /// The id of the title of [page].
  static String titleIdOf(LexiconPage page) =>
      switch (page.blocks.firstOrNull) {
        _ when page.showsHeader => ReaderIds.title,
        HeadingBlock(level: 1, :final String id) => id,
        _ => ReaderIds.main,
      };

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconLook look = scope.look;
    final LexiconPage page = scope.page;
    final List<Breadcrumb> breadcrumbs = scope.book.breadcrumbs(page);
    final List<Widget> header = <Widget>[
      if (page.showsHeader) ...<Widget>[
        StyledBox.text(
          page.title,
          tag: BoxTag.h1,
          id: ReaderIds.title,
          styles: look.heading(1),
        ),
        if (page.description case final String description)
          StyledBox.text(
            description,
            tag: BoxTag.p,
            styles: <BoxStyle>[look.paragraph],
          ),
      ],
    ];
    final Widget? demo = scope.site.demos[page.component];
    Widget prose(List<Widget> children) => StyledBox(
      styles: <BoxStyle>[look.prose, if (page.landing) look.landingProse],
      children: children,
    );
    return StyledBox(
      tag: BoxTag.article,
      styles: <BoxStyle>[look.article],
      children: <Widget>[
        if (breadcrumbs.isNotEmpty) _breadcrumbs(scope, breadcrumbs),
        if (demo != null) ...<Widget>[
          if (header.isNotEmpty) prose(header),
          StyledBox(styles: <BoxStyle>[look.demo], children: <Widget>[demo]),
        ],
        prose(<Widget>[
          if (demo == null) ...header,
          ArticleBlocks(page.blocks),
        ]),
        if (!page.landing) _details(look, page),
        if (page.showsPageNav(siteDefault: scope.site.pageNav))
          _neighbors(scope),
      ],
    );
  }

  Widget _breadcrumbs(ReaderScope scope, List<Breadcrumb> breadcrumbs) {
    final LexiconLook look = scope.look;
    return StyledBox(
      tag: BoxTag.nav,
      semantics: const BoxSemantics(label: 'Breadcrumb'),
      styles: <BoxStyle>[look.breadcrumbs],
      children: <Widget>[
        StyledBox(
          tag: BoxTag.ol,
          styles: <BoxStyle>[look.breadcrumbList],
          children: <Widget>[
            for (final (int index, Breadcrumb breadcrumb)
                in breadcrumbs.indexed)
              StyledBox(
                tag: BoxTag.li,
                styles: <BoxStyle>[look.breadcrumb],
                children: <Widget>[
                  if (index > 0)
                    StyledBox.text(
                      '\u203a',
                      semantics: BoxSemantics.decoration,
                    ),
                  if (breadcrumb.route case final String route)
                    StyledBox.text(
                      breadcrumb.label,
                      tag: BoxTag.a,
                      href: scope.site.addressOf(route),
                      styles: <BoxStyle>[look.breadcrumbLink],
                    )
                  else
                    StyledBox.text(
                      breadcrumb.label,
                      semantics: const BoxSemantics(current: BoxCurrent.page),
                      styles: <BoxStyle>[look.breadcrumbHere],
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _details(LexiconLook look, LexiconPage page) {
    Widget detail(IconData icon, String text) => StyledBox(
      styles: <BoxStyle>[look.pageDetail],
      children: <Widget>[ReaderIcon(icon), TextRun(text)],
    );
    return StyledBox(
      styles: <BoxStyle>[look.pageDetails],
      children: <Widget>[
        detail(ArcaneIcon.clock, '${page.readingTime} min read'),
        if (page.author case final String author)
          detail(ArcaneIcon.user, author),
        if (page.updated ?? page.date case final String date)
          detail(ArcaneIcon.calendar, date),
      ],
    );
  }

  Widget _neighbors(ReaderScope scope) {
    final LexiconLook look = scope.look;
    final (:LexiconPage? previous, :LexiconPage? next) = scope.book.neighbors(
      scope.page,
    );
    Widget arrow(List<String> paths) => StyledBox(
      tag: BoxTag.span,
      semantics: BoxSemantics.decoration,
      styles: <BoxStyle>[look.neighborArrow],
      children: <Widget>[StyledDrawing(paths)],
    );
    Widget text(String label, LexiconPage page) => StyledBox(
      tag: BoxTag.span,
      styles: <BoxStyle>[look.neighborText],
      children: <Widget>[
        StyledBox.text(label, styles: <BoxStyle>[look.neighborLabel]),
        StyledBox.text(page.title, styles: <BoxStyle>[look.neighborTitle]),
      ],
    );
    return StyledBox(
      tag: BoxTag.nav,
      semantics: const BoxSemantics(label: 'Previous and next page'),
      styles: <BoxStyle>[look.neighbors],
      children: <Widget>[
        if (previous != null)
          StyledBox(
            tag: BoxTag.a,
            href: scope.site.addressOf(previous.route),
            relation: 'prev',
            styles: <BoxStyle>[look.neighbor],
            children: <Widget>[
              arrow(ReaderDrawings.previous),
              text('Previous', previous),
            ],
          ),
        if (next != null)
          StyledBox(
            tag: BoxTag.a,
            href: scope.site.addressOf(next.route),
            relation: 'next',
            styles: <BoxStyle>[look.neighbor, look.nextNeighbor],
            children: <Widget>[text('Next', next), arrow(ReaderDrawings.next)],
          ),
      ],
    );
  }
}
