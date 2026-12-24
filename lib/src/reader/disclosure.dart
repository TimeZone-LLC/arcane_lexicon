import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'icons.dart';
import 'scope.dart';

/// A title that folds away what is below it, also without scripts.
class ReaderFold extends StatefulWidget {
  final String title;
  final bool startsOpen;
  final List<BoxStyle> styles;
  final List<BoxStyle> titleStyles;
  final List<Widget> children;

  const ReaderFold({
    required this.title,
    required this.startsOpen,
    required this.titleStyles,
    required this.children,
    this.styles = const <BoxStyle>[],
    super.key,
  });

  @override
  State<ReaderFold> createState() => _ReaderFoldState();
}

class _ReaderFoldState extends State<ReaderFold> {
  late bool _open = widget.startsOpen;

  void _onToggle(bool open) {
    if (open != _open) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = ReaderScope.of(context).look;
    return StyledBox(
      tag: BoxTag.details,
      styles: widget.styles,
      open: _open,
      onToggle: _onToggle,
      children: <Widget>[
        StyledBox(
          tag: BoxTag.summary,
          styles: widget.titleStyles,
          children: <Widget>[
            StyledBox.text(widget.title),
            StyledBox(
              tag: BoxTag.span,
              styles: <BoxStyle>[look.chevron, if (_open) look.chevronOpen],
              children: <Widget>[
                StyledDrawing(
                  ReaderDrawings.chevron,
                  styles: <BoxStyle>[look.drawing],
                ),
              ],
            ),
          ],
        ),
        ...widget.children,
      ],
    );
  }
}
