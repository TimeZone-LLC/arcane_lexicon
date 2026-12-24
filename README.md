# Arcane Lexicon

Documentation websites from Markdown files. Lexicon reads a folder of content and writes static pages with a sidebar, search, highlighted code and links between neighbors. The same pages run in Flutter apps.

[Documentation](https://timezone-llc.github.io/arcane_lexicon/), built from the [`example`](example) folder.

## Start a site

```bash
dart pub global activate arcane_lexicon
arcane_lexicon create my_docs
cd my_docs
dart pub get
dart run arcane_lexicon serve
```

Add Markdown files to `content/`. A folder becomes a section of the sidebar, and its `_section.json5` sets the title, icon and order.

```text
my_docs/
  content/
    index.md
    guide/
      _section.json5
      getting-started.md
  lib/
    site.dart           name, links, colors and fonts
    main.server.dart    draws the pages
    main.client.dart    runs them in the browser
  web/
    styles.css          web fonts
```

## Commands

| Command | What it does |
|---------|--------------|
| `create <package_name>` | Starts a new site. Options: `--name`, `--description`, `--output-dir`, `--force`. |
| `serve` | Shows the site at `http://localhost:8081` while you write. Further options go to `jaspr serve`. |
| `build` | Writes the finished site to `build/jaspr`. A site in a subfolder needs `--dart-define=BASE_URL=/folder`. |
| `index` | Writes `web/search-index.json`, as `serve` and `build` do. |
| `book --out lib/book.dart` | Writes the pages as Dart code for a Flutter app. |
| `clean` | Deletes the output of builds. |
| `doctor` | Names files that a site needs and the folder lacks. |

## Look

`LexiconLook` takes colors, fonts and the rounding of corners. Subclass it to replace the style of a single part.

```dart
final LexiconSite site = LexiconSite(
  name: 'My Docs',
  look: LexiconLook(
    colors: const LexiconColors(
      page: Color(0xFFFBF9F4),
      // ...
    ),
    fonts: const LexiconFonts(
      body: <String>['Charter', 'serif'],
      heading: <String>['Charter', 'serif'],
    ),
    dark: false,
  ),
);
```

## Packages

- `arcane_lexicon` has the reader, the command line tool, `server.dart` for static pages and `client.dart` for the browser. It draws with [Arcane UI](https://github.com/TimeZone-LLC/arcane_ui).
- [`arcane_lexicon_core`](packages/arcane_lexicon_core) compiles Markdown into typed pages with navigation, search and highlighting. It has no user interface.

## Work on Lexicon

```bash
dart pub get
dart test
dart test -p chrome -j 1
(cd packages/arcane_lexicon_core && dart test)
(cd example && dart run arcane_lexicon serve)
```

`tool/browser/check_site.mjs` opens every page of a built site at three window sizes and reports errors, dead links and pages that are wider than the window.

## License

GPL-3.0
