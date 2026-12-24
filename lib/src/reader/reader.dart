import 'dart:async';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../library.dart';
import '../look.dart';
import '../site.dart';
import 'article.dart';
import 'contents_list.dart';
import 'footer.dart';
import 'scope.dart';
import 'sidebar.dart';
import 'top_bar.dart';

/// A documentation site with its bars, sidebar and pages.
class LexiconReader extends StatefulWidget {
  final LexiconSite site;
  final LexiconLibrary library;

  /// The page to start with.
  final LexiconPage page;

  /// Runs once the reader shows another page.
  final ValueChanged<LexiconPage>? onPage;

  const LexiconReader({
    required this.site,
    required this.library,
    required this.page,
    this.onPage,
    super.key,
  });

  @override
  State<LexiconReader> createState() => _LexiconReaderState();
}

class _LexiconReaderState extends State<LexiconReader> {
  late LexiconPage _page = widget.page;
  KeyHandler? _onKey;

  @override
  void didUpdateWidget(LexiconReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.page != oldWidget.page) _page = widget.page;
  }

  /// Counts the addresses, because a slow page can come after a later one.
  int _opened = 0;

  FutureOr<bool> _open(Uri address) {
    final int run = ++_opened;
    final String? route = widget.site.routeOf(address);
    if (route == null) return false;
    final FutureOr<LexiconPage?> found = widget.library.page(route);
    return found is Future<LexiconPage?>
        ? found.then((LexiconPage? page) => run == _opened && _show(page))
        : _show(found);
  }

  bool _show(LexiconPage? page) {
    if (page == null || !mounted) return false;
    setState(() => _page = page);
    widget.onPage?.call(page);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = widget.site.look;
    return StyledPage(
      style: look.page,
      selection: look.selection,
      focus: look.focus,
      scrollbar: look.scrollbar,
      dark: look.dark,
      scrollInset: LexiconSizes.topBar + 16,
      onKey: (KeyPress press) => _onKey?.call(press) ?? false,
      routes: PageRoutes(
        open: _open,
        focus: ArticlePage.titleIdOf(_page),
        smooth: true,
      ),
      child: ReaderScope(
        site: widget.site,
        library: widget.library,
        page: _page,
        child: _Frame(
          page: _page,
          onKeys: (KeyHandler handler) => _onKey = handler,
        ),
      ),
    );
  }
}

/// The parts of the page and the drawer that covers it on a small screen.
class _Frame extends StatefulWidget {
  final LexiconPage page;

  /// Hands over what follows the keys that no box has used.
  final ValueChanged<KeyHandler> onKeys;

  const _Frame({required this.page, required this.onKeys});

  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> {
  late PageWindow _window;
  VoidCallback? _stopResize;

  /// Whether the sidebar is a drawer in this window.
  bool _hasDrawer = false;
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    widget.onKeys(_onKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _window = PageWindow.of(context);
    if (_stopResize != null) return;
    _stopResize = _window.onResize(_measure);
    _window.afterBuild(() {
      if (mounted) _measure();
    });
  }

  @override
  void didUpdateWidget(_Frame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.page != oldWidget.page && _drawerOpen) {
      _drawerOpen = false;
      _window.holdScroll(false);
    }
  }

  @override
  void dispose() {
    _stopResize?.call();
    if (_drawerOpen) _window.holdScroll(false);
    super.dispose();
  }

  void _measure() {
    final bool hasDrawer = _window.width <= LexiconSizes.drawerWidth;
    if (hasDrawer == _hasDrawer) return;
    setState(() => _hasDrawer = hasDrawer);
    if (!hasDrawer) _close();
  }

  void _toggle() {
    if (_drawerOpen) {
      _close();
    } else {
      _openDrawer(() => _window.moveFocus(const <String>[ReaderIds.nav], 1));
    }
  }

  void _openDrawer(VoidCallback then) {
    if (!_hasDrawer) return;
    setState(() => _drawerOpen = true);
    _window
      ..holdScroll(true)
      ..afterBuild(then);
  }

  void _close({bool returns = false}) {
    if (!_drawerOpen) return;
    setState(() => _drawerOpen = false);
    _window.holdScroll(false);
    if (returns) _window.focus(ReaderIds.menuButton);
  }

  bool _onKey(KeyPress press) {
    if ((press.meta || press.control) &&
        press.character?.toLowerCase() == 'k') {
      if (!_hasDrawer) {
        _window.focus(ReaderIds.search);
      } else if (_drawerOpen) {
        _window.focus(ReaderIds.drawerSearch);
      } else {
        _openDrawer(() => _window.focus(ReaderIds.drawerSearch));
      }
      return true;
    }
    if (!_drawerOpen) return false;
    switch (press.key) {
      case BoxKey.escape:
        _close(returns: true);
        return true;
      case BoxKey.tab:
        _window.moveFocus(
          const <String>[ReaderIds.topBar, ReaderIds.sidebar],
          press.shift ? -1 : 1,
          wraps: true,
        );
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconLook look = scope.look;
    final LexiconPage page = scope.page;
    final bool hasContents = page.contents.isNotEmpty;
    return StyledBox(
      styles: <BoxStyle>[look.frame],
      children: <Widget>[
        StyledBox(
          tag: BoxTag.a,
          href: scope.placeOf(ReaderIds.main),
          inert: _drawerOpen,
          styles: <BoxStyle>[look.skipLink],
          children: const <Widget>[TextRun('Skip to content')],
        ),
        TopBar(drawerOpen: _drawerOpen, onMenu: _toggle, onTap: _close),
        StyledBox(
          styles: <BoxStyle>[look.body],
          children: <Widget>[
            Sidebar(
              open: _drawerOpen,
              hidden: _hasDrawer && !_drawerOpen,
              onFollow: _close,
            ),
            StyledBox(
              styles: <BoxStyle>[look.scrim, if (_drawerOpen) look.scrimOpen],
              onTap: () => _close(returns: true),
            ),
            StyledBox(
              tag: BoxTag.main,
              id: ReaderIds.main,
              tabIndex: -1,
              inert: _drawerOpen,
              styles: <BoxStyle>[look.main],
              children: <Widget>[
                StyledBox(
                  styles: <BoxStyle>[
                    look.content,
                    if (hasContents) look.contentWithList,
                  ],
                  children: <Widget>[
                    ArticlePage(key: ValueKey<String>(page.route)),
                    if (hasContents)
                      ContentsList(key: ValueKey<String>('of ${page.route}')),
                  ],
                ),
                const PageFooter(),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
