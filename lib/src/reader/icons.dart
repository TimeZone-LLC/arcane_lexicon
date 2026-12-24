import 'package:arcane_ui/arcane_ui.dart';

import 'scope.dart';

/// A letter of the icon font in the color of the text around it.
class ReaderIcon extends StatelessWidget {
  final IconData icon;

  const ReaderIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) => ReaderLetter(icon().character);
}

/// A [letter] that a page names for one of its icons.
class ReaderLetter extends StatelessWidget {
  final String letter;
  final List<BoxStyle> styles;

  const ReaderLetter(
    this.letter, {
    this.styles = const <BoxStyle>[],
    super.key,
  });

  @override
  Widget build(BuildContext context) => StyledBox.text(
    letter,
    semantics: BoxSemantics.decoration,
    styles: <BoxStyle>[ReaderScope.of(context).look.icon, ...styles],
  );
}

abstract final class ReaderDrawings {
  static const List<String> chevron = <String>['m6 9 6 6 6-6'];
  static const List<String> previous = <String>['m12 19-7-7 7-7', 'M19 12H5'];
  static const List<String> next = <String>['M5 12h14', 'm12 5 7 7-7 7'];
  static const List<String> check = <String>['M20 6 9 17l-5-5'];
  static const List<String> copy = <String>[
    'M10 8h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H10a2 2 0 0 1-2-2V10a2 2 0 0 1 2-2z',
    'M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2',
  ];
}
