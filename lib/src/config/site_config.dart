import 'package:arcane_jaspr/arcane_jaspr.dart';
import 'package:arcane_lexicon/src/layout/kb_renderers.dart';

/// Base URL from environment, set via `--dart-define=BASE_URL=/path`.
const String _envBaseUrl = String.fromEnvironment('BASE_URL');

/// Configuration for the knowledge base site.
class SiteConfig {
  /// The name of the site displayed in the header.
  final String name;

  /// A brief description of the site for meta tags.
  final String? description;

  /// Path to a logo image (optional).
  final String? logo;

  /// Public origin of the deployed site, e.g. `https://docs.example.com`.
  /// Canonical and Open Graph URLs are written only when it is set.
  final String? siteUrl;

  /// Image path for Open Graph and Twitter cards, resolved against [siteUrl].
  final String? socialImage;

  /// Extra highlight.js grammars loaded next to the common bundle. Code
  /// blocks without a language use the first one, or plain text when empty.
  final List<String> highlightLanguages;

  /// Site-relative paths of woff2 fonts used above the fold. They are
  /// preloaded so the text does not reflow when the face arrives.
  final List<String> preloadFonts;

  /// Sidebar label for a section's own index page, so the section title is
  /// not repeated as its first child.
  final String sectionIndexLabel;

  /// GitHub repository URL (optional, adds link in header).
  final String? githubUrl;

  /// Base URL for subdirectory hosting (e.g., '/docs').
  final String baseUrl;

  /// The content directory containing markdown files.
  final String contentDirectory;

  final String? landingPath;

  /// The route for the home page.
  final String homeRoute;

  /// Whether search functionality is enabled.
  final bool searchEnabled;

  /// Whether table of contents is enabled on pages.
  final bool tocEnabled;

  /// Whether to show the theme toggle button.
  final bool themeToggleEnabled;

  final bool stylesheetSwitcherEnabled;

  final bool paletteSwitcherEnabled;

  /// Theme mode applied on first visit. When [themeToggleEnabled] is false
  /// this mode is always used and a previously stored preference is ignored.
  final KBThemeMode defaultTheme;

  /// Document language, written to the `lang` attribute of `<html>`.
  final String language;

  /// Primary accent color for the theme.
  final String? primaryColor;

  /// Custom footer text (optional).
  final String? footerText;

  /// Copyright text for the footer.
  final String? copyright;

  /// Navigation links for the header.
  final List<NavLink> headerLinks;

  /// Social links rendered in the page footer.
  final List<SocialLink> socialLinks;

  /// Heading above top-level pages in the sidebar. Null renders those pages
  /// without a heading or indent.
  final String? rootNavTitle;

  /// Whether sidebar links show the `icon` set in page frontmatter.
  final bool sidebarIconsEnabled;

  /// Optional sidebar footer text (always visible at bottom of sidebar).
  final String? sidebarFooter;

  /// Optional sidebar footer link URL.
  final String? sidebarFooterUrl;

  /// Git branch for edit links (default: 'main').
  final String editBranch;

  /// Whether to show "Edit this page" links.
  final bool showEditLink;

  /// Whether to show the page rating widget (thumbs up/down).
  final bool ratingEnabled;

  /// Custom prompt text for the rating widget.
  final String ratingPromptText;

  /// Custom thank you text shown after rating.
  final String ratingThankYouText;

  final bool pageNavEnabled;

  /// Width of the sidebar (CSS value, e.g., '280px', '300px', '20rem').
  final String sidebarWidth;

  /// Left indent for sidebar tree items (CSS value, e.g., '10px', '0.625rem').
  /// Controls spacing between tree connector lines and icons.
  final String sidebarTreeIndent;

  final bool navigationBarEnabled;

  final KBNavigationBarPosition navigationBarPosition;

  const SiteConfig({
    required this.name,
    this.description,
    this.logo,
    this.siteUrl,
    this.socialImage,
    this.highlightLanguages = const <String>['dart'],
    this.preloadFonts = const <String>[],
    this.sectionIndexLabel = 'Overview',
    this.githubUrl,
    this.baseUrl = _envBaseUrl,
    this.contentDirectory = 'content',
    this.landingPath,
    this.homeRoute = '/',
    this.searchEnabled = true,
    this.tocEnabled = true,
    this.themeToggleEnabled = true,
    this.stylesheetSwitcherEnabled = false,
    this.paletteSwitcherEnabled = false,
    this.defaultTheme = KBThemeMode.dark,
    this.language = 'en',
    this.primaryColor,
    this.footerText,
    this.copyright,
    this.headerLinks = const [],
    this.socialLinks = const [],
    this.rootNavTitle = 'Pages',
    this.sidebarIconsEnabled = true,
    this.sidebarFooter,
    this.sidebarFooterUrl,
    this.editBranch = 'main',
    this.showEditLink = true,
    this.ratingEnabled = false,
    this.ratingPromptText = 'Was this page helpful?',
    this.ratingThankYouText = 'Thanks for your feedback!',
    this.pageNavEnabled = true,
    this.sidebarWidth = '280px',
    this.sidebarTreeIndent = '10px',
    this.navigationBarEnabled = true,
    this.navigationBarPosition = KBNavigationBarPosition.top,
  });

  /// Get the full URL for a path, including the base URL.
  String fullPath(String path) {
    if (baseUrl.isEmpty) return path;
    if (path == '/') return baseUrl;
    return '$baseUrl$path';
  }

  /// Absolute URL of [path] on [siteUrl], or null when no site URL is set.
  String? absoluteUrl(String path) {
    String? origin = siteUrl;
    if (origin == null || origin.isEmpty) return null;
    String trimmedOrigin = origin.endsWith('/')
        ? origin.substring(0, origin.length - 1)
        : origin;
    String fullPathValue = fullPath(path.startsWith('/') ? path : '/$path');
    if (fullPathValue.length > 1 && fullPathValue.endsWith('/')) {
      fullPathValue = fullPathValue.substring(0, fullPathValue.length - 1);
    }
    return '$trimmedOrigin$fullPathValue';
  }

  /// Get the asset prefix for static assets.
  String get assetPrefix => baseUrl.isEmpty ? '' : baseUrl;

  String? get landingEditPath {
    String? rawPath = landingPath;
    if (rawPath == null) {
      return null;
    }
    String normalized = rawPath.trim().replaceAll('\\', '/');
    while (normalized.startsWith('/')) {
      normalized = normalized.substring(1);
    }
    if (normalized.isEmpty) {
      return null;
    }
    if (normalized.endsWith('.md')) {
      return normalized;
    }
    if (normalized.endsWith('/')) {
      return '${normalized}index.md';
    }
    return '$normalized/index.md';
  }

  /// Generate the GitHub edit URL for a given page path.
  String? editUrl(String pagePath) {
    if (githubUrl == null || !showEditLink) return null;

    // Convert URL path to file path
    String filePath = pagePath;
    String? landingPath = landingEditPath;
    if (landingPath != null && _isHomePath(pagePath)) {
      filePath = landingPath;
    } else if (filePath == '/' || filePath.isEmpty) {
      filePath = 'index.md';
    } else {
      // Remove leading slash
      filePath = filePath.startsWith('/') ? filePath.substring(1) : filePath;
      // Check if it's a section index or regular page
      if (!filePath.endsWith('.md')) {
        filePath = '$filePath.md';
      }
    }

    // Build full path to content file
    final String contentPath = '$contentDirectory/$filePath';

    // Generate GitHub edit URL
    final String repoUrl = githubUrl!.endsWith('/')
        ? githubUrl!.substring(0, githubUrl!.length - 1)
        : githubUrl!;
    return '$repoUrl/edit/$editBranch/$contentPath';
  }

  bool _isHomePath(String path) {
    String normalizedPath = path.trim().isEmpty ? '/' : path.trim();
    String normalizedHome = homeRoute.trim().isEmpty ? '/' : homeRoute.trim();
    if (!normalizedPath.startsWith('/')) {
      normalizedPath = '/$normalizedPath';
    }
    if (!normalizedHome.startsWith('/')) {
      normalizedHome = '/$normalizedHome';
    }
    return normalizedPath == normalizedHome || normalizedPath == '/';
  }
}

class KBStylesheetOption {
  final String id;
  final String label;
  final ArcaneStylesheet stylesheet;
  final List<KBPaletteOption> palettes;
  final KnowledgeBaseRenderers? knowledgeBaseRenderers;

  const KBStylesheetOption({
    required this.id,
    required this.label,
    required this.stylesheet,
    this.palettes = const <KBPaletteOption>[],
    this.knowledgeBaseRenderers,
  });

  List<KBPaletteOption> get resolvedPalettes => palettes.isNotEmpty
      ? palettes
      : <KBPaletteOption>[
          KBPaletteOption(
            id: KBPaletteOption.defaultId,
            label: label,
            stylesheet: stylesheet,
          ),
        ];
}

class KBPaletteOption {
  static const String defaultId = 'default';

  final String id;
  final String label;
  final ArcaneStylesheet stylesheet;
  final String? bodyClass;
  final String? swatch;

  const KBPaletteOption({
    required this.id,
    required this.label,
    required this.stylesheet,
    this.bodyClass,
    this.swatch,
  });
}

/// Theme mode options for the knowledge base.
enum KBThemeMode { dark, light, system }

enum KBNavigationBarPosition { top, bottom }

/// A navigation link for the header.
class NavLink {
  final String label;
  final String href;

  /// Opens the link in a new tab with `rel="noopener noreferrer"`.
  final bool external;

  const NavLink({
    required this.label,
    required this.href,
    this.external = false,
  });
}

/// A social media link.
class SocialLink {
  final String name;
  final String url;
  final String icon;

  const SocialLink({required this.name, required this.url, required this.icon});

  /// Common social link presets.
  static SocialLink github(String url) =>
      SocialLink(name: 'GitHub', url: url, icon: 'github');

  static SocialLink twitter(String url) =>
      SocialLink(name: 'Twitter', url: url, icon: 'twitter');

  static SocialLink discord(String url) =>
      SocialLink(name: 'Discord', url: url, icon: 'message-circle');

  static SocialLink youtube(String url) =>
      SocialLink(name: 'YouTube', url: url, icon: 'youtube');
}
