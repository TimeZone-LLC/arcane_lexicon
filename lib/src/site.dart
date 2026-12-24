import 'package:arcane_ui/arcane_ui.dart';

import 'look.dart';

/// A link in the top bar or the footer.
final class SiteLink {
  final String label;
  final String href;
  final bool newTab;

  const SiteLink(this.label, this.href, {this.newTab = false});
}

/// What a documentation site shows around its pages.
final class LexiconSite {
  final String name;
  final LexiconLook look;

  /// The link to the home page in the top bar. Null shows [name].
  final Widget? brand;
  final List<SiteLink> links;

  /// Null leaves out the text at the start of the footer.
  final String? footerText;
  final String? copyright;

  /// The folder that the site is served from, such as `/docs`.
  final String basePath;

  /// Shows links to the previous and next page unless a page says otherwise.
  final bool pageNav;

  /// Shows the icons of pages and sections in the sidebar.
  final bool sidebarIcons;

  /// Widgets that a page can show above its text. It names one of them as
  /// `component` in its frontmatter.
  final Map<String, Widget> demos;

  const LexiconSite({
    required this.name,
    required this.look,
    this.brand,
    this.links = const <SiteLink>[],
    this.footerText,
    this.copyright,
    this.basePath = '',
    this.pageNav = true,
    this.sidebarIcons = true,
    this.demos = const <String, Widget>{},
  });

  /// The address of a page, with [anchor] as the id of a place on it.
  String addressOf(String route, [String? anchor]) {
    final String path = route == '/' && basePath.isNotEmpty
        ? basePath
        : '$basePath$route';
    return anchor == null ? path : '$path#${Uri.encodeComponent(anchor)}';
  }

  /// The route of the page at [address], or null outside of [basePath].
  String? routeOf(Uri address) {
    String path;
    try {
      path = Uri.decodeComponent(address.path);
    } on FormatException {
      return null;
    }
    if (basePath.isNotEmpty) {
      if (path != basePath && !path.startsWith('$basePath/')) return null;
      path = path.substring(basePath.length);
    }
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return path.isEmpty ? '/' : path;
  }
}
