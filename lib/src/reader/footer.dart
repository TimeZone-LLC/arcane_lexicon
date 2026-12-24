import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import '../site.dart';
import 'scope.dart';
import 'top_bar.dart';

class PageFooter extends StatelessWidget {
  const PageFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final LexiconSite site = ReaderScope.of(context).site;
    final LexiconLook look = site.look;
    return StyledBox(
      tag: BoxTag.footer,
      styles: <BoxStyle>[look.footer],
      children: <Widget>[
        StyledBox(
          styles: <BoxStyle>[look.footerRow],
          children: <Widget>[
            if (site.footerText case final String text)
              StyledBox.text(
                text,
                tag: BoxTag.p,
                styles: <BoxStyle>[look.footerText],
              ),
            if (site.links.isNotEmpty)
              StyledBox(
                tag: BoxTag.nav,
                semantics: const BoxSemantics(label: 'Footer'),
                styles: <BoxStyle>[look.footerLinks],
                children: siteLinks(site.links, look.footerLink),
              ),
            if (site.copyright case final String copyright)
              StyledBox.text(
                copyright,
                tag: BoxTag.p,
                styles: <BoxStyle>[look.copyright],
              ),
          ],
        ),
      ],
    );
  }
}
