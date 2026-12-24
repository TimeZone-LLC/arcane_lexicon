/// Text-level content of a block.
sealed class Inline {
  const Inline();

  /// The visible text without any formatting.
  String get text;

  static String textOf(List<Inline> inlines) =>
      inlines.map((Inline inline) => inline.text).join();
}

final class TextInline extends Inline {
  @override
  final String text;

  const TextInline(this.text);
}

/// Shared base of inlines that only wrap other inlines.
sealed class InlineContainer extends Inline {
  final List<Inline> children;

  const InlineContainer(this.children);

  @override
  String get text => Inline.textOf(children);
}

final class StrongInline extends InlineContainer {
  const StrongInline(super.children);
}

final class EmphasisInline extends InlineContainer {
  const EmphasisInline(super.children);
}

final class StrikethroughInline extends InlineContainer {
  const StrikethroughInline(super.children);
}

final class LinkInline extends InlineContainer {
  final String href;
  final String? title;

  /// Attributes of an HTML link other than its address and title.
  final Map<String, String> attributes;

  const LinkInline(
    super.children, {
    required this.href,
    this.title,
    this.attributes = const <String, String>{},
  });

  bool get isExternal => isExternalHref(href);
}

final class CodeInline extends Inline {
  @override
  final String text;

  /// CSS color shown as a swatch, for code such as `#ff8800`.
  final String? color;

  const CodeInline(this.text, {this.color});
}

final class ImageInline extends Inline {
  final String src;
  final String alt;
  final String? title;

  /// Attributes of an HTML image other than those above, such as `width`.
  final Map<String, String> attributes;

  const ImageInline({
    required this.src,
    this.alt = '',
    this.title,
    this.attributes = const <String, String>{},
  });

  @override
  String get text => '';
}

final class LineBreakInline extends Inline {
  const LineBreakInline();

  @override
  String get text => '';
}

/// An HTML element inside text, such as `sup`, `sub` or `mark`.
final class HtmlInline extends InlineContainer {
  final String tag;
  final Map<String, String> attributes;

  const HtmlInline(
    this.tag,
    super.children, {
    this.attributes = const <String, String>{},
  });
}

final class KbdInline extends Inline {
  final String label;

  const KbdInline(this.label);

  @override
  String get text => label;
}

/// What the color of a badge or a banner says.
enum Tone { info, success, warning, danger }

final class BadgeInline extends InlineContainer {
  /// Null leaves the badge in the color of the text.
  final Tone? tone;

  const BadgeInline(super.children, {this.tone});
}

enum IconInlineSize { xs, sm, md, lg, xl, xl2 }

final class IconInline extends Inline {
  /// A letter of the icon font.
  final String icon;
  final IconInlineSize size;

  const IconInline(this.icon, {this.size = IconInlineSize.md});

  @override
  String get text => '';
}

final class TooltipInline extends InlineContainer {
  final String? tip;

  const TooltipInline(super.children, {this.tip});
}

final class FilePathInline extends Inline {
  final String path;

  /// A letter of the icon font.
  final String icon;

  const FilePathInline(this.path, {required this.icon});

  @override
  String get text => path;
}

/// Whether [href] leaves the site: an absolute URL or an email address.
bool isExternalHref(String href) =>
    href.startsWith('http://') ||
    href.startsWith('https://') ||
    href.startsWith('mailto:') ||
    href.startsWith('//');
