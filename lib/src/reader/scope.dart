import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../library.dart';
import '../look.dart';
import '../site.dart';

/// The page on screen and the site that it belongs to.
final class ReaderScope extends InheritedWidget {
  final LexiconSite site;
  final LexiconLibrary library;
  final LexiconPage page;

  const ReaderScope({
    required this.site,
    required this.library,
    required this.page,
    required super.child,
    super.key,
  });

  static ReaderScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReaderScope>()!;

  LexiconLook get look => site.look;
  LexiconBook get book => library.book;

  /// The address of a place on the page.
  String placeOf(String id) => site.addressOf(page.route, id);

  /// The address that a link in the text of the page leads to.
  String linkTo(String href) {
    final LexiconPage? target = book.resolve(
      page,
      href,
      basePath: site.basePath,
    );
    if (target == null) return href;
    final String address = site.addressOf(target.route);
    final String place = Uri.parse(href).fragment;
    return place.isEmpty ? address : '$address#$place';
  }

  /// The address of a picture in the text of the page.
  String pictureAt(String source) =>
      source.startsWith('/') && !source.startsWith('//')
      ? '${site.basePath}$source'
      : source;

  @override
  bool updateShouldNotify(ReaderScope oldWidget) =>
      page != oldWidget.page ||
      site != oldWidget.site ||
      library != oldWidget.library;
}

/// The ids that the parts of a reader find each other by. No heading of a page
/// has a colon in its id.
abstract final class ReaderIds {
  static const String topBar = 'reader:top-bar';
  static const String menuButton = 'reader:menu-button';
  static const String sidebar = 'reader:sidebar';
  static const String nav = 'reader:nav';
  static const String currentLink = 'reader:current-link';
  static const String main = 'reader:main';
  static const String title = 'reader:title';
  static const String contents = 'reader:contents';
  static const String search = 'reader:search';
  static const String drawerSearch = 'reader:drawer-search';
}
