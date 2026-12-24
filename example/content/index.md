---
title: Arcane Lexicon
description: Documentation websites from Markdown files
---

# Arcane Lexicon

Lexicon reads a folder of Markdown files and writes a documentation website: static pages with a sidebar, search, highlighted code and links between neighbors. The same pages run in Flutter apps.

```bash
dart pub global activate arcane_lexicon
arcane_lexicon create my_docs
cd my_docs
dart pub get
dart run arcane_lexicon serve
```

This website is the `example` folder of the package.

<SectionIndex />
