import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'scope.dart';

/// The headings of the page. It marks the one that the reader is at.
class ContentsList extends StatefulWidget {
  const ContentsList({super.key});

  @override
  State<ContentsList> createState() => _ContentsListState();
}

class _ContentsListState extends State<ContentsList> {
  /// A heading above this place in the window has been reached.
  static const double _reached = 140;

  /// Space around the marked entry after the list has scrolled to it.
  static const double _air = 16;

  late PageWindow _window;
  late List<({ContentsEntry entry, bool nested})> _entries;
  String? _active;
  VoidCallback? _stopScroll, _stopResize;

  static String _linkId(String id) => 'to-$id';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _window = PageWindow.of(context);
    if (_stopScroll != null) return;
    _entries = <({ContentsEntry entry, bool nested})>[
      for (final ContentsEntry entry in ReaderScope.of(
        context,
      ).page.contents) ...<({ContentsEntry entry, bool nested})>[
        (entry: entry, nested: false),
        for (final ContentsEntry child in entry.children)
          (entry: child, nested: true),
      ],
    ];
    _stopScroll = _window.scroll.follow(_track);
    _stopResize = _window.onResize(_track);
    _window.afterBuild(() {
      if (mounted) _track();
    });
  }

  @override
  void dispose() {
    _stopScroll?.call();
    _stopResize?.call();
    super.dispose();
  }

  void _track() {
    String active = _entries.first.entry.id;
    for (final (:ContentsEntry entry, nested: _) in _entries) {
      final BoxArea? heading = _window.areaOf(entry.id);
      if (heading != null && heading.top <= _reached) active = entry.id;
    }
    _mark(active);
  }

  void _mark(String id) {
    if (id == _active) return;
    setState(() => _active = id);
    final PageScroll? scroll = _window.scrollOf(ReaderIds.contents);
    final BoxArea? list = _window.areaOf(ReaderIds.contents);
    final BoxArea? link = _window.areaOf(_linkId(id));
    if (scroll == null || list == null || link == null) return;
    if (link.top < list.top) {
      scroll.moveTo(y: scroll.y + link.top - list.top - _air);
    } else if (link.bottom > list.bottom) {
      scroll.moveTo(y: scroll.y + link.bottom - list.bottom + _air);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconLook look = scope.look;
    return StyledBox(
      tag: BoxTag.nav,
      semantics: const BoxSemantics(label: 'On this page'),
      styles: <BoxStyle>[look.contents],
      children: <Widget>[
        StyledBox(
          id: ReaderIds.contents,
          styles: <BoxStyle>[look.contentsScroll],
          children: <Widget>[
            StyledBox.text(
              'On this page',
              tag: BoxTag.div,
              styles: <BoxStyle>[look.contentsTitle],
            ),
            StyledBox(
              tag: BoxTag.ul,
              styles: <BoxStyle>[look.contentsEntries],
              children: <Widget>[
                for (final (
                      int index,
                      ({ContentsEntry entry, bool nested}) item,
                    )
                    in _entries.indexed)
                  StyledBox(
                    tag: BoxTag.li,
                    styles: <BoxStyle>[
                      look.contentsEntry,
                      if (item.nested) look.nestedContentsEntry,
                    ],
                    children: <Widget>[
                      if (_entries.length > 1)
                        StyledBox(
                          semantics: BoxSemantics.decoration,
                          styles: <BoxStyle>[look.contentsBranch],
                        ),
                      StyledBox.text(
                        item.entry.title,
                        tag: BoxTag.a,
                        id: _linkId(item.entry.id),
                        href: scope.placeOf(item.entry.id),
                        semantics: BoxSemantics(
                          current: item.entry.id == _active
                              ? BoxCurrent.location
                              : null,
                        ),
                        styles: <BoxStyle>[look.contentsLink],
                        onTap: () => _mark(item.entry.id),
                      ),
                      if (_entries.length > 1)
                        StyledBox(
                          semantics: BoxSemantics.decoration,
                          styles: <BoxStyle>[
                            look.contentsTrunk,
                            if (index == _entries.length - 1)
                              look.contentsTrunkEnd,
                          ],
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
