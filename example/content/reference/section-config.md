---
title: Section configuration
description: Title, icon and order of a folder
icon: folder
order: 4
---

A folder in `content/` is a section of the sidebar. Put a `_section.json5` or `_section.yaml` in it to change how it appears. If a folder has both, the JSON5 file counts.

```json5
{
  // Comments and trailing commas are fine.
  title: 'Getting started',
  icon: 'rocket',
  order: 1,
  collapsed: false,
}
```

```yaml
title: Getting started
icon: rocket
order: 1
collapsed: false
```

| Option | Default | Meaning |
|--------|---------|---------|
| `title` | the folder name, `getting-started` as "Getting Started" | The title in the sidebar |
| `icon` | none | An [icon](/reference/icons) for the sidebar |
| `order` | `999` | Place among the sections beside it. Equal numbers sort by title. |
| `collapsed` | `true` | Whether the section starts folded. The section of the current page is always open. |
| `ignore` | `false` | Leaves the folder and everything in it out of the site |

## The page of a section

`index.md` is the page of the folder itself, so `guide/index.md` has the address `/guide`. A folder without published pages is left out.

Sections can contain sections:

```text
content/
  guide/
    _section.json5
    index.md
    basics/
      _section.json5
      installation.md
```
