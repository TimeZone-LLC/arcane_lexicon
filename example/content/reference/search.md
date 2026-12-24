---
title: Search
description: What the search field finds and in which order
icon: search
order: 6
---

A search starts with the second letter and shows at most ten pages. A page is a result if it has every word of the query in its title, its description or the beginning of its text.

Titles that start with the query come first. Titles that contain it follow, then titles that contain all its words, then the remaining pages. Inside each group, pages are sorted by address.

## The index file

`arcane_lexicon serve` and `build` write `web/search-index.json`, and the browser loads it when a reader moves to the search field. If the file is missing, the search finds pages by their titles only.

Another tool can write the file as well:

```dart
final LexiconBook book = compileBook(Directory('content'));
File('web/search-index.json').writeAsStringSync(
  encodeSearchIndex(book.searchIndex),
);
```

Pages with `draft: true` or `hidden: true` are not in the index.
