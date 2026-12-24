import 'dart:async';
import 'dart:math' as math;

import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'scope.dart';

/// Shows a short text above [child] while the pointer or the focus is on it.
class ReaderTip extends StatefulWidget {
  final String text;

  /// The id of the box with [text], for a [child] that it describes.
  final String? id;
  final Widget child;

  const ReaderTip(this.text, {required this.child, this.id, super.key});

  @override
  State<ReaderTip> createState() => _ReaderTipState();
}

class _ReaderTipState extends State<ReaderTip> {
  static int _count = 0;

  /// The space that it keeps to the edges of the window.
  static const double _air = 8;

  /// The time that it takes to fade.
  static const Duration _fade = Duration(milliseconds: 160);

  late final String _id = widget.id ?? 'tooltip-${_count++}';
  bool _hovered = false, _focused = false;

  /// Whether the box is on the page, and whether it is in sight.
  bool _placed = false, _shown = false;
  double _shiftX = 0, _shiftY = 0;
  Timer? _removal;

  @override
  void dispose() {
    _removal?.cancel();
    super.dispose();
  }

  void _show() {
    _removal?.cancel();
    if (_shown) return;
    setState(() {
      _placed = true;
      _shiftX = 0;
      _shiftY = 0;
    });
    final PageWindow window = PageWindow.of(context);
    window.afterBuild(() {
      if (!mounted || !_placed || !(_hovered || _focused)) return;
      final BoxArea? area = window.areaOf(_id);
      setState(() {
        _shown = true;
        if (area == null) return;
        final PageScroll view = window.scroll;
        _shiftX = _into(area.left, area.right, view.width);
        _shiftY = _into(area.top, area.bottom, view.height);
      });
    });
  }

  static double _into(double start, double end, double size) =>
      math.max(_air - start, math.min(0, size - _air - end)).roundToDouble();

  void _hide() {
    if (!_placed) return;
    setState(() => _shown = false);
    _removal?.cancel();
    _removal = Timer(_fade, () => setState(() => _placed = false));
  }

  void _onHover(bool hovered) {
    _hovered = hovered;
    if (hovered) {
      _show();
    } else if (!_focused) {
      _hide();
    }
  }

  void _onFocus(bool focused) {
    _focused = focused;
    focused ? _show() : _hide();
  }

  bool _onKey(KeyPress press) {
    if (press.key == BoxKey.escape) _hide();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = ReaderScope.of(context).look;
    return StyledBox(
      tag: BoxTag.span,
      styles: <BoxStyle>[look.tooltipAnchor],
      onHover: _onHover,
      onFocus: _onFocus,
      onKey: _onKey,
      children: <Widget>[
        widget.child,
        if (_placed)
          StyledBox(
            id: _id,
            semantics: const BoxSemantics(role: BoxRole.tooltip),
            styles: <BoxStyle>[
              look.tooltip,
              if (_shown) look.tooltipShown,
              if (_shiftX != 0 || _shiftY != 0)
                BoxStyle(
                  shift: Shift(x: Length.px(_shiftX), y: Length.px(_shiftY)),
                ),
            ],
            children: <Widget>[
              TextRun(widget.text),
              StyledBox(styles: <BoxStyle>[look.tooltipArrow]),
            ],
          ),
      ],
    );
  }
}
