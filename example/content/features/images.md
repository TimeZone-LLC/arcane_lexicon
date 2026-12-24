---
title: Images
description: Pictures, their size and captions
icon: frame
order: 8
---

Put the file into the `web/` folder and write its path from there, with a slash at the start:

```markdown
![A book with two pages of text](/images/book.svg)
```

![A book with two pages of text](/images/book.svg)

The text in the brackets is for people who cannot see the picture. Leave it empty for a decoration.

A path also works on a site in a folder of its host, such as `/docs`. Browsers load a picture when the reader gets close to it.

## Size

A picture is as large as its file, but never wider than the text. The HTML tag sets a size in pixels:

```markdown
<img src="/images/book.svg" alt="A book" width="80" height="60">
```

<img src="/images/book.svg" alt="A book" width="80" height="60">

With a size the text does not move when the picture appears.

## Captions

```html
<Frame label="Figure 1" caption="An open book">

![A book with two pages of text](/images/book.svg)

</Frame>
```

<Frame label="Figure 1" caption="An open book">

![A book with two pages of text](/images/book.svg)

</Frame>
