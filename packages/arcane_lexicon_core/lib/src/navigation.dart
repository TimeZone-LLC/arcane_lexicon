import 'model/page.dart';

/// All published pages in the order of the sidebar.
final class NavTree {
  /// Heading above [pages], or null to show them without one.
  final String? title;

  /// Pages outside of any section.
  final List<LexiconPage> pages;
  final List<NavSection> sections;

  const NavTree({
    this.title,
    this.pages = const <LexiconPage>[],
    this.sections = const <NavSection>[],
  });

  /// Sidebar text of one of [pages].
  String labelOf(LexiconPage page) => page.route == '/' ? 'Home' : page.title;

  /// Every page in reading order, a section's pages before its subsections.
  List<LexiconPage> get allPages => <LexiconPage>[
    ...pages,
    for (final NavSection section in sections) ...section.allPages,
  ];
}

final class NavSection {
  /// Path of the folder. Only a section with an [index] has a page there.
  final String route;
  final String title;

  /// A letter of the icon font.
  final String? icon;

  /// Whether the section starts closed.
  final bool collapsed;
  final List<LexiconPage> pages;
  final List<NavSection> sections;

  const NavSection({
    required this.route,
    required this.title,
    this.icon,
    this.collapsed = true,
    this.pages = const <LexiconPage>[],
    this.sections = const <NavSection>[],
  });

  List<LexiconPage> get allPages => <LexiconPage>[
    ...pages,
    for (final NavSection section in sections) ...section.allPages,
  ];

  /// The section's own page.
  LexiconPage? get index =>
      pages.where((LexiconPage page) => page.route == route).firstOrNull;

  /// Address that leads into the section: its own page, or else its first one.
  String get entry => index == null ? allPages.first.route : route;

  /// Pages in the section and below, not counting index pages of sections.
  int get guideCount => sections.fold(
    pages.length - (index == null ? 0 : 1),
    (int count, NavSection section) => count + section.guideCount,
  );

  /// Whether the section is open while [currentRoute] is shown.
  bool isOpenFor(String currentRoute) =>
      !collapsed || currentRoute == route || currentRoute.startsWith('$route/');

  /// Sidebar text of one of [pages].
  String labelOf(LexiconPage page, {String indexLabel = 'Overview'}) =>
      page.route == route ? indexLabel : page.title;

  /// Name for assistive technology where [labelOf] repeats across sections.
  String? semanticLabelOf(LexiconPage page, {String indexLabel = 'Overview'}) =>
      page.route == route ? '$title ${indexLabel.toLowerCase()}' : null;
}

final class Breadcrumb {
  final String label;

  /// Null for the current page.
  final String? route;

  const Breadcrumb({required this.label, this.route});
}

/// One section as `<SectionIndex />` lists it.
final class SectionSummary {
  final String title;
  final String route;
  final String? description;
  final int count;
  final List<SectionLink> links;

  const SectionSummary({
    required this.title,
    required this.route,
    required this.count,
    required this.links,
    this.description,
  });

  String get countLabel => _guides(count);
}

final class SectionLink {
  final String label;
  final String route;

  /// Number of pages behind a link to a subsection.
  final int? count;

  const SectionLink({required this.label, required this.route, this.count});

  String? get countLabel => count == null ? null : _guides(count!);
}

String _guides(int count) => count == 1 ? '1 guide' : '$count guides';

/// Guides listed directly when a section consists of a single subsection.
const int _groupPreview = 4;

SectionSummary summarizeSection(NavSection section) => SectionSummary(
  title: section.title,
  route: section.entry,
  description: section.index?.description,
  count: section.guideCount,
  links: _linksOf(section),
);

List<SectionLink> _linksOf(NavSection section) {
  final List<LexiconPage> pages = _guidesOf(section);
  if (pages.isEmpty && section.sections.length == 1) {
    final NavSection group = section.sections.single;
    final List<LexiconPage> guides = _guidesOf(group);
    if (guides.isNotEmpty) {
      return <SectionLink>[
        for (final LexiconPage page in guides.take(_groupPreview))
          SectionLink(label: page.title, route: page.route),
        if (group.guideCount > _groupPreview)
          SectionLink(
            label: 'All ${group.guideCount} ${group.title} guides',
            route: group.entry,
          ),
      ];
    }
  }
  return <SectionLink>[
    for (final LexiconPage page in pages)
      SectionLink(label: page.title, route: page.route),
    for (final NavSection nested in section.sections)
      SectionLink(
        label: nested.title,
        route: nested.entry,
        count: nested.guideCount,
      ),
  ];
}

List<LexiconPage> _guidesOf(NavSection section) => section.pages
    .where((LexiconPage page) => page.route != section.route)
    .toList();
