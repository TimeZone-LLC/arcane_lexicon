---
title: Callouts
description: Notes, tips and warnings
icon: info
order: 6
---

```markdown
> [!NOTE]
> Pages with `draft: true` are not part of the site.
```

> [!NOTE]
> Pages with `draft: true` are not part of the site.

There are five kinds:

> [!TIP]
> Something that saves time.

> [!IMPORTANT]
> Something that the reader needs to know.

> [!WARNING]
> Something that can go wrong.

> [!CAUTION]
> Something that cannot be undone.

## A title of your own

```markdown
> [!WARNING] Back up first
> The command deletes the old files.
```

> [!WARNING] Back up first
> The command deletes the old files.

## As a tag

The same callout as a tag, for use inside of [components](/features/rich-markdown):

```html
<Warning title="Back up first">
  The command deletes the old files.
</Warning>
```

<Warning title="Back up first">
  The command deletes the old files.
</Warning>

`<Info>` is another name for `<Note>`, and `<Check>` for `<Tip>`, each with its own title.
