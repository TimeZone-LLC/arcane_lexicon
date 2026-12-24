---
title: Installation
description: Start a new site or add Lexicon to a Jaspr project
icon: download
order: 1
---

## New site

```bash
dart pub global activate arcane_lexicon
arcane_lexicon create my_docs --name "My Docs"
cd my_docs
dart pub get
```

`create` writes these files:

```text
my_docs/
  pubspec.yaml
  jaspr_options.yaml
  content/
    index.md
    guide/
      _section.json5
      getting-started.md
  lib/
    site.dart
    main.server.dart
    main.client.dart
  web/
    styles.css
```

| Option | Meaning |
|--------|---------|
| `--name` | What the site is called. Without it, `my_docs` becomes "My Docs". |
| `--description` | What search engines show for the site. |
| `--output-dir` | The folder to write to. Without it, the package name. |
| `--force` | Writes into a folder that has files, over those of the same name. |

## Existing Jaspr project

Add the packages:

```bash
dart pub add arcane_lexicon arcane_lexicon_core arcane_ui
```

The site needs `mode: static` in `pubspec.yaml` and the three files in `lib/` that `create` writes. `site.dart` holds what the server and the browser share:

```dart
final LexiconSite site = LexiconSite(
  name: 'My Docs',
  look: LexiconLook(colors: _colors, fonts: _fonts),
);
```

`main.server.dart` draws the pages:

```dart
void main() {
  Jaspr.initializeApp();
  runApp(
    LexiconPages(
      site: site,
      book: compileBook(Directory('content')),
      head: const SiteHead(
        origin: 'https://docs.example.com',
        description: 'How to use the product',
        children: <Component>[link(rel: 'stylesheet', href: 'styles.css')],
      ),
    ),
  );
}
```

`main.client.dart` runs them in the browser:

```dart
void main() => runReader(site);
```

The icons are letters of the Lucide font, which `styles.css` loads from the package:

```css
@font-face {
  font-family: 'lucide';
  src: url('packages/arcane_ui_jaspr/fonts/lucide.woff2') format('woff2');
  font-display: block;
}
```
