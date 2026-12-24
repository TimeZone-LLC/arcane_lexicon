---
title: Components
description: Every tag with its attributes
icon: layers
order: 7
---

The text between the tags of a component is Markdown, and components can contain each other. [Components in Markdown](/features/rich-markdown) has the rules for tags.

## Cards

```html
<CardGroup>
  <Card title="Installation" href="/guide/basics/installation" icon="rocket">
    Add the package and start the site.
  </Card>
  <Card title="Look" href="/reference/look" icon="palette">
    Set the colors and fonts.
  </Card>
</CardGroup>
```

<CardGroup>
  <Card title="Installation" href="/guide/basics/installation" icon="rocket">
    Add the package and start the site.
  </Card>
  <Card title="Look" href="/reference/look" icon="palette">
    Set the colors and fonts.
  </Card>
</CardGroup>

`<Tiles>` with `<Tile>` is the smaller form, with the same attributes:

<Tiles>
  <Tile title="Tables" href="/features/tables" icon="table">Columns and alignment.</Tile>
  <Tile title="Notes" icon="notebook">A tile without `href` is no link.</Tile>
</Tiles>

`<ResourceGrid>` with `<Resource>` has a `label` above the title:

```html
<ResourceGrid>
  <Resource title="Markdown syntax" label="Website" href="https://daringfireball.net/projects/markdown/syntax" />
</ResourceGrid>
```

<ResourceGrid>
  <Resource title="Markdown syntax" label="Website" href="https://daringfireball.net/projects/markdown/syntax" />
</ResourceGrid>

| Attribute | Meaning |
|-----------|---------|
| `title` | The first line |
| `href` | A page or a website. The whole card is the link, so links in its text are plain text. |
| `icon` | An [icon](/reference/icons) |
| `label` | A small line above the title of a `<Resource>` |

## Columns

```html
<Columns cols="2">
  <Column>The first column.</Column>
  <Column>The second column.</Column>
</Columns>
```

<Columns cols="2">
  <Column>The first column.</Column>
  <Column>The second column.</Column>
</Columns>

`cols` is a number from 1 to 4, and 2 without it. On a small screen the columns are below each other.

## Steps

```html
<Steps>
  <Step title="Create the site">
    Run `dart run arcane_lexicon create my_docs`.
  </Step>
  <Step title="Write a page">
    Add a Markdown file to `content/`.
  </Step>
</Steps>
```

<Steps>
  <Step title="Create the site">
    Run `dart run arcane_lexicon create my_docs`.
  </Step>
  <Step title="Write a page">
    Add a Markdown file to `content/`.
  </Step>
</Steps>

## Tabs

```html
<Tabs defaultValue="linux">
  <TabItem label="macOS" value="macos">Open the disk image.</TabItem>
  <TabItem label="Linux" value="linux">Unpack the archive.</TabItem>
</Tabs>
```

<Tabs defaultValue="linux">
  <TabItem label="macOS" value="macos">Open the disk image.</TabItem>
  <TabItem label="Linux" value="linux">Unpack the archive.</TabItem>
</Tabs>

`defaultValue` is the `value` of the tab that shows first. Without it that is the first tab. Paper and browsers without scripts get all tabs below each other.

## Code groups

````markdown
<CodeGroup title="Start the site">

```bash title="Development"
dart run arcane_lexicon serve
```

```bash title="Production"
dart run arcane_lexicon build
```

</CodeGroup>
````

<CodeGroup title="Start the site">

```bash title="Development"
dart run arcane_lexicon serve
```

```bash title="Production"
dart run arcane_lexicon build
```

</CodeGroup>

A tab has the `title` of its code block, or else the language. If two blocks have the same name, the group shows them below each other.

## Accordions

```html
<AccordionGroup>
  <Accordion title="Can it contain a table?">Yes, and code.</Accordion>
  <Accordion title="Can it start open?" defaultOpen>Yes, with `defaultOpen`.</Accordion>
</AccordionGroup>
```

<AccordionGroup>
  <Accordion title="Can it contain a table?">Yes, and code.</Accordion>
  <Accordion title="Can it start open?" defaultOpen>Yes, with `defaultOpen`.</Accordion>
</AccordionGroup>

`<Expandable>` is a single one without a group:

<Expandable title="More">Text that few readers need.</Expandable>

The contents list of a page leaves out headings in tabs and accordions.

## Banners

```html
<Banner title="Version 5 is here" type="success" href="/guide/basics/installation">
  See how to install it.
</Banner>
```

<Banner title="Version 5 is here" type="success" href="/guide/basics/installation">
  See how to install it.
</Banner>

<Banner title="Read this first" type="warning" />

| Attribute | Default | Meaning |
|-----------|---------|---------|
| `title` | `Notice` | The first line |
| `type` | `info` | `info`, `success`, `warning` or `danger` |
| `icon` | from the type | An [icon](/reference/icons) |
| `href` | none | Makes the whole banner a link |

## Panels and views

```html
<Panel title="Before you start" icon="info">
  You need Dart 3.10.
</Panel>
```

<Panel title="Before you start" icon="info">
  You need Dart 3.10.
</Panel>

`<Panel>` is for a few lines. `<View>` has a line below its title and keeps the text at its usual size:

<View title="pubspec.yaml" icon="file-text">

```yaml
dependencies:
  arcane_lexicon: ^5.0.0
```

</View>

Both have the attributes `title` and `icon`.

## Frames

```html
<Frame label="Figure 1" caption="An open book">

![A book with two pages of text](/images/book.svg)

</Frame>
```

<Frame label="Figure 1" caption="An open book">

![A book with two pages of text](/images/book.svg)

</Frame>

`label` and `caption` are optional.

## Updates

```html
<Update label="Version 1.2" date="May 2026">

- Tables scroll on small screens
- Links to other websites have an arrow

</Update>
```

<Update label="Version 1.2" date="May 2026">

- Tables scroll on small screens
- Links to other websites have an arrow

</Update>

`date` is optional and can be any text.

## Endpoints and fields

```html
<Endpoint method="GET" path="/api/pages" />

<FieldGroup>
  <ParamField query="limit" type="number" required>At most 100.</ParamField>
  <ParamField header="Authorization" type="string">A token.</ParamField>
  <ResponseField name="pages" type="array">The pages in order.</ResponseField>
</FieldGroup>
```

<Endpoint method="GET" path="/api/pages" />

<FieldGroup>
  <ParamField query="limit" type="number" required>At most 100.</ParamField>
  <ParamField header="Authorization" type="string">A token.</ParamField>
  <ResponseField name="pages" type="array">The pages in order.</ResponseField>
</FieldGroup>

A `<ParamField>` has its name in `path`, `query`, `body` or `header`, which also says where it goes. `type` is `string` without a value.

## File trees

```html
<Tree>
  <Tree.Folder name="content" defaultOpen>
    <Tree.File name="index.md">The home page</Tree.File>
    <Tree.Folder name="guide">
      <Tree.File name="installation.md" />
    </Tree.Folder>
  </Tree.Folder>
  <Tree.File name="pubspec.yaml" />
</Tree>
```

<Tree>
  <Tree.Folder name="content" defaultOpen>
    <Tree.File name="index.md">The home page</Tree.File>
    <Tree.Folder name="guide">
      <Tree.File name="installation.md" />
    </Tree.Folder>
  </Tree.Folder>
  <Tree.File name="pubspec.yaml" />
</Tree>

## Colors

```html
<Color>
  <Color.Item label="Ink" value="#1f1b16" />
  <Color.Item label="Red" value="#b23a2a">Marks and focus rings</Color.Item>
</Color>
```

<Color>
  <Color.Item label="Ink" value="#1f1b16" />
  <Color.Item label="Red" value="#b23a2a">Marks and focus rings</Color.Item>
</Color>

`value` is a color in the form `#rgb` or `#rrggbb`, each also with two digits for the opacity at the end.

## In a line of text

| Markdown | Result |
|----------|--------|
| `<Badge color="success">Stable</Badge>` | <Badge color="success">Stable</Badge> |
| `<Kbd>Ctrl</Kbd>` | <Kbd>Ctrl</Kbd> |
| `<FilePath>lib/site.dart</FilePath>` | <FilePath>lib/site.dart</FilePath> |
| `<Icon name="server" size="sm" />` | <Icon name="server" size="sm" /> |
| `<Tooltip tip="Settings at the top of a page">frontmatter</Tooltip>` | <Tooltip tip="Settings at the top of a page">frontmatter</Tooltip> |

The `color` of a badge is `info`, `success`, `warning` or `danger`. Without one it has the color of the text.

## Sections

`<SectionIndex />` lists the sections of the site with their first pages. The home page of this site ends with it.

## Callouts

`<Note>`, `<Tip>`, `<Important>`, `<Warning>` and `<Caution>` are on the page about [callouts](/features/callouts).
