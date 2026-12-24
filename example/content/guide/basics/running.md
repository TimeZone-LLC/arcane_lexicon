---
title: Running and building
description: The commands for writing and publishing
icon: play
order: 3
---

## While you write

```bash
dart run arcane_lexicon serve
```

The site is at `http://localhost:8081`. Extra options go to `jaspr serve`, for example `--port 9000`.

## For publishing

```bash
dart run arcane_lexicon build
```

The pages are in `build/jaspr`, ready for any host of static files.

A site in a subfolder needs to know its path. On GitHub Pages that is the name of the repository:

```bash
dart run arcane_lexicon build --dart-define=BASE_URL=/my-docs
```

## Other commands

| Command | What it does |
|---------|--------------|
| `index` | Writes `web/search-index.json`. `serve` and `build` do this as well. |
| `book --out lib/book.dart` | Writes the pages as Dart code for a [Flutter app](/reference/site#in-a-flutter-app). |
| `clean` | Deletes the output of builds. |
| `doctor` | Names files that a site needs and this folder lacks. |
