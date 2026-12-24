---
title: Frontmatter
description: Settings at the top of a page
icon: file-text
order: 3
---

Frontmatter is YAML between two lines of dashes at the top of a Markdown file. Every field is optional.

```yaml
---
title: Backups
description: Save a copy of your data and bring it back
icon: archive
order: 5
updated: 2026-10-15
---
```

| Field | Default | Meaning |
|-------|---------|---------|
| `title` | first heading, then file name | The title of the page, also in the sidebar and in search |
| `description` | none | Shown under the title, in search results and link previews |
| `icon` | none | An [icon](/reference/icons) for the sidebar |
| `order` | `999` | Place among the pages of the folder. Equal numbers sort by title. |
| `author` | none | Shown at the end of the page |
| `date`, `updated` | none | Shown at the end of the page. `updated` replaces `date`. |
| `pageNav` | as the site | Links to the previous and next page |
| `landing` | `false` | Gives the text the full width and leaves out the reading time, author and date, as on the home page |
| `component` | none | Shows a widget from the `demos` of the [site](/reference/site) above the text |
| `tags` | none | For Dart code that reads `LexiconPage.tags` |
| `draft` | `false` | Leaves the page out of the site |
| `hidden` | `false` | Leaves the page out of the site |

A field that is no valid YAML stops the build with the name of the file.

## Titles from file names

| File | Title |
|------|-------|
| `getting-started.md` | Getting Started |
| `api_reference.md` | Api Reference |
