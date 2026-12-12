import 'package:arcane_jaspr/arcane_jaspr.dart';
import 'package:arcane_jaspr/web.dart' as dom;
import 'package:arcane_lexicon/src/components/kb_tags.dart';
import 'package:arcane_lexicon/src/config/site_config.dart';
import 'package:arcane_lexicon/src/icons/kb_icon.dart';
import 'package:arcane_lexicon/src/layout/kb_page_nav.dart';
import 'package:arcane_lexicon/src/layout/kb_rating.dart';
import 'package:arcane_lexicon/src/navigation/nav_builder.dart';
import 'package:arcane_lexicon/src/navigation/nav_item.dart';
import 'package:arcane_lexicon/src/navigation/nav_section.dart';
import 'package:jaspr_content/jaspr_content.dart';

class KnowledgeBaseRenderData {
  final SiteConfig config;
  final NavManifest manifest;
  final List<KBStylesheetOption> stylesheetOptions;
  final String activeStylesheetId;
  final String activePaletteId;
  final String currentPath;
  final String? title;
  final String? description;
  final TableOfContents? toc;

  /// Whether the page body opens with its own `<h1>`. The frontmatter title
  /// and description are then left to the document head.
  final bool contentTitle;
  final List<String> tags;
  final int? readingTime;
  final String? author;
  final String? date;
  final String? lastModified;
  final bool landing;
  final bool showNavigationBar;
  final bool useTopPosition;
  final bool showSidebarControls;
  final String sidebarTopOffset;
  final bool showPageNav;
  final Widget? demoWidget;
  final Widget content;

  const KnowledgeBaseRenderData({
    required this.config,
    required this.manifest,
    required this.stylesheetOptions,
    required this.activeStylesheetId,
    required this.activePaletteId,
    required this.currentPath,
    required this.title,
    required this.description,
    required this.toc,
    this.contentTitle = false,
    required this.tags,
    required this.readingTime,
    required this.author,
    required this.date,
    required this.lastModified,
    required this.landing,
    required this.showNavigationBar,
    required this.useTopPosition,
    required this.showSidebarControls,
    required this.sidebarTopOffset,
    required this.showPageNav,
    required this.demoWidget,
    required this.content,
  });
}

abstract class KnowledgeBaseRenderers {
  const KnowledgeBaseRenderers();

  String get id;

  String get prefix;

  Widget shell(KnowledgeBaseRenderData data);

  Widget topBar(
    KnowledgeBaseRenderData data, {
    required bool bottom,
    required bool showBranding,
    bool autoHide = false,
  });

  Widget sidebar(
    KnowledgeBaseRenderData data, {
    required bool showBranding,
    required bool showSearch,
    required bool showThemeToggle,
  });

  Widget mainArea(KnowledgeBaseRenderData data, Widget contentArea);

  Widget contentArea(
    KnowledgeBaseRenderData data, {
    required Widget mainContent,
    required Widget? toc,
  });

  Widget articlePanel(KnowledgeBaseRenderData data);

  Widget breadcrumbs(KnowledgeBaseRenderData data);

  Widget metadata(KnowledgeBaseRenderData data, {bool afterContent = false});

  Widget tableOfContents(KnowledgeBaseRenderData data);

  Widget demo(KnowledgeBaseRenderData data, Widget demoWidget);

  Widget missingDemo(KnowledgeBaseRenderData data, String componentType);
}

class DefaultKnowledgeBaseRenderers extends KnowledgeBaseRenderers {
  @override
  final String id;

  @override
  final String prefix;

  const DefaultKnowledgeBaseRenderers({
    this.id = 'default',
    this.prefix = 'default',
  });

  String get slotClass => '$prefix-kb-slot';

  String get shellClass => 'kb-page-shell $prefix-kb-page-shell';

  String get scaffoldClass => 'kb-scaffold $prefix-kb-scaffold';

  String get topBarClass => 'kb-topbar $prefix-kb-topbar';

  String get sidebarClass => 'kb-sidebar $prefix-kb-sidebar';

  String get contentAreaClass => 'kb-content-area $prefix-kb-content-area';

  String get articlePanelClass => 'kb-article-panel $prefix-kb-article-panel';

  /// Target of the skip link; unique per style slot.
  String get mainId => 'kb-main-$prefix';

  @override
  Widget shell(KnowledgeBaseRenderData data) {
    bool topbarShowsBranding = showTopBarBranding(data);
    bool sidebarShowsBranding = !topbarShowsBranding;
    return dom.div(classes: shellClass, <Widget>[
      dom.a(
        href: '${data.config.fullPath(data.currentPath)}#$mainId',
        classes: 'kb-skip-link',
        attributes: const <String, String>{'data-kb-hard-nav': 'true'},
        <Widget>[const Text('Skip to content')],
      ),
      dom.div(classes: scaffoldClass, <Widget>[
        if (data.showNavigationBar && data.useTopPosition)
          topBar(data, bottom: false, showBranding: topbarShowsBranding),
        dom.div(classes: 'kb-layout-body $prefix-kb-layout-body', <Widget>[
          sidebar(
            data,
            showBranding: sidebarShowsBranding,
            showSearch: data.config.searchEnabled,
            showThemeToggle:
                data.showSidebarControls && data.config.themeToggleEnabled,
          ),
          const dom.div(
            classes: 'kb-sidebar-backdrop',
            attributes: <String, String>{'aria-hidden': 'true'},
            <Widget>[],
          ),
          mainArea(
            data,
            contentArea(
              data,
              mainContent: articlePanel(data),
              toc: data.config.tocEnabled && hasTableOfContents(data)
                  ? tableOfContents(data)
                  : null,
            ),
          ),
        ]),
        if (data.showNavigationBar && !data.useTopPosition)
          topBar(data, bottom: true, showBranding: false),
      ]),
    ]);
  }

  bool showTopBarBranding(KnowledgeBaseRenderData data) =>
      data.showNavigationBar && data.useTopPosition;

  @override
  Widget topBar(
    KnowledgeBaseRenderData data, {
    required bool bottom,
    required bool showBranding,
    bool autoHide = false,
  }) {
    String positionClass = bottom ? ' kb-topbar-bottom' : '';
    bool showStylesheetSwitcher =
        data.config.stylesheetSwitcherEnabled &&
        data.stylesheetOptions.length > 1;
    bool showPaletteSwitcher =
        data.config.paletteSwitcherEnabled && activePalettes(data).length > 1;
    return dom.header(
      classes: '$topBarClass$positionClass',
      attributes: autoHide
          ? const <String, String>{'data-kb-autohide': 'true'}
          : null,
      <Widget>[
        dom.div(classes: 'kb-topbar-inner $prefix-kb-topbar-inner', <Widget>[
          dom.div(classes: 'kb-topbar-left $prefix-kb-topbar-left', <Widget>[
            dom.button(
              classes: 'kb-hamburger $prefix-kb-hamburger',
              attributes: const <String, String>{
                'type': 'button',
                'aria-label': 'Toggle sidebar',
                'aria-expanded': 'false',
                'data-kb-sidebar-toggle': 'true',
              },
              <Widget>[ArcaneIcon.panelLeft(size: IconSize.sm)],
            ),
            if (showBranding) brandLink(data, topBar: true),
          ]),
          dom.div(classes: 'kb-topbar-right $prefix-kb-topbar-right', <Widget>[
            if (data.config.searchEnabled) searchBox(),
            if (data.config.headerLinks.isNotEmpty) headerNav(data),
            if (showStylesheetSwitcher || showPaletteSwitcher)
              dom.div(
                classes: 'kb-style-switcher $prefix-kb-style-switcher',
                <Widget>[
                  if (showStylesheetSwitcher) stylesheetSelect(data),
                  if (showPaletteSwitcher) paletteSelect(data),
                ],
              ),
            if (data.config.themeToggleEnabled) themeToggle(),
            if (data.config.githubUrl != null)
              githubLink(data.config.githubUrl!),
          ]),
        ]),
      ],
    );
  }

  Widget brandLink(KnowledgeBaseRenderData data, {required bool topBar}) {
    String rootClass = topBar
        ? 'kb-topbar-brand $prefix-kb-topbar-brand'
        : 'sidebar-brand-link $prefix-kb-sidebar-brand-link';
    return dom.a(href: data.config.fullPath('/'), classes: rootClass, <Widget>[
      if (data.config.logo != null)
        dom.img(
          classes: topBar
              ? 'kb-topbar-logo $prefix-kb-topbar-logo'
              : 'sidebar-brand-logo $prefix-kb-sidebar-brand-logo',
          src: resolveLogoPath(data.config, data.config.logo!),
          alt: '',
        )
      else
        dom.span(
          classes: topBar
              ? 'kb-topbar-brand-icon $prefix-kb-topbar-brand-icon'
              : 'sidebar-brand-icon $prefix-kb-sidebar-brand-icon',
          <Widget>[
            topBar
                ? Widget.text(brandInitial(data.config.name))
                : ArcaneIcon.book(size: IconSize.sm),
          ],
        ),
      dom.span(
        classes: topBar
            ? 'kb-topbar-brand-label $prefix-kb-topbar-brand-label'
            : 'sidebar-brand-title $prefix-kb-sidebar-brand-title',
        <Widget>[Widget.text(data.config.name)],
      ),
    ]);
  }

  /// Site links from [SiteConfig.headerLinks]. Hidden on narrow screens,
  /// where the footer repeats them.
  Widget headerNav(KnowledgeBaseRenderData data) => dom.nav(
    classes: 'kb-topbar-nav $prefix-kb-topbar-nav',
    attributes: const <String, String>{'aria-label': 'Site'},
    <Widget>[
      for (NavLink link in data.config.headerLinks)
        navLink(data, link, classes: 'kb-topbar-link $prefix-kb-topbar-link'),
    ],
  );

  Widget navLink(
    KnowledgeBaseRenderData data,
    NavLink link, {
    required String classes,
  }) {
    bool active = !link.external && isSidebarActive(data, link.href);
    return dom.a(
      href: link.external ? link.href : data.config.fullPath(link.href),
      classes: '$classes${active ? ' active' : ''}',
      attributes: <String, String>{
        if (link.external) 'target': '_blank',
        if (link.external) 'rel': 'noopener noreferrer',
        if (active) 'aria-current': 'page',
      },
      <Widget>[Widget.text(link.label)],
    );
  }

  String brandInitial(String name) {
    List<String> tokens = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String token) => token.isNotEmpty)
        .toList(growable: false);
    String source = tokens.isEmpty ? name : tokens.last;
    if (source.isEmpty) {
      return 'A';
    }
    return source.substring(0, 1).toUpperCase();
  }

  Widget githubLink(String githubUrl) => dom.a(
    href: githubUrl,
    classes: 'kb-topbar-github $prefix-kb-topbar-github',
    attributes: const <String, String>{
      'target': '_blank',
      'rel': 'noopener noreferrer',
      'aria-label': 'GitHub',
    },
    <Widget>[ArcaneIcon.github(size: IconSize.sm)],
  );

  Widget searchBox() => dom.div(
    classes: 'kb-search $prefix-kb-search',
    attributes: const <String, String>{'data-kb-search': 'true'},
    <Widget>[
      dom.div(
        classes: 'kb-search-input-wrap $prefix-kb-search-input-wrap',
        <Widget>[
          Widget.element(
            tag: 'input',
            classes: 'kb-search-input $prefix-kb-search-input',
            attributes: const <String, String>{
              'type': 'text',
              'placeholder': 'Search docs...',
              'autocomplete': 'off',
              'aria-label': 'Search documentation',
              'aria-autocomplete': 'list',
              'aria-expanded': 'false',
              'role': 'combobox',
              'data-kb-search-input': 'true',
            },
          ),
          dom.div(classes: 'kb-search-icon $prefix-kb-search-icon', <Widget>[
            ArcaneIcon.search(size: IconSize.sm),
          ]),
        ],
      ),
      dom.div(
        classes: 'search-results $prefix-kb-search-results',
        attributes: const <String, String>{
          'data-kb-search-results': 'true',
          'role': 'listbox',
          'aria-label': 'Search results',
          'hidden': '',
        },
        <Widget>[],
      ),
    ],
  );

  Widget stylesheetSelect(KnowledgeBaseRenderData data) => Widget.element(
    tag: 'select',
    classes: 'kb-stylesheet-select $prefix-kb-stylesheet-select',
    attributes: const <String, String>{
      'aria-label': 'Select stylesheet',
      'data-kb-stylesheet-select': 'true',
    },
    children: <Widget>[
      for (KBStylesheetOption option in data.stylesheetOptions)
        Widget.element(
          tag: 'option',
          attributes: <String, String>{
            'value': option.id,
            if (option.id == data.activeStylesheetId) 'selected': 'selected',
          },
          children: <Widget>[Widget.text(option.label)],
        ),
    ],
  );

  Widget paletteSelect(KnowledgeBaseRenderData data) {
    List<KBPaletteOption> palettes = activePalettes(data);
    return Widget.element(
      tag: 'select',
      classes: 'kb-palette-select $prefix-kb-palette-select',
      attributes: const <String, String>{
        'aria-label': 'Select palette',
        'data-kb-palette-select': 'true',
      },
      children: <Widget>[
        for (KBPaletteOption palette in palettes)
          Widget.element(
            tag: 'option',
            attributes: <String, String>{
              'value': palette.id,
              if (palette.id == data.activePaletteId) 'selected': 'selected',
            },
            children: <Widget>[Widget.text(palette.label)],
          ),
      ],
    );
  }

  Widget themeToggle() => dom.button(
    classes: 'kb-theme-toggle $prefix-kb-theme-toggle',
    attributes: const <String, String>{
      'type': 'button',
      'aria-label': 'Toggle theme',
      'data-kb-theme-toggle': 'true',
    },
    <Widget>[
      dom.span(
        classes: 'theme-icon-light $prefix-kb-theme-icon-light',
        <Widget>[ArcaneIcon.sun(size: IconSize.sm)],
      ),
      dom.span(classes: 'theme-icon-dark $prefix-kb-theme-icon-dark', <Widget>[
        ArcaneIcon.moon(size: IconSize.sm),
      ]),
    ],
  );

  @override
  Widget sidebar(
    KnowledgeBaseRenderData data, {
    required bool showBranding,
    required bool showSearch,
    required bool showThemeToggle,
  }) {
    bool showStylesheetSwitcher =
        data.showSidebarControls &&
        data.config.stylesheetSwitcherEnabled &&
        data.stylesheetOptions.length > 1;
    bool showPaletteSwitcher =
        data.showSidebarControls &&
        data.config.paletteSwitcherEnabled &&
        activePalettes(data).length > 1;
    bool showHeader =
        showBranding ||
        showSearch ||
        showThemeToggle ||
        showStylesheetSwitcher ||
        showPaletteSwitcher;
    bool mobileSearchOnly = showSearch && !data.showSidebarControls;
    bool mobileHeaderOnly =
        mobileSearchOnly &&
        !showBranding &&
        !showThemeToggle &&
        !showStylesheetSwitcher &&
        !showPaletteSwitcher;
    return dom.aside(
      classes:
          '$sidebarClass${mobileSearchOnly ? ' kb-sidebar-search-mobile-only' : ''}',
      styles: dom.Styles(
        raw: <String, String>{
          '--kb-sidebar-width': data.config.sidebarWidth,
          '--kb-sidebar-rail-top': data.sidebarTopOffset,
        },
      ),
      <Widget>[
        dom.div(classes: 'kb-sidebar-panel $prefix-kb-sidebar-panel', <Widget>[
          if (showHeader)
            sidebarHeader(
              data,
              showBranding: showBranding,
              showSearch: showSearch,
              showThemeToggle: showThemeToggle,
              showStylesheetSwitcher: showStylesheetSwitcher,
              showPaletteSwitcher: showPaletteSwitcher,
              mobileOnly: mobileHeaderOnly,
            ),
          if (showHeader)
            dom.div(
              classes:
                  'kb-section-divider${mobileHeaderOnly ? ' kb-sidebar-divider-mobile-only' : ''}',
              <Widget>[],
            ),
          if (!data.showSidebarControls &&
              ((data.config.stylesheetSwitcherEnabled &&
                      data.stylesheetOptions.length > 1) ||
                  (data.config.paletteSwitcherEnabled &&
                      activePalettes(data).length > 1)))
            dom.div(classes: 'kb-mobile-style-controls', <Widget>[
              dom.div(classes: 'kb-style-switcher', <Widget>[
                if (data.config.stylesheetSwitcherEnabled &&
                    data.stylesheetOptions.length > 1)
                  stylesheetSelect(data),
                if (data.config.paletteSwitcherEnabled &&
                    activePalettes(data).length > 1)
                  paletteSelect(data),
              ]),
            ]),
          dom.nav(
            classes: 'sidebar-nav $prefix-kb-sidebar-nav',
            attributes: const <String, String>{'aria-label': 'Documentation'},
            <Widget>[
              if (data.manifest.visibleItems.isNotEmpty)
                fixedSection(
                  data,
                  data.config.rootNavTitle,
                  KBIcon.build('file-text', classes: 'sidebar-icon'),
                  <Widget>[
                    for (NavItem item in data.manifest.visibleItems)
                      navItem(
                        data,
                        item,
                        label: item.path == data.config.homeRoute
                            ? 'Home'
                            : null,
                      ),
                  ],
                ),
              for (NavSection section in data.manifest.visibleSections)
                collapsibleSection(data, section, depth: 0),
            ],
          ),
          if (data.config.sidebarFooter != null) sidebarFooter(data),
        ]),
      ],
    );
  }

  Widget sidebarHeader(
    KnowledgeBaseRenderData data, {
    required bool showBranding,
    required bool showSearch,
    required bool showThemeToggle,
    required bool showStylesheetSwitcher,
    required bool showPaletteSwitcher,
    bool mobileOnly = false,
  }) {
    bool hasControls =
        showSearch ||
        showThemeToggle ||
        showStylesheetSwitcher ||
        showPaletteSwitcher;
    return dom.div(
      classes:
          'sidebar-header $prefix-kb-sidebar-header${mobileOnly ? ' kb-sidebar-header-mobile-only' : ''}',
      <Widget>[
        if (showBranding)
          dom.div(classes: 'sidebar-brand $prefix-kb-sidebar-brand', <Widget>[
            brandLink(data, topBar: false),
            if (data.config.description != null)
              dom.div(
                classes:
                    'sidebar-brand-subtitle $prefix-kb-sidebar-brand-subtitle',
                <Widget>[Widget.text(data.config.description!)],
              ),
          ]),
        if (hasControls)
          dom.div(
            classes: 'sidebar-controls $prefix-kb-sidebar-controls',
            <Widget>[
              if (showSearch) searchBox(),
              if (showStylesheetSwitcher || showPaletteSwitcher)
                dom.div(
                  classes: 'kb-style-switcher $prefix-kb-style-switcher',
                  <Widget>[
                    if (showStylesheetSwitcher) stylesheetSelect(data),
                    if (showPaletteSwitcher) paletteSelect(data),
                  ],
                ),
              if (showThemeToggle) themeToggle(),
            ],
          ),
      ],
    );
  }

  /// Top-level pages. A null [title] renders them flush, without a heading.
  Widget fixedSection(
    KnowledgeBaseRenderData data,
    String? title,
    Widget icon,
    List<Widget> items,
  ) => dom.div(
    classes:
        'sidebar-section $prefix-kb-sidebar-section${title == null ? ' sidebar-section-untitled' : ''}',
    <Widget>[
      if (title != null)
        dom.div(
          classes: 'sidebar-section-header $prefix-kb-sidebar-section-header',
          <Widget>[
            if (data.config.sidebarIconsEnabled) icon,
            dom.span(<Widget>[Widget.text(title)]),
          ],
        ),
      dom.div(classes: 'sidebar-tree $prefix-kb-sidebar-tree', <Widget>[
        for (Widget item in items) item,
      ]),
    ],
  );

  Widget sidebarFooter(KnowledgeBaseRenderData data) {
    String text = data.config.sidebarFooter!;
    String? url = data.config.sidebarFooterUrl;
    return dom.div(
      classes: 'kb-sidebar-footer $prefix-kb-sidebar-footer',
      <Widget>[
        if (url != null)
          dom.a(href: url, classes: 'kb-sidebar-footer-link', <Widget>[
            Widget.text(text),
          ])
        else
          Widget.text(text),
      ],
    );
  }

  Widget collapsibleSection(
    KnowledgeBaseRenderData data,
    NavSection section, {
    required int depth,
  }) {
    bool shouldExpand =
        section.shouldExpandFor(data.currentPath) || !section.collapsed;
    return dom.div(classes: 'sidebar-section $prefix-kb-sidebar-section', <
      Widget
    >[
      Widget.element(
        tag: 'details',
        classes: 'sidebar-details $prefix-kb-sidebar-details',
        attributes: shouldExpand ? <String, String>{'open': ''} : {},
        children: <Widget>[
          Widget.element(
            tag: 'summary',
            classes: 'sidebar-summary $prefix-kb-sidebar-summary',
            styles: treeRowStyles(data, depth, isFolder: true),
            children: <Widget>[
              dom.span(<Widget>[Widget.text(section.title)]),
              dom.span(
                classes: 'sidebar-chevron $prefix-kb-sidebar-chevron',
                <Widget>[
                  KBIcon.build('chevron-down', classes: 'sidebar-chevron-icon'),
                ],
              ),
            ],
          ),
          dom.div(classes: 'sidebar-tree $prefix-kb-sidebar-tree', <Widget>[
            for (NavItem item in section.visibleItems)
              navItem(
                data,
                item,
                depth: depth + 1,
                label: item.path == section.path
                    ? data.config.sectionIndexLabel
                    : null,
                accessibleName: item.path == section.path
                    ? '${section.title} ${data.config.sectionIndexLabel.toLowerCase()}'
                    : null,
              ),
            for (NavSection nested in section.visibleSections)
              collapsibleSection(data, nested, depth: depth + 1),
          ]),
        ],
      ),
    ]);
  }

  /// One sidebar link. [label] replaces the page title, used for a
  /// section's own index page. [accessibleName] names the destination when
  /// the visible [label] repeats across sections.
  Widget navItem(
    KnowledgeBaseRenderData data,
    NavItem item, {
    int depth = 0,
    String? label,
    String? accessibleName,
  }) {
    String fullHref = data.config.fullPath(item.path);
    bool active = isSidebarActive(data, item.path);
    return dom.div(
      classes: 'sidebar-tree-item $prefix-kb-sidebar-tree-item',
      <Widget>[
        dom.a(
          href: fullHref,
          classes:
              'sidebar-link $prefix-kb-sidebar-link${active ? ' active' : ''}',
          attributes: <String, String>{
            if (active) 'aria-current': 'page',
            if (label != null) 'data-kb-title': item.title,
            'aria-label': ?accessibleName,
          },
          styles: treeRowStyles(data, depth, isFolder: false),
          <Widget>[
            if (item.icon != null && data.config.sidebarIconsEnabled)
              icon(data, item.icon!),
            dom.span(classes: 'sidebar-link-label', <Widget>[
              Widget.text(label ?? item.title),
            ]),
          ],
        ),
      ],
    );
  }

  dom.Styles treeRowStyles(
    KnowledgeBaseRenderData data,
    int depth, {
    required bool isFolder,
  }) {
    Map<String, String> rawStyles = <String, String>{
      'padding-left': data.config.sidebarTreeIndent,
      '--kb-tree-depth': depth.toString(),
    };
    if (isFolder && depth > 0) {
      rawStyles['margin-left'] = '0.75rem';
    }
    return dom.Styles(raw: rawStyles);
  }

  /// Build one navigation icon from a Lucide icon name.
  Widget icon(KnowledgeBaseRenderData data, String iconName) =>
      KBIcon.build(iconName, classes: 'sidebar-icon $prefix-kb-sidebar-icon');

  @override
  Widget mainArea(KnowledgeBaseRenderData data, Widget contentArea) =>
      dom.main_(
        id: mainId,
        classes: 'kb-main-area $prefix-kb-main-area',
        attributes: const <String, String>{'tabindex': '-1'},
        <Widget>[contentArea, if (hasFooter(data)) footer(data)],
      );

  bool hasFooter(KnowledgeBaseRenderData data) =>
      data.config.footerText != null ||
      data.config.copyright != null ||
      data.config.headerLinks.isNotEmpty ||
      data.config.socialLinks.isNotEmpty;

  /// Footer text, the header links (reachable here on every width), social
  /// links and copyright.
  Widget footer(KnowledgeBaseRenderData data) {
    SiteConfig config = data.config;
    return dom.footer(classes: 'kb-footer $prefix-kb-footer', <Widget>[
      dom.div(classes: 'kb-footer-inner $prefix-kb-footer-inner', <Widget>[
        if (config.footerText != null)
          dom.p(classes: 'kb-footer-text', <Widget>[
            Widget.text(config.footerText!),
          ]),
        if (config.headerLinks.isNotEmpty || config.socialLinks.isNotEmpty)
          dom.nav(
            classes: 'kb-footer-nav',
            attributes: const <String, String>{'aria-label': 'Footer'},
            <Widget>[
              for (NavLink link in config.headerLinks)
                navLink(data, link, classes: 'kb-footer-link'),
              for (SocialLink social in config.socialLinks)
                dom.a(
                  href: social.url,
                  classes: 'kb-footer-link kb-footer-social',
                  attributes: const <String, String>{
                    'target': '_blank',
                    'rel': 'noopener noreferrer',
                  },
                  <Widget>[
                    KBIcon.build(social.icon, classes: 'kb-footer-icon'),
                    dom.span(<Widget>[Widget.text(social.name)]),
                  ],
                ),
            ],
          ),
        if (config.copyright != null)
          dom.p(classes: 'kb-footer-copyright', <Widget>[
            Widget.text(config.copyright!),
          ]),
      ]),
    ]);
  }

  @override
  Widget contentArea(
    KnowledgeBaseRenderData data, {
    required Widget mainContent,
    required Widget? toc,
  }) {
    String landingClass = data.landing ? ' kb-landing-content-area' : '';
    return dom.div(classes: '$contentAreaClass$landingClass', <Widget>[
      mainContent,
      ?toc,
    ]);
  }

  @override
  Widget articlePanel(KnowledgeBaseRenderData data) {
    bool hasMetadata =
        data.readingTime != null ||
        data.author != null ||
        data.date != null ||
        data.lastModified != null;
    bool showHeader = !data.landing && !data.contentTitle;
    // A body that opens with its own heading keeps the metadata below it.
    bool metadataAfterContent = !data.landing && data.contentTitle;
    String? editUrl = data.landing
        ? null
        : data.config.editUrl(data.currentPath);
    String landingClass = data.landing ? ' kb-landing-page' : '';
    return Widget.element(
      tag: 'article',
      classes: '$articlePanelClass$landingClass',
      children: <Widget>[
        if (!data.landing) breadcrumbs(data),
        if (showHeader && data.title != null) title(data),
        if (showHeader && data.description != null) description(data),
        if (showHeader && hasMetadata) metadata(data),
        if (data.demoWidget != null) demo(data, data.demoWidget!),
        dom.div(
          classes: data.landing ? 'prose kb-landing-prose' : 'prose',
          <Widget>[data.content],
        ),
        if (metadataAfterContent && hasMetadata)
          metadata(data, afterContent: true),
        if (editUrl != null) editLink(editUrl),
        if (!data.landing && data.tags.isNotEmpty) tagsFooter(data),
        if (!data.landing && data.config.ratingEnabled) rating(data),
        if (!data.landing && data.showPageNav)
          KBPageNav(
            config: data.config,
            manifest: data.manifest,
            currentPath: data.currentPath,
          ),
      ],
    );
  }

  Widget title(KnowledgeBaseRenderData data) => dom.h1(
    classes: 'kb-page-title $prefix-kb-page-title',
    <Widget>[Widget.text(data.title!)],
  );

  Widget editLink(String url) =>
      dom.p(classes: 'kb-edit-link $prefix-kb-edit-link', <Widget>[
        dom.a(
          href: url,
          attributes: const <String, String>{
            'target': '_blank',
            'rel': 'noopener noreferrer',
          },
          <Widget>[
            ArcaneIcon.edit(size: IconSize.sm),
            const Text('Edit this page'),
          ],
        ),
      ]);

  Widget description(KnowledgeBaseRenderData data) => dom.div(
    classes: 'kb-page-description $prefix-kb-page-description',
    <Widget>[Widget.text(data.description!)],
  );

  @override
  Widget metadata(
    KnowledgeBaseRenderData data, {
    bool afterContent = false,
  }) => dom.div(
    classes:
        'kb-page-metadata $prefix-kb-page-metadata${afterContent ? ' kb-page-metadata-after' : ''}',
    <Widget>[
      if (data.readingTime != null)
        metadataItem(
          ArcaneIcon.clock(size: IconSize.sm),
          '${data.readingTime} min read',
        ),
      if (data.author != null)
        metadataItem(ArcaneIcon.user(size: IconSize.sm), data.author!),
      if (data.date != null)
        metadataItem(ArcaneIcon.calendar(size: IconSize.sm), data.date!),
      if (data.lastModified != null)
        metadataItem(
          ArcaneIcon.edit(size: IconSize.sm),
          'Updated ${formatLastModified(data.lastModified!)}',
        ),
    ],
  );

  Widget metadataItem(Widget icon, String text) => dom.div(
    classes: 'kb-page-metadata-item $prefix-kb-page-metadata-item',
    <Widget>[icon, Widget.text(text)],
  );

  Widget tagsFooter(KnowledgeBaseRenderData data) =>
      dom.div(classes: 'kb-tags-footer $prefix-kb-tags-footer', <Widget>[
        dom.div(
          classes: 'kb-tags-footer-label $prefix-kb-tags-footer-label',
          <Widget>[const Text('Tags')],
        ),
        KBTagList(tags: data.tags, size: KBTagSize.md),
      ]);

  Widget rating(KnowledgeBaseRenderData data) => KBRating(
    pagePath: data.currentPath,
    config: RatingConfig(
      enabled: true,
      promptText: data.config.ratingPromptText,
      thankYouText: data.config.ratingThankYouText,
    ),
  );

  @override
  Widget breadcrumbs(KnowledgeBaseRenderData data) {
    List<String> segments = data.currentPath
        .split('/')
        .where((String segment) => segment.isNotEmpty)
        .toList();
    if (segments.isEmpty) {
      return const dom.div(<Widget>[]);
    }

    List<BreadcrumbItem> items = <BreadcrumbItem>[
      BreadcrumbItem(label: 'Home', href: data.config.fullPath('/')),
    ];
    String currentHref = '';
    for (int i = 0; i < segments.length; i++) {
      currentHref += '/${segments[i]}';
      bool isLast = i == segments.length - 1;
      items.add(
        BreadcrumbItem(
          label: isLast && data.title != null
              ? data.title!
              : sectionTitle(data.manifest.visibleSections, currentHref) ??
                    formatSegment(segments[i]),
          href: isLast ? null : data.config.fullPath(currentHref),
        ),
      );
    }

    // Plain list markup rather than ArcaneBreadcrumbs, whose inline styles
    // leave links no hover, active or sizing hook.
    return dom.div(classes: 'kb-breadcrumbs $prefix-kb-breadcrumbs', <Widget>[
      dom.nav(
        classes: 'kb-breadcrumb-trail',
        attributes: const <String, String>{'aria-label': 'Breadcrumb'},
        <Widget>[
          dom.ol(classes: 'kb-breadcrumb-list', <Widget>[
            for (BreadcrumbItem item in items)
              dom.li(classes: 'kb-breadcrumb-item', <Widget>[
                if (item.href != null)
                  dom.a(
                    href: item.href!,
                    classes: 'kb-breadcrumb-link',
                    <Widget>[Widget.text(item.label)],
                  )
                else
                  dom.span(
                    classes: 'kb-breadcrumb-current',
                    attributes: const <String, String>{'aria-current': 'page'},
                    <Widget>[Widget.text(item.label)],
                  ),
              ]),
          ]),
        ],
      ),
    ]);
  }

  @override
  Widget tableOfContents(KnowledgeBaseRenderData data) => dom.nav(
    classes: 'kb-toc-panel $prefix-kb-toc-panel',
    attributes: const <String, String>{'aria-label': 'On this page'},
    <Widget>[ArcaneToc.custom(content: data.toc!.build())],
  );

  bool hasTableOfContents(KnowledgeBaseRenderData data) {
    TableOfContents? toc = data.toc;
    if (toc == null) {
      return false;
    }
    return toc.entries.isNotEmpty;
  }

  @override
  Widget demo(KnowledgeBaseRenderData data, Widget demoWidget) => dom.div(
    classes: 'kb-demo-shell $prefix-kb-demo-shell',
    <Widget>[demoWidget],
  );

  @override
  Widget missingDemo(KnowledgeBaseRenderData data, String componentType) =>
      dom.div(
        classes: 'kb-missing-demo $prefix-kb-missing-demo',
        attributes: const <String, String>{'role': 'status'},
        <Widget>[
          dom.div(
            classes: 'kb-missing-demo-icon $prefix-kb-missing-demo-icon',
            <Widget>[const Text('!')],
          ),
          dom.div(
            classes: 'kb-missing-demo-copy $prefix-kb-missing-demo-copy',
            <Widget>[
              dom.div(
                classes: 'kb-missing-demo-title $prefix-kb-missing-demo-title',
                <Widget>[const Text('No Demo Found')],
              ),
              dom.div(
                classes: 'kb-missing-demo-body $prefix-kb-missing-demo-body',
                <Widget>[
                  Text('No live preview is registered for "$componentType".'),
                ],
              ),
            ],
          ),
        ],
      );

  List<KBPaletteOption> activePalettes(KnowledgeBaseRenderData data) {
    for (KBStylesheetOption option in data.stylesheetOptions) {
      if (option.id == data.activeStylesheetId) {
        return option.palettes;
      }
    }
    return const <KBPaletteOption>[];
  }

  bool isSidebarActive(KnowledgeBaseRenderData data, String path) =>
      data.currentPath == path || data.currentPath == '$path/';

  String resolveLogoPath(SiteConfig config, String value) {
    if (value.startsWith('http://') ||
        value.startsWith('https://') ||
        value.startsWith('//')) {
      return value;
    }
    if (value.startsWith('/')) {
      return config.fullPath(value);
    }
    if (config.assetPrefix.isEmpty) {
      return value;
    }
    return '${config.assetPrefix}/$value';
  }

  /// Sidebar title of the section at [path], searched depth first.
  String? sectionTitle(List<NavSection> sections, String path) {
    for (NavSection section in sections) {
      if (section.path == path) return section.title;
      String? nested = sectionTitle(section.visibleSections, path);
      if (nested != null) return nested;
    }
    return null;
  }

  String formatSegment(String segment) => segment
      .split('-')
      .map(
        (String word) =>
            word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
      )
      .join(' ');

  String formatLastModified(String isoDate) {
    try {
      DateTime dt = DateTime.parse(isoDate);
      List<String> months = <String>[
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return isoDate;
    }
  }
}
