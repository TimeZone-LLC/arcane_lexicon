import '../model/inline.dart';
import 'icon_names.dart';

/// Trimmed attributes of a component tag, with the conversions authors rely
/// on, such as `cols={3}` or a bare `required`.
extension type Attributes(Map<String, String> _values) {
  String? operator [](String name) => _values[name]?.trim();

  bool has(String name) => _values.containsKey(name);

  String? nonEmpty(String name) {
    final String? value = this[name];
    return value == null || value.isEmpty ? null : value;
  }

  /// The letter for the icon that the author names.
  String? get icon => switch (nonEmpty('icon')) {
    final String name => iconNamed(name),
    null => null,
  };

  Tone? tone(String name) {
    final String? value = nonEmpty(name)?.toLowerCase();
    if (value == null) return null;
    return Tone.values.asNameMap()[value] ??
        (throw FormatException(
          'Unknown $name "$value", expected one of '
          '${Tone.values.map((Tone tone) => tone.name).join(', ')}',
        ));
  }

  bool flag(String name) {
    final String? value = this[name]
        ?.replaceAll(RegExp('[{}]'), '')
        .trim()
        .toLowerCase();
    return const <String>{'true', '1', 'yes', ''}.contains(value);
  }

  int integer(
    String name, {
    required int fallback,
    required int min,
    required int max,
  }) {
    final String digits = (this[name] ?? '').replaceAll(RegExp('[^0-9]'), '');
    return (int.tryParse(digits) ?? fallback).clamp(min, max);
  }
}
