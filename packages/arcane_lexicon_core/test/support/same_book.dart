import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:test/test.dart';

String _place(Breadcrumb crumb) => '${crumb.label} ${crumb.route}';

String _summary(SectionSummary summary) =>
    '${summary.title} ${summary.route} ${summary.description} '
    '${summary.countLabel} ${summary.links.map((SectionLink link) => '${link.label} ${link.route} ${link.countLabel}')}';

List<String> _labels(NavTree nav) => <String>[
  for (final NavSection section in nav.sections) ..._sectionLabels(section),
  for (final LexiconPage page in nav.pages) nav.labelOf(page),
];

List<String> _sectionLabels(NavSection section) => <String>[
  '${section.route} ${section.title} ${section.icon} ${section.collapsed} '
      '${section.guideCount}',
  for (final LexiconPage page in section.pages)
    '${page.route} ${section.labelOf(page)} ${section.semanticLabelOf(page)}',
  for (final NavSection child in section.sections) ..._sectionLabels(child),
];

/// Expects that [actual] leads readers through the same site as [expected].
void expectSameNavigation(LexiconBook actual, LexiconBook expected) {
  expect(actual.nav.title, expected.nav.title);
  expect(_labels(actual.nav), _labels(expected.nav));
  expect(
    actual.sectionIndex.map(_summary),
    expected.sectionIndex.map(_summary),
  );
  expect(actual.pages, hasLength(expected.pages.length));
  for (final LexiconPage page in expected.pages) {
    final LexiconPage other = actual.page(page.route)!;
    expect(
      actual.breadcrumbs(other).map(_place),
      expected.breadcrumbs(page).map(_place),
      reason: page.route,
    );
    expect(
      <String?>[
        actual.neighbors(other).previous?.route,
        actual.neighbors(other).next?.route,
      ],
      <String?>[
        expected.neighbors(page).previous?.route,
        expected.neighbors(page).next?.route,
      ],
      reason: page.route,
    );
    for (final LexiconPage target in expected.pages) {
      expect(
        actual.resolve(other, '${target.route}#part')?.route,
        target.route,
      );
    }
    expect(other.withContent(page.content).content, page.content);
    expect(other.showsPageNav(), page.showsPageNav());
  }
}
