import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'scope.dart';

final class ReaderTab {
  final String label;
  final List<Widget> children;

  const ReaderTab(this.label, this.children);
}

/// Shows one of its [tabs] at a time. The others stay in the page.
class ReaderTabs extends StatefulWidget {
  /// What the ids of its tabs and panels start with.
  final String id;
  final List<ReaderTab> tabs;
  final int initialIndex;
  final List<BoxStyle> styles;
  final BoxStyle panelStyle;

  const ReaderTabs({
    required this.id,
    required this.tabs,
    required this.panelStyle,
    this.initialIndex = 0,
    this.styles = const <BoxStyle>[],
    super.key,
  });

  @override
  State<ReaderTabs> createState() => _ReaderTabsState();
}

class _ReaderTabsState extends State<ReaderTabs> {
  late int _shown = widget.initialIndex;

  String _tabId(int index) => '${widget.id}:$index';
  String _panelId(int index) => '${widget.id}:$index:panel';

  void _show(int index) {
    if (index != _shown) setState(() => _shown = index);
  }

  bool _onKey(KeyPress press) {
    if (press.control || press.alt || press.meta || press.shift) return false;
    final int count = widget.tabs.length;
    final int? index = switch (press.key) {
      BoxKey.arrowLeft => (_shown - 1) % count,
      BoxKey.arrowRight => (_shown + 1) % count,
      BoxKey.home => 0,
      BoxKey.end => count - 1,
      _ => null,
    };
    if (index == null) return false;
    _show(index);
    PageWindow.of(context).focus(_tabId(index));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = ReaderScope.of(context).look;
    return StyledBox(
      styles: widget.styles,
      children: <Widget>[
        StyledBox(
          semantics: const BoxSemantics(role: BoxRole.tabList),
          styles: <BoxStyle>[look.tabList],
          onKey: _onKey,
          children: <Widget>[
            for (final (int index, ReaderTab tab) in widget.tabs.indexed)
              StyledBox(
                tag: BoxTag.button,
                id: _tabId(index),
                semantics: BoxSemantics(
                  role: BoxRole.tab,
                  selected: index == _shown,
                  controls: _panelId(index),
                ),
                tabIndex: index == _shown ? 0 : -1,
                styles: <BoxStyle>[look.tab],
                onTap: () => _show(index),
                children: <Widget>[TextRun(tab.label)],
              ),
          ],
        ),
        for (final (int index, ReaderTab tab) in widget.tabs.indexed)
          StyledBox(
            id: _panelId(index),
            semantics: BoxSemantics(
              role: BoxRole.tabPanel,
              labelledBy: _tabId(index),
            ),
            tabIndex: 0,
            styles: <BoxStyle>[
              widget.panelStyle,
              if (index != _shown) look.tabPanelClosed,
            ],
            children: <Widget>[
              StyledBox.text(
                tab.label,
                tag: BoxTag.div,
                styles: <BoxStyle>[look.tabPanelTitle],
              ),
              ...tab.children,
            ],
          ),
      ],
    );
  }
}
