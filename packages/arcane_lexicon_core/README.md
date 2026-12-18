# Arcane Lexicon Core

Build a searchable book from the Markdown in a Lexicon site. The generated library works in the Dart VM, browser and Flutter. The file reader runs during the build. Applications import only the portable book and page types. Neither Jaspr nor Flutter is a dependency.

## Build the book

Use Dart 3.10 or newer. Run the following in `packages/arcane_lexicon_core` with the Arcane Jaspr and Lexicon repositories side by side. Replace the output path with a file in the shared Dart application's `lib` directory.

```sh
dart pub get
dart run tool/build_book.dart \
  --jaspr ../../../arcane_jaspr/arcane_jaspr_docs/arcane_jaspr_docs_web/content \
  --lexicon ../../example/content \
  --out build/book.dart
```

Either input can be supplied on its own. Run the command again after changing the Markdown. To name your own collections, use `compileBook({'manual': Directory('content')})` and `generateBook(book)` from `package:arcane_lexicon_core/compiler.dart` in a Dart build script.

## Read, search and navigate

Add `arcane_lexicon_core` as a path dependency in the shared application. For example, from the application directory run `dart pub add "arcane_lexicon_core@{path: /path/to/arcane_lexicon/packages/arcane_lexicon_core}"`. With the generated file saved beside this example as `book.dart`, the application can choose a page by search or by link.

```dart
import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'book.dart';

LexiconPage? openGuide() {
  final matches = book.search('button');
  if (matches.isEmpty) return null;
  return book.resolve(matches.first, '/docs/components-catalog');
}
```

`book.pages` is in reading order. Search ignores case and requires all query terms. A title or component match takes priority over descriptions, section names, IDs, tags and body text. Empty searches return every page. A page's `body` holds Markdown with the frontmatter removed. Render the body in the host and use `component` to select a live example when one is available. Keep media loading, external links and fragment scrolling in the host.

Use `book.resolve(currentPage, href)` for internal links. `index.md` maps to its directory, so `jaspr/docs/index.md` becomes `jaspr/docs`. Relative links on an index start inside that directory. A leading slash starts at the current collection root. Explicit prefixes such as `/lexicon/` or `/arcane_jaspr/` can switch collections. The resolver accepts Markdown and HTML extensions and ignores query strings and anchors when matching a page. External URLs and unknown pages return null.

## Content conventions

- Use YAML frontmatter for `title`, `description`, `order`, `component`, `icon` and `tags`. Without a title, the compiler uses a level-one heading or the file name. Readers can use `page.icon` to look up an icon by name. Missing or blank icons produce `null`.
- Set a directory title and order in `_section.json5`, `_section.yaml` or `_section.yml`, in that order of precedence. A section with `ignore: true` is skipped. An index comes before other pages in that directory. Pages precede subsections. Both groups sort by order, title and ID.
- The compiler skips drafts, hidden pages, empty bodies, underscore-prefixed Markdown files, hidden paths and symbolic links. Page IDs must be unique. Invalid metadata or duplicate routes fail generation before the output is written.
- Only Markdown text and selected metadata are embedded. Copy any image and media assets the reader needs separately. The generated data does not execute embedded tags.

Run `dart analyze` and `dart test` in this package to check the compiler and runtime.
