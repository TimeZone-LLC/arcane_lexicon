import 'dart:async';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'icons.dart';
import 'scope.dart';
import 'tooltip.dart';

/// Code in the colors of its language, with a button that copies it.
class CodeView extends StatelessWidget {
  final CodeBlock block;

  /// Changes to the look of its frame and of the box inside it.
  final List<BoxStyle> frame, box;

  const CodeView(
    this.block, {
    this.frame = const <BoxStyle>[],
    this.box = const <BoxStyle>[],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = ReaderScope.of(context).look;
    // The line that the closing fence ends belongs to the code.
    final String code = '${block.code}\n';
    return StyledBox(
      styles: <BoxStyle>[look.codeFrame, ...frame],
      children: <Widget>[
        StyledBox(
          tag: BoxTag.pre,
          styles: <BoxStyle>[look.codeBlock, ...box],
          children: <Widget>[
            StyledBox(
              tag: BoxTag.code,
              styles: <BoxStyle>[look.codeText],
              children: _spans(look),
            ),
          ],
        ),
        StyledBox(
          styles: <BoxStyle>[look.codeActions],
          children: <Widget>[_CopyButton(code)],
        ),
      ],
    );
  }

  /// One box per run of code in the same look.
  List<Widget> _spans(LexiconLook look) {
    final List<(BoxStyle?, StringBuffer)> runs = <(BoxStyle?, StringBuffer)>[];
    for (final CodeSpan span in <CodeSpan>[
      ...block.spans,
      const CodeSpan('\n'),
    ]) {
      final BoxStyle? style = span.kinds.reversed
          .map(look.codeToken)
          .nonNulls
          .firstOrNull;
      if (runs.isEmpty || runs.last.$1 != style) {
        runs.add((style, StringBuffer()));
      }
      runs.last.$2.write(span.text);
    }
    return <Widget>[
      for (final (BoxStyle? style, StringBuffer text) in runs)
        style == null
            ? TextRun('$text')
            : StyledBox.text('$text', styles: <BoxStyle>[style]),
    ];
  }
}

class _CopyButton extends StatefulWidget {
  final String code;

  const _CopyButton(this.code);

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  static const Duration _confirmation = Duration(seconds: 2);

  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    final bool copied = await PageWindow.of(context).copy(widget.code);
    if (!copied || !mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(_confirmation, () => setState(() => _copied = false));
  }

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = ReaderScope.of(context).look;
    return ReaderTip(
      'Copy code',
      child: StyledBox(
        tag: BoxTag.button,
        semantics: BoxSemantics(
          label: _copied ? 'Copied' : 'Copy code',
          live: BoxLive.polite,
        ),
        styles: <BoxStyle>[look.iconButton, if (_copied) look.copied],
        onTap: _copy,
        children: <Widget>[
          StyledDrawing(
            _copied ? ReaderDrawings.check : ReaderDrawings.copy,
            styles: <BoxStyle>[look.drawing],
          ),
        ],
      ),
    );
  }
}
