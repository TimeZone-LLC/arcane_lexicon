---
title: Minimalism Motion
description: A live example of the Minimalism orbit, entrance, datum, and text components
order: 9
component: AsciiMotion
tags:
  - minimalism
  - motion
  - theming
---

Choose **Minimalism** from the stylesheet menu to see the live example. Pause the
motion or replay the entrance with the controls above. The theme toggle switches
between paper and ink.

## A quiet background

`MinimalismOrbit` draws fine circular lines and moves its children along them. Its
labels stay upright as they travel. Use it for a short introduction or a visual
pause between sections; omit the children for the default character marks.

```dart
MinimalismOrbit(
  children: const <Widget>[Text('Minimalism')],
)
```

## Content entering the page

`MinimalismReveal` brings a heading or a short block into place with a small vertical
movement. A brief delay can separate a heading from its supporting text.

```dart
MinimalismReveal(
  delay: const Duration(milliseconds: 100),
  child: Text('The supporting text follows the heading.'),
)
```

## Labels and rules

Use `MinimalismText` for short labels and `MinimalismDatum` to connect a label to a value.
Body text and headings use the proportional theme font; the small labels use
monospaced type.

```dart
const MinimalismText('Paper / ink / motion')

const MinimalismDatum(
  label: 'Theme',
  value: 'Minimalism',
)
```

## Motion preferences

The components respect `prefers-reduced-motion`. The full text and line work
remain visible without animation. Pass `animated: false` to `MinimalismOrbit`,
`MinimalismReveal`, or `MinimalismDatum` to disable their motion explicitly. For text,
use `MinimalismTextMotion.none`.

See [the stylesheet setup](/reference/theming#minimalismstylesheet) to use Minimalism in
your own documentation site.
