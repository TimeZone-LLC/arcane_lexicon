import 'package:arcane_jaspr/arcane_jaspr.dart';
import 'package:arcane_jaspr/web.dart' as dom;
import 'package:jaspr_content/jaspr_content.dart';

import '../config/site_config.dart';
import '../navigation/nav_builder.dart';
import '../navigation/nav_item.dart';
import '../navigation/nav_section.dart';

/// `<SectionIndex />`: one block per top-level section with the section's
/// description, its page count and links to its pages, all read from the
/// content tree so the home page never goes stale.
class KBSectionIndexComponent extends CustomComponentBase {
  final SiteConfig config;
  final NavManifest manifest;

  const KBSectionIndexComponent({required this.config, required this.manifest});

  @override
  Pattern get pattern => RegExp(r'^SectionIndex$');

  @override
  Widget apply(String name, Map<String, String> attributes, Widget? child) {
    return dom.ul(classes: 'kb-section-index', <Widget>[
      for (NavSection section in manifest.visibleSections) _section(section),
    ]);
  }

  Widget _section(NavSection section) {
    NavItem? index = _indexPage(section);
    int count = _guideCount(section);
    return dom.li(classes: 'kb-section-index-item', <Widget>[
      dom.h3(classes: 'kb-section-index-title', <Widget>[
        dom.a(href: config.fullPath(section.path), <Widget>[
          Widget.text(section.title),
        ]),
      ]),
      dom.p(classes: 'kb-section-index-count', <Widget>[
        Widget.text(_guides(count)),
      ]),
      if (index?.description != null)
        dom.p(classes: 'kb-section-index-description', <Widget>[
          Widget.text(index!.description!),
        ]),
      dom.ul(classes: 'kb-section-index-pages', <Widget>[
        ..._pageLinks(section),
      ]),
    ]);
  }

  /// Most guides a section block lists when its pages sit in one group.
  static const int _groupPreview = 4;

  List<Widget> _pageLinks(NavSection section) {
    List<NavItem> pages = section.visibleItems
        .where((NavItem item) => item.path != section.path)
        .toList();
    List<NavSection> groups = section.visibleSections;

    // A section whose guides all sit in one group lists that group's first
    // guides, then one link to the rest, instead of a bare group row that
    // repeats the section's count.
    if (pages.isEmpty && groups.length == 1) {
      NavSection group = groups.first;
      List<NavItem> guides = group.visibleItems
          .where((NavItem item) => item.path != group.path)
          .toList();
      int total = _guideCount(group);
      if (guides.isNotEmpty) {
        return <Widget>[
          for (NavItem item in guides.take(_groupPreview)) _pageLink(item),
          if (total > _groupPreview)
            dom.li(<Widget>[
              dom.a(
                classes: 'kb-section-index-all',
                href: config.fullPath(group.path),
                <Widget>[Widget.text('All $total ${group.title} guides')],
              ),
            ]),
        ];
      }
    }

    return <Widget>[
      for (NavItem item in pages) _pageLink(item),
      for (NavSection nested in groups)
        dom.li(<Widget>[
          dom.a(href: config.fullPath(nested.path), <Widget>[
            Widget.text(nested.title),
          ]),
          dom.span(classes: 'kb-section-index-meta', <Widget>[
            Widget.text(_guides(_guideCount(nested))),
          ]),
        ]),
    ];
  }

  Widget _pageLink(NavItem item) => dom.li(<Widget>[
    dom.a(href: config.fullPath(item.path), <Widget>[Widget.text(item.title)]),
  ]);

  NavItem? _indexPage(NavSection section) {
    for (NavItem item in section.visibleItems) {
      if (item.path == section.path) return item;
    }
    return null;
  }

  /// Published pages in [section] and below, not counting section index
  /// pages.
  int _guideCount(NavSection section) {
    int count = section.visibleItems
        .where((NavItem item) => item.path != section.path)
        .length;
    for (NavSection nested in section.visibleSections) {
      count += _guideCount(nested);
    }
    return count;
  }

  String _guides(int count) => count == 1 ? '1 guide' : '$count guides';
}
