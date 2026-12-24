---
title: Code blocks
description: Highlighted code with a copy button
icon: code
order: 3
---

Lexicon highlights code when it builds the site, so the colors are there without a script. The button in the corner of a block copies its code.

## Dart

```dart
class Greeting extends StatelessWidget {
  final String name;

  const Greeting(this.name, {super.key});

  @override
  Widget build(BuildContext context) => StyledBox.text('Hello, $name');
}
```

## JavaScript

```javascript
function greet(name) {
  console.log(`Hello, ${name}!`);
  return { greeting: `Hello, ${name}!` };
}
```

## YAML

```yaml
dependencies:
  arcane_lexicon: ^5.0.0
```

## Bash

```bash
cd my_docs && dart run arcane_lexicon serve
```

## JSON

```json
{
  "title": "Guide",
  "order": 1,
  "collapsed": false
}
```

## Languages

Bash, CSS, Dart, HTML, INI, JavaScript, JSON, Markdown, properties, TOML, TypeScript, XML and YAML. Code in other languages stays plain.
