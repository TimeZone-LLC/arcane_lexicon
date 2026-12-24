---
title: Icons
description: The names of all icons
icon: component
order: 4
---

The icons are from [Lucide](https://lucide.dev/icons). A page names its own in the frontmatter:

```yaml
---
title: My page
icon: rocket
---
```

A section names one in its `_section.json5`:

```json5
{
  title: 'Guide',
  icon: 'book',
}
```

The sidebar shows both. `sidebarIcons: false` in the [site](/reference/site) leaves them out.

Components such as `<Card>` have an `icon` attribute, and `<Icon>` puts one into a line of text:

```html
<Card title="First steps" icon="rocket" />

Press <Icon name="save" size="sm" /> to save.
```

The sizes are `xs`, `sm`, `md`, `lg`, `xl` and `xl2`, from 12 to 48 pixels. Without a size it is `md`.

## Unknown names

A name that is not on this page stops the build with the name of the file.

## Files

| Icon | Name |
|:----:|------|
| <Icon name="file-text" size="sm" /> | `file-text` |
| <Icon name="file" size="sm" /> | `file` |
| <Icon name="book" size="sm" /> | `book` |
| <Icon name="book-open" size="sm" /> | `book-open` |
| <Icon name="notebook" size="sm" /> | `notebook` |
| <Icon name="scroll" size="sm" /> | `scroll` |
| <Icon name="folder" size="sm" /> | `folder` |
| <Icon name="folder-open" size="sm" /> | `folder-open` |
| <Icon name="folder-closed" size="sm" /> | `folder-closed` |
| <Icon name="archive" size="sm" /> | `archive` |
| <Icon name="package" size="sm" /> | `package` |
| <Icon name="box" size="sm" /> | `box` |
| <Icon name="clipboard" size="sm" /> | `clipboard` |
| <Icon name="bookmark" size="sm" /> | `bookmark` |
| <Icon name="tag" size="sm" /> | `tag` |
| <Icon name="tags" size="sm" /> | `tags` |
| <Icon name="film" size="sm" /> | `film` |

## Places

| Icon | Name |
|:----:|------|
| <Icon name="home" size="sm" /> | `home` |
| <Icon name="compass" size="sm" /> | `compass` |
| <Icon name="map" size="sm" /> | `map` |
| <Icon name="map-pin" size="sm" /> | `map-pin` |
| <Icon name="navigation" size="sm" /> | `navigation` |
| <Icon name="globe" size="sm" /> | `globe` |
| <Icon name="building" size="sm" /> | `building` |
| <Icon name="building-2" size="sm" /> | `building-2` |
| <Icon name="flag" size="sm" /> | `flag` |

## Servers

| Icon | Name |
|:----:|------|
| <Icon name="server" size="sm" /> | `server` |
| <Icon name="database" size="sm" /> | `database` |
| <Icon name="hard-drive" size="sm" /> | `hard-drive` |
| <Icon name="cpu" size="sm" /> | `cpu` |
| <Icon name="cloud" size="sm" /> | `cloud` |
| <Icon name="network" size="sm" /> | `network` |
| <Icon name="wifi" size="sm" /> | `wifi` |
| <Icon name="monitor" size="sm" /> | `monitor` |
| <Icon name="laptop" size="sm" /> | `laptop` |
| <Icon name="container" size="sm" /> | `container` |

## Security

| Icon | Name |
|:----:|------|
| <Icon name="shield" size="sm" /> | `shield` |
| <Icon name="shield-check" size="sm" /> | `shield-check` |
| <Icon name="shield-alert" size="sm" /> | `shield-alert` |
| <Icon name="lock" size="sm" /> | `lock` |
| <Icon name="unlock" size="sm" /> | `unlock` |
| <Icon name="key" size="sm" /> | `key`, `key-round` |
| <Icon name="scan" size="sm" /> | `scan` |

## Tools

| Icon | Name |
|:----:|------|
| <Icon name="settings" size="sm" /> | `settings` |
| <Icon name="settings-2" size="sm" /> | `settings-2` |
| <Icon name="sliders" size="sm" /> | `sliders`, `sliders-horizontal` |
| <Icon name="wrench" size="sm" /> | `wrench` |
| <Icon name="hammer" size="sm" /> | `hammer` |
| <Icon name="terminal" size="sm" /> | `terminal` |
| <Icon name="code" size="sm" /> | `code` |
| <Icon name="braces" size="sm" /> | `braces` |
| <Icon name="brackets" size="sm" /> | `brackets` |
| <Icon name="keyboard" size="sm" /> | `keyboard` |
| <Icon name="type" size="sm" /> | `type` |
| <Icon name="palette" size="sm" /> | `palette` |
| <Icon name="puzzle" size="sm" /> | `puzzle` |
| <Icon name="component" size="sm" /> | `component` |

## People and messages

| Icon | Name |
|:----:|------|
| <Icon name="user" size="sm" /> | `user` |
| <Icon name="users" size="sm" /> | `users` |
| <Icon name="user-plus" size="sm" /> | `user-plus` |
| <Icon name="user-check" size="sm" /> | `user-check` |
| <Icon name="user-cog" size="sm" /> | `user-cog` |
| <Icon name="mail" size="sm" /> | `mail` |
| <Icon name="message-circle" size="sm" /> | `message-circle`, `discord` |
| <Icon name="message-square" size="sm" /> | `message-square` |
| <Icon name="headphones" size="sm" /> | `headphones` |
| <Icon name="phone" size="sm" /> | `phone` |
| <Icon name="bell" size="sm" /> | `bell` |
| <Icon name="life-buoy" size="sm" /> | `life-buoy` |
| <Icon name="github" size="sm" /> | `github` |

## Status

| Icon | Name |
|:----:|------|
| <Icon name="info" size="sm" /> | `info`, `note` |
| <Icon name="circle-alert" size="sm" /> | `circle-alert`, `alert-circle`, `important` |
| <Icon name="triangle-alert" size="sm" /> | `triangle-alert`, `alert-triangle`, `warning` |
| <Icon name="octagon-alert" size="sm" /> | `octagon-alert`, `caution` |
| <Icon name="help" size="sm" /> | `help`, `help-circle` |
| <Icon name="check" size="sm" /> | `check` |
| <Icon name="check-circle" size="sm" /> | `check-circle` |
| <Icon name="x" size="sm" /> | `x` |
| <Icon name="x-circle" size="sm" /> | `x-circle` |
| <Icon name="lightbulb" size="sm" /> | `lightbulb`, `tip` |
| <Icon name="activity" size="sm" /> | `activity` |
| <Icon name="gauge" size="sm" /> | `gauge` |
| <Icon name="clock" size="sm" /> | `clock` |
| <Icon name="timer" size="sm" /> | `timer` |
| <Icon name="calendar" size="sm" /> | `calendar` |
| <Icon name="loader" size="sm" /> | `loader` |
| <Icon name="star" size="sm" /> | `star` |
| <Icon name="heart" size="sm" /> | `heart` |

## Charts and layout

| Icon | Name |
|:----:|------|
| <Icon name="bar-chart" size="sm" /> | `bar-chart` |
| <Icon name="line-chart" size="sm" /> | `line-chart` |
| <Icon name="pie-chart" size="sm" /> | `pie-chart` |
| <Icon name="table" size="sm" /> | `table` |
| <Icon name="grid" size="sm" /> | `grid` |
| <Icon name="layout" size="sm" /> | `layout` |
| <Icon name="layout-dashboard" size="sm" /> | `layout-dashboard` |
| <Icon name="columns" size="sm" /> | `columns` |
| <Icon name="panel" size="sm" /> | `panel` |
| <Icon name="frame" size="sm" /> | `frame` |
| <Icon name="layers" size="sm" /> | `layers` |

## Money

| Icon | Name |
|:----:|------|
| <Icon name="credit-card" size="sm" /> | `credit-card` |
| <Icon name="dollar-sign" size="sm" /> | `dollar-sign` |
| <Icon name="receipt" size="sm" /> | `receipt` |
| <Icon name="wallet" size="sm" /> | `wallet` |
| <Icon name="coins" size="sm" /> | `coins` |
| <Icon name="banknote" size="sm" /> | `banknote` |

## Actions

| Icon | Name |
|:----:|------|
| <Icon name="rocket" size="sm" /> | `rocket` |
| <Icon name="zap" size="sm" /> | `zap` |
| <Icon name="play" size="sm" /> | `play` |
| <Icon name="power" size="sm" /> | `power` |
| <Icon name="download" size="sm" /> | `download` |
| <Icon name="upload" size="sm" /> | `upload` |
| <Icon name="copy" size="sm" /> | `copy` |
| <Icon name="trash" size="sm" /> | `trash` |
| <Icon name="trash-2" size="sm" /> | `trash-2` |
| <Icon name="edit" size="sm" /> | `edit` |
| <Icon name="pencil" size="sm" /> | `pencil` |
| <Icon name="save" size="sm" /> | `save` |
| <Icon name="plus" size="sm" /> | `plus` |
| <Icon name="minus" size="sm" /> | `minus` |
| <Icon name="search" size="sm" /> | `search` |
| <Icon name="filter" size="sm" /> | `filter` |
| <Icon name="eye" size="sm" /> | `eye` |
| <Icon name="eye-off" size="sm" /> | `eye-off` |
| <Icon name="refresh-cw" size="sm" /> | `refresh-cw` |
| <Icon name="rotate-cw" size="sm" /> | `rotate-cw` |
| <Icon name="rotate-ccw" size="sm" /> | `rotate-ccw` |
| <Icon name="repeat" size="sm" /> | `repeat` |
| <Icon name="link" size="sm" /> | `link` |
| <Icon name="external-link" size="sm" /> | `external-link` |

## Arrows

| Icon | Name |
|:----:|------|
| <Icon name="arrow-right" size="sm" /> | `arrow-right` |
| <Icon name="arrow-left" size="sm" /> | `arrow-left` |
| <Icon name="arrow-up" size="sm" /> | `arrow-up` |
| <Icon name="arrow-down" size="sm" /> | `arrow-down` |
| <Icon name="arrow-up-down" size="sm" /> | `arrow-up-down` |
| <Icon name="chevron-right" size="sm" /> | `chevron-right` |
| <Icon name="chevron-left" size="sm" /> | `chevron-left` |
| <Icon name="chevron-up" size="sm" /> | `chevron-up` |
| <Icon name="chevron-down" size="sm" /> | `chevron-down` |

## Power and light

| Icon | Name |
|:----:|------|
| <Icon name="battery" size="sm" /> | `battery` |
| <Icon name="plug" size="sm" /> | `plug` |
| <Icon name="plug-zap" size="sm" /> | `plug-zap` |
| <Icon name="sun" size="sm" /> | `sun` |
| <Icon name="moon" size="sm" /> | `moon` |
