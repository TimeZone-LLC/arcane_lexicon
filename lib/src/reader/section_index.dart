import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'scope.dart';

/// The sections of the site with their first pages, as `<SectionIndex />`
/// asks for them.
class SectionIndex extends StatelessWidget {
  const SectionIndex({super.key});

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconLook look = scope.look;
    return StyledBox(
      tag: BoxTag.ul,
      styles: <BoxStyle>[look.sectionIndex],
      children: <Widget>[
        for (final SectionSummary section in scope.book.sectionIndex)
          StyledBox(
            tag: BoxTag.li,
            styles: <BoxStyle>[look.sectionCard],
            children: <Widget>[
              StyledBox(
                tag: BoxTag.h3,
                styles: <BoxStyle>[look.sectionCardTitle],
                children: <Widget>[
                  StyledBox.text(
                    section.title,
                    tag: BoxTag.a,
                    href: scope.site.addressOf(section.route),
                    styles: <BoxStyle>[look.sectionCardTitleLink],
                  ),
                ],
              ),
              StyledBox.text(
                section.countLabel,
                tag: BoxTag.p,
                styles: <BoxStyle>[look.sectionCardCount],
              ),
              if (section.description case final String description)
                StyledBox.text(
                  description,
                  tag: BoxTag.p,
                  styles: <BoxStyle>[look.sectionCardText],
                ),
              StyledBox(
                tag: BoxTag.ul,
                styles: <BoxStyle>[look.sectionCardLinks],
                children: <Widget>[
                  for (final SectionLink link in section.links)
                    StyledBox(
                      tag: BoxTag.li,
                      children: <Widget>[
                        StyledBox.text(
                          link.label,
                          tag: BoxTag.a,
                          href: scope.site.addressOf(link.route),
                          styles: <BoxStyle>[look.sectionCardLink],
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
