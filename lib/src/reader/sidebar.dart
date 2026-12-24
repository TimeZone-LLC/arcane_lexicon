import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'icons.dart';
import 'scope.dart';
import 'search_box.dart';

/// The navigation beside the page, or in a drawer on a small screen.
class Sidebar extends StatefulWidget {
  final bool open;

  /// Whether it is a closed drawer.
  final bool hidden;

  /// Runs for a press on one of its links.
  final VoidCallback onFollow;

  const Sidebar({
    required this.open,
    required this.hidden,
    required this.onFollow,
    super.key,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  String? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String route = ReaderScope.of(context).page.route;
    if (route == _route) return;
    _route = route;
    final PageWindow window = PageWindow.of(context);
    // The sections open and close after the first build.
    window.afterBuild(
      () => window.afterBuild(() {
        if (mounted) _revealCurrent(window);
      }),
    );
  }

  /// Scrolls the sidebar alone, so that the link to the page is in sight.
  static void _revealCurrent(PageWindow window) {
    final PageScroll? scroll = window.scrollOf(ReaderIds.sidebar);
    final BoxArea? sidebar = window.areaOf(ReaderIds.sidebar);
    final BoxArea? link = window.areaOf(ReaderIds.currentLink);
    if (scroll == null || sidebar == null || link == null) return;
    if (link.top >= sidebar.top && link.bottom <= sidebar.bottom) return;
    scroll.moveTo(y: scroll.y + link.top - sidebar.top - scroll.height / 3);
  }

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconLook look = scope.look;
    final NavTree nav = scope.book.nav;
    return StyledBox(
      tag: BoxTag.aside,
      id: ReaderIds.sidebar,
      inert: widget.hidden,
      semantics: BoxSemantics(hidden: widget.hidden),
      styles: <BoxStyle>[look.sidebar, if (widget.open) look.sidebarOpen],
      children: <Widget>[
        StyledBox(
          styles: <BoxStyle>[look.sidebarPanel],
          children: <Widget>[
            StyledBox(
              styles: <BoxStyle>[look.sidebarTools],
              children: <Widget>[
                StyledBox(
                  styles: <BoxStyle>[look.sidebarToolRow],
                  children: <Widget>[
                    SearchBox(
                      key: ValueKey<String>(scope.page.route),
                      id: ReaderIds.drawerSearch,
                      style: look.drawerSearch,
                    ),
                  ],
                ),
              ],
            ),
            StyledBox(styles: <BoxStyle>[look.sidebarRule]),
            StyledBox(
              tag: BoxTag.nav,
              id: ReaderIds.nav,
              semantics: const BoxSemantics(label: 'Documentation'),
              styles: <BoxStyle>[look.sidebarNav],
              children: <Widget>[
                if (nav.pages.isNotEmpty) _rootPages(look, nav),
                for (final NavSection section in nav.sections)
                  _section(look, section, 0),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _rootPages(LexiconLook look, NavTree nav) {
    final List<Widget> links = <Widget>[
      for (final LexiconPage page in nav.pages)
        _NavLink(page, label: nav.labelOf(page), onFollow: widget.onFollow),
    ];
    return StyledBox(
      styles: <BoxStyle>[look.navSection],
      children: <Widget>[
        if (nav.title case final String title)
          _Fold(
            title: title,
            depth: 0,
            startsOpen: true,
            holdsPage: nav.pages.any(
              (LexiconPage page) => page.route == _route,
            ),
            children: links,
          )
        else
          StyledBox(styles: <BoxStyle>[look.navTree], children: links),
      ],
    );
  }

  Widget _section(LexiconLook look, NavSection section, int depth) => StyledBox(
    key: ValueKey<String>(section.route),
    styles: <BoxStyle>[
      if (depth == 0) look.navSection else look.nestedNavSection,
    ],
    children: <Widget>[
      _Fold(
        title: section.title,
        icon: section.icon,
        depth: depth,
        startsOpen: !section.collapsed,
        holdsPage: section.allPages.any(
          (LexiconPage page) => page.route == _route,
        ),
        children: <Widget>[
          for (final LexiconPage page in section.pages)
            _NavLink(
              page,
              label: section.labelOf(page),
              semanticLabel: section.semanticLabelOf(page),
              onFollow: widget.onFollow,
            ),
          for (final NavSection nested in section.sections)
            _section(look, nested, depth + 1),
        ],
      ),
    ],
  );
}

class _NavLink extends StatelessWidget {
  final LexiconPage page;
  final String label;
  final String? semanticLabel;
  final VoidCallback onFollow;

  const _NavLink(
    this.page, {
    required this.label,
    required this.onFollow,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final bool current = page.route == scope.page.route;
    return StyledBox(
      key: ValueKey<String>(page.route),
      tag: BoxTag.a,
      id: current ? ReaderIds.currentLink : null,
      href: scope.site.addressOf(page.route),
      semantics: BoxSemantics(
        label: semanticLabel,
        current: current ? BoxCurrent.page : null,
      ),
      styles: scope.look.navLink,
      onTap: onFollow,
      children: <Widget>[?_iconOf(scope, page.icon), TextRun(label)],
    );
  }
}

Widget? _iconOf(ReaderScope scope, String? letter) =>
    letter == null || !scope.site.sidebarIcons
    ? null
    : ReaderLetter(letter, styles: <BoxStyle>[scope.look.navIcon]);

/// A part of the navigation under a title that folds it away. The choice of
/// the reader stays for later visits.
class _Fold extends StatefulWidget {
  final String title;

  /// A letter of the icon font.
  final String? icon;
  final int depth;
  final bool startsOpen;

  /// Whether the page on screen is in it. Then it never starts closed.
  final bool holdsPage;
  final List<Widget> children;

  const _Fold({
    required this.title,
    required this.depth,
    required this.startsOpen,
    required this.holdsPage,
    required this.children,
    this.icon,
  });

  @override
  State<_Fold> createState() => _FoldState();
}

class _FoldState extends State<_Fold> {
  late PageWindow _window;
  late bool _open = widget.startsOpen || widget.holdsPage;

  /// Counts how often the code has opened or closed the box.
  int _moves = 0;
  LexiconPage? _page;

  String get _name => 'kb-collapse-${widget.title}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _window = PageWindow.of(context);
    final LexiconPage page = ReaderScope.of(context).page;
    if (page == _page) return;
    final bool followed = _page != null;
    _page = page;
    _window.afterBuild(() {
      if (mounted) _settle(followed: followed);
    });
  }

  /// Opens or closes the box for the page. A box that is open after a followed
  /// link stays open from then on.
  void _settle({required bool followed}) {
    final bool open =
        widget.holdsPage ||
        switch (_window.recall(_name)) {
          'open' => true,
          'closed' => false,
          _ => widget.startsOpen,
        };
    if (open && followed) _window.remember(_name, 'open');
    if (open == _open) return;
    setState(() {
      _open = open;
      _moves++;
    });
  }

  void _onToggle(bool open) {
    if (open == _open) return;
    _window.remember(_name, open ? 'open' : 'closed');
    setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconLook look = scope.look;
    final bool nested = widget.depth > 0;
    return StyledBox(
      key: ValueKey<int>(_moves),
      tag: BoxTag.details,
      styles: <BoxStyle>[if (nested) look.nestedNavFold],
      open: _open,
      onToggle: _onToggle,
      children: <Widget>[
        StyledBox(
          tag: BoxTag.summary,
          groups: const <String>[LookGroups.summary],
          styles: <BoxStyle>[
            ...look.navSummary,
            if (nested) look.nestedNavSummary,
          ],
          children: <Widget>[
            ?_iconOf(scope, widget.icon),
            StyledBox.text(widget.title),
            StyledBox(
              tag: BoxTag.span,
              styles: <BoxStyle>[
                look.navChevron,
                if (_open) look.navChevronOpen,
              ],
              children: <Widget>[
                StyledDrawing(
                  ReaderDrawings.chevron,
                  styles: <BoxStyle>[look.drawing],
                ),
              ],
            ),
          ],
        ),
        StyledBox(
          styles: <BoxStyle>[look.navTree, look.navIndent(widget.depth)],
          children: widget.children,
        ),
      ],
    );
  }
}
