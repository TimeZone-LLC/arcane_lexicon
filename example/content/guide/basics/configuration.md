---
title: Configuration
description: Where the settings of a site live
icon: settings
order: 2
---

| Setting | Place |
|---------|-------|
| Name, links, footer, base path | [`LexiconSite`](/reference/site) |
| Colors, fonts, corners | [`LexiconLook`](/reference/look) |
| Address, link previews, style sheets | [`SiteHead`](/reference/site#the-head-of-a-page) |
| Title, icon and order of a folder | [`_section.json5`](/reference/section-config) |
| Title, icon and order of a page | [Frontmatter](/reference/frontmatter) |

## Folders and addresses

The path of a file is the address of its page:

```text
content/
  index.md                /
  guide/
    _section.json5
    index.md              /guide
    basics/
      _section.json5
      installation.md     /guide/basics/installation
```
