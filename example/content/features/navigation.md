---
title: Navigation
description: Sidebar, breadcrumbs, contents list and neighbors
icon: compass
order: 1
---

Lexicon builds the navigation from the folders in `content/`.

## Sidebar

Folders are sections. A reader can fold them, and the browser remembers which ones are open. The section of the current page opens by itself. On screens up to 900 px wide, the sidebar is a drawer behind the menu button.

`_section.json5` sets the title, icon and order of a section. See [Section configuration](/reference/section-config).

## Contents list

Windows from 1201 px have a list of the headings beside the text. It marks the heading that the reader has scrolled to.

## Neighbors

The end of a page links to the previous and the next one in the order of the sidebar. Turn this off for a page in its frontmatter, or for the site with `pageNav: false` in `LexiconSite`:

```yaml
---
pageNav: false
---
```
