import 'dart:async';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_ui/arcane_ui.dart';

import '../look.dart';
import 'icons.dart';
import 'scope.dart';

/// The search field with the pages that it finds.
class SearchBox extends StatefulWidget {
  /// The id of the field.
  final String id;
  final BoxStyle style;

  const SearchBox({required this.id, required this.style, super.key});

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  /// Time for a press on a result to arrive after the field loses the focus.
  static const Duration _pressTime = Duration(milliseconds: 150);

  late ReaderScope _scope;
  late PageWindow _window;
  Timer? _closing;

  /// Null until the reader enters the field.
  List<SearchEntry>? _index;
  String _query = '';

  /// Null while the list is closed.
  List<SearchEntry>? _results;
  int _selected = -1;
  bool _inField = false;

  String get _listId => '${widget.id}-results';
  String _optionId(int index) => '$_listId-$index';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = ReaderScope.of(context);
    _window = PageWindow.of(context);
  }

  @override
  void dispose() {
    _closing?.cancel();
    super.dispose();
  }

  void _search(String query) => setState(() {
    _query = query;
    _selected = -1;
    _results = query.trim().length < minimumQueryLength
        ? null
        : searchEntries(_index ?? _scope.book.searchIndex, query);
  });

  void _hide() {
    if (_results != null) setState(() => _results = null);
  }

  void _onFocus(bool focused) {
    _closing?.cancel();
    if (!focused) {
      _closing = Timer(_pressTime, _hide);
      return;
    }
    if (_index == null) unawaited(_load());
    _search(_query);
  }

  Future<void> _load() async {
    final List<SearchEntry> index;
    try {
      index = await _scope.library.searchIndex();
    } on Exception {
      // Search goes on with the titles and descriptions of the navigation.
      return;
    }
    if (!mounted) return;
    _index = index;
    if (_results != null) _search(_query);
  }

  void _select(int index) {
    if (index == _selected) return;
    setState(() => _selected = index);
    if (index >= 0) {
      _window.afterBuild(() => _window.reveal(_optionId(index), nearest: true));
    }
  }

  void _follow(SearchEntry entry) {
    _hide();
    _window.open(_scope.site.addressOf(entry.route));
  }

  bool _onKey(KeyPress press) {
    final List<SearchEntry>? results = _results;
    if (press.key == BoxKey.escape) {
      if (results != null) {
        _hide();
        if (!_inField) _window.focus(widget.id);
      } else if (_query.isNotEmpty) {
        _search('');
      }
      return true;
    }
    if (results == null) return false;
    switch (press.key) {
      case BoxKey.arrowDown:
        if (_selected < results.length - 1) _select(_selected + 1);
        return true;
      case BoxKey.arrowUp:
        if (_selected >= 0) _select(_selected - 1);
        return true;
      case BoxKey.enter:
        if (results.isNotEmpty) _follow(results[_selected < 0 ? 0 : _selected]);
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final LexiconLook look = _scope.look;
    final List<SearchEntry>? results = _results;
    return StyledBox(
      styles: <BoxStyle>[widget.style],
      onFocus: _onFocus,
      onKey: _onKey,
      onTapOutside: _hide,
      children: <Widget>[
        StyledBox(
          styles: <BoxStyle>[look.searchFrame],
          children: <Widget>[
            StyledField(
              id: widget.id,
              value: _query,
              placeholder: 'Search docs...',
              autocomplete: 'off',
              semantics: BoxSemantics(
                role: BoxRole.combobox,
                label: 'Search documentation',
                expanded: results != null,
                controls: results == null ? null : _listId,
                activeChild: _selected < 0 ? null : _optionId(_selected),
              ),
              styles: <BoxStyle>[look.searchField],
              placeholderStyle: look.searchHint,
              onChanged: _search,
              onFocus: (bool focused) => _inField = focused,
            ),
            StyledBox(
              styles: <BoxStyle>[look.searchIcon],
              children: const <Widget>[ReaderIcon(ArcaneIcon.search)],
            ),
          ],
        ),
        if (results != null)
          StyledBox(
            id: _listId,
            semantics: const BoxSemantics(
              role: BoxRole.listbox,
              label: 'Search results',
            ),
            styles: <BoxStyle>[look.searchResults],
            children: results.isEmpty
                ? <Widget>[
                    StyledBox(
                      semantics: const BoxSemantics(role: BoxRole.status),
                      styles: <BoxStyle>[look.noResults],
                      children: const <Widget>[TextRun('No results found')],
                    ),
                  ]
                : <Widget>[
                    for (final (int index, SearchEntry entry)
                        in results.indexed)
                      _result(look, index, entry, results.length),
                  ],
          ),
      ],
    );
  }

  Widget _result(LexiconLook look, int index, SearchEntry entry, int count) =>
      StyledBox(
        key: ValueKey<String>(entry.route),
        tag: BoxTag.a,
        id: _optionId(index),
        href: _scope.site.addressOf(entry.route),
        groups: const <String>[LookGroups.result],
        semantics: BoxSemantics(
          role: BoxRole.option,
          selected: index == _selected,
        ),
        styles: <BoxStyle>[
          look.searchResult,
          if (index == count - 1) look.lastResult,
        ],
        onTap: _hide,
        onHover: (bool hovered) {
          if (hovered) _select(index);
        },
        children: <Widget>[
          StyledBox.text(
            entry.title,
            tag: BoxTag.div,
            styles: <BoxStyle>[look.resultTitle],
          ),
          StyledBox.text(
            entry.category,
            tag: BoxTag.div,
            styles: <BoxStyle>[look.resultSection],
          ),
          if (entry.description case final String description
              when description.isNotEmpty)
            StyledBox.text(
              description,
              tag: BoxTag.div,
              styles: <BoxStyle>[look.resultText],
            ),
        ],
      );
}
