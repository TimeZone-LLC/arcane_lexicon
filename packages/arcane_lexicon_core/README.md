# Arcane Lexicon Core

Compiles the Markdown of a Lexicon site into typed pages with navigation, search and highlighted code. The Markdown parser and the highlighter run in the build. An application imports only `arcane_lexicon_core.dart`, which works on the Dart VM, in browsers and in Flutter.

## Build the book

```dart
import 'package:arcane_lexicon_core/compiler.dart';

void main() {
  final LexiconBook book = compileBook(Directory('content'));
  File('lib/book.dart').writeAsStringSync(generateBook(book));
}
```

`arcane_lexicon book --out lib/book.dart` does the same. `rootTitle` sets a heading above the pages outside of any section. The same content always gives the same file.

## Read it

```dart
import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'book.dart';

void show(String route) {
  final LexiconPage page = book.page(route)!;
  final List<Breadcrumb> path = book.breadcrumbs(page);
  final LexiconPage? next = book.neighbors(page).next;
  for (final Block block in page.blocks) {
    switch (block) {
      case HeadingBlock():
        print('${block.id}: ${block.text}');
      case CodeBlock():
        for (final CodeSpan span in block.spans) {
          print('${span.kind?.name}: ${span.text}');
        }
      default:
        break;
    }
  }
}
```

`Block` and `Inline` are sealed, so a switch without a default covers every kind. `page.contents` lists the headings for a table of contents, and `book.nav` is the sidebar. `book.resolve(page, href)` finds the page behind a link in the text, or returns null for external addresses and unknown pages.

`book.search(query)` returns at most ten entries, best first, and nothing for queries shorter than two characters.

A website can send less than the whole book: `encodeNav` writes the tree without page text, `page.withContent` adds the text of one page, and `encodeSearchIndex` writes the search file.

Code blocks come with their `spans`, which the compiler finds for Bash, CSS, Dart, HTML, INI, JavaScript with JSX, JSON, Markdown, properties, TOML, TypeScript, XML and YAML. Code in other languages is one plain span. `compiler.dart` exports `highlightCode` for code that is not in a page.

## Content rules

- Page frontmatter: `title`, `description`, `order`, `icon`, `author`, `date`, `updated`, `tags`, `component`, `landing`, `pageNav`, `draft`, `hidden`. A page without a title takes its first level 1 heading, then its file name.
- `_section.json5` or `_section.yaml` in a folder: `title`, `order`, `icon`, `collapsed`, `ignore`. Folders without pages are left out.
- Pages come before subsections. Both are ordered by `order`, then by title.
- Files that start with an underscore, folders that start with a dot and symbolic links are skipped.
- Metadata that cannot be read and duplicate routes stop the build with the name of the file.

## Test

`dart test` compares pages, navigation, search and highlighting with recorded output of Lexicon 4 and highlight.js 11.9.0.
