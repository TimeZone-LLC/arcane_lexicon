---
title: Site
description: LexiconSite and SiteHead
icon: settings
order: 1
---

## LexiconSite

The server and the browser draw the same `LexiconSite`, so keep it in a file that both import.

```dart
final LexiconSite site = LexiconSite(
  name: 'My Docs',
  look: LexiconLook(colors: _colors, fonts: _fonts),
  links: const <SiteLink>[
    SiteLink('Source', 'https://github.com/example/product', newTab: true),
  ],
  footerText: 'How to use the product.',
  copyright: 'Copyright 2026 Example, Inc.',
  basePath: const String.fromEnvironment('BASE_URL'),
);
```

| Option | Default | Meaning |
|--------|---------|---------|
| `name` | required | Shown in the top bar and in the title of the browser tab |
| `look` | required | Colors, fonts and corners, see [Look](/reference/look) |
| `brand` | `name` | A widget for the home link in the top bar, such as a logo |
| `links` | none | Links in the top bar and the footer |
| `footerText` | none | A line at the start of the footer |
| `copyright` | none | The last line of the footer |
| `basePath` | `''` | The folder of the host that the site is in, such as `/docs` |
| `sidebarIcons` | `true` | Icons in front of the entries of the sidebar |
| `pageNav` | `true` | Links to the previous and next page, unless a page says otherwise |
| `demos` | none | `StyledBox` widgets for pages with a `component`, by its name |

## The head of a page

`LexiconPages` takes a `SiteHead` with what search engines and link previews need. Title, description and address of each page come from the page.

| Option | Default | Meaning |
|--------|---------|---------|
| `origin` | required | The address of the host, without a base path |
| `description` | required | For pages without a description of their own |
| `socialImage` | none | The path of the picture in link previews |
| `themeColor` | none | The color of the browser around the page |
| `preloadFonts` | none | WOFF2 files to load before the text needs them |
| `children` | none | Links to icons and style sheets, and other elements of the head |

## In a Flutter app

The reader is a widget. An app compiles its book ahead of time and shows it with the same `LexiconSite`:

```bash
dart run arcane_lexicon book --out lib/book.dart
```

```dart
LexiconReader(
  site: site,
  library: BookLibrary(book),
  page: book.page('/')!,
)
```
