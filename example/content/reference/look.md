---
title: Look
description: Colors, fonts and single styles
icon: palette
order: 2
---

A `LexiconLook` holds the style of every part of a page. Colors and fonts are enough for most sites:

```dart
LexiconLook(
  colors: const LexiconColors(
    page: Color(0xFFFBF9F4),
    surface: Color(0xFFF2EEE5),
    raised: Color(0xFFE9E3D6),
    line: Color(0xFFDDD6C7),
    lineStrong: Color(0xFFB9B09E),
    controlLine: Color(0xFF857E72),
    text: Color(0xFF1F1B16),
    muted: Color(0xFF5F5A52),
    accent: Color(0xFFB23A2A),
    accentText: Color(0xFF9B2C1F),
    selection: Color(0xFFF0D5C8),
    success: Color(0xFF2F6B3A),
    warning: Color(0xFF7A4B00),
    danger: Color(0xFFA32018),
  ),
  fonts: const LexiconFonts(
    body: <String>['Charter', 'serif'],
    heading: <String>['Charter', 'serif'],
  ),
  corners: const BoxCorners.all(Length.px(3)),
  dark: false,
)
```

These are the values of this website.

## Colors

| Color | Used for |
|-------|----------|
| `page` | The background of the page |
| `surface` | Cards, controls, code and the current entry of a list |
| `raised` | Popups, and surfaces under the pointer |
| `line`, `lineStrong` | Lines between parts, and the frames of cards |
| `controlLine` | The frame of the search field and the icon buttons |
| `text`, `muted` | Text, and text of less weight |
| `accent` | Focus rings, marks and the scrollbar |
| `accentText` | Links and other text in the accent color |
| `selection` | The background of selected text |
| `success`, `danger` | Badges, banners, request methods and required fields |
| `warning` | The same, and the titles of warnings |
| `scrim` | Covers the page behind the open sidebar of a small screen |
| `shadow` | The shadow of popups |

## Fonts

`body`, `heading`, `mono` and `icons` are lists of font families, the first available one wins. `field` is for the search field and follows `body` if it is left out. Load web fonts in `styles.css`.

## Single styles

Each part of the page has a style that a subclass can replace. This one gives the pages of a site a wider column:

```dart
class WideLook extends LexiconLook {
  WideLook({required super.colors, required super.fonts});

  @override
  BoxStyle get prose =>
      super.prose.under(const BoxStyle(maxWidth: Length.rem(56)));
}
```
