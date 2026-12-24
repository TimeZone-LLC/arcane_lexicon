---
title: Components in Markdown
description: Cards, steps, tabs and other tags
icon: component
order: 9
---

A tag that starts with a capital letter is a component. This page shows a few of them. The [reference](/reference/components) has all of them with their attributes.

```html
<Steps>
  <Step title="Write">
    Put a **Markdown** file into `content/`.
  </Step>
  <Step title="Look">
    Run `dart run arcane_lexicon serve`.
  </Step>
</Steps>
```

<Steps>
  <Step title="Write">
    Put a **Markdown** file into `content/`.
  </Step>
  <Step title="Look">
    Run `dart run arcane_lexicon serve`.
  </Step>
</Steps>

## Markdown between the tags

The text between two tags is Markdown. You can indent it like the tags around it, and leave blank lines wherever you like. Lists, tables, code and other components work too:

````markdown
<Tabs>
  <TabItem label="List">

  - Bread
  - Butter

  </TabItem>
  <TabItem label="Code">

  ```dart
  print('Breakfast');
  ```

  </TabItem>
</Tabs>
````

<Tabs>
  <TabItem label="List">

  - Bread
  - Butter

  </TabItem>
  <TabItem label="Code">

  ```dart
  print('Breakfast');
  ```

  </TabItem>
</Tabs>

## Attributes

Text goes in quotes. For numbers and switches there are three ways to write the same:

```html
<Accordion title="Open" defaultOpen>
<Accordion title="Open" defaultOpen="true">
<Accordion title="Open" defaultOpen={true}>
```

## Mistakes

An icon, color or type that does not exist stops the build with the name of the file:

```text
features/draft-example.md: Unknown icon "rockett"
```

To show a tag as text, put it into backticks: `<Card>`.
