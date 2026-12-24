import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import '../site.dart';
import 'icons.dart';
import 'scope.dart';
import 'search_box.dart';

class TopBar extends StatelessWidget {
  final bool drawerOpen;
  final VoidCallback onMenu;

  /// Runs for a press on the bar itself.
  final VoidCallback onTap;

  const TopBar({
    required this.drawerOpen,
    required this.onMenu,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ReaderScope scope = ReaderScope.of(context);
    final LexiconSite site = scope.site;
    final LexiconLook look = site.look;
    return StyledBox(
      tag: BoxTag.header,
      id: ReaderIds.topBar,
      styles: <BoxStyle>[look.topBar],
      onTap: onTap,
      children: <Widget>[
        StyledBox(
          styles: <BoxStyle>[look.topBarRow],
          children: <Widget>[
            StyledBox(
              styles: <BoxStyle>[look.topBarStart],
              children: <Widget>[
                StyledBox(
                  tag: BoxTag.button,
                  id: ReaderIds.menuButton,
                  semantics: BoxSemantics(
                    label: 'Toggle sidebar',
                    expanded: drawerOpen,
                    controls: ReaderIds.sidebar,
                  ),
                  styles: look.menuButton,
                  onTap: onMenu,
                  children: const <Widget>[ReaderIcon(ArcaneIcon.panelLeft)],
                ),
                site.brand ??
                    StyledBox.text(
                      site.name,
                      tag: BoxTag.a,
                      href: site.addressOf('/'),
                      styles: <BoxStyle>[look.brand],
                    ),
              ],
            ),
            StyledBox(
              styles: <BoxStyle>[look.topBarEnd],
              children: <Widget>[
                SearchBox(
                  key: ValueKey<String>(scope.page.route),
                  id: ReaderIds.search,
                  style: look.topSearch,
                ),
                if (site.links.isNotEmpty)
                  StyledBox(
                    tag: BoxTag.nav,
                    semantics: const BoxSemantics(label: 'Site'),
                    styles: <BoxStyle>[look.topBarLinks],
                    children: siteLinks(site.links, look.topBarLink),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

List<Widget> siteLinks(List<SiteLink> links, List<BoxStyle> styles) => <Widget>[
  for (final SiteLink link in links)
    StyledBox.text(
      link.label,
      tag: BoxTag.a,
      href: link.href,
      newTab: link.newTab,
      styles: styles,
    ),
];
