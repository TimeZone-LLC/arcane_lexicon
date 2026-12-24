import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

final RegExp _directive = RegExp(
  "^(?:import|export|part) '([^']+)'",
  multiLine: true,
);

/// The files and packages that [file] and everything it names need.
Set<String> _needs(String file, [Set<String>? found]) {
  final Set<String> all = found ?? <String>{};
  if (!all.add(file)) return all;
  for (final RegExpMatch match in _directive.allMatches(
    File(file).readAsStringSync(),
  )) {
    final String target = match.group(1)!;
    if (target.contains(':')) {
      all.add(target);
    } else {
      _needs(p.normalize(p.join(p.dirname(file), target)), all);
    }
  }
  return all;
}

void main() {
  test('an application ships neither the compiler nor its packages', () {
    final Set<String> needs = _needs('lib/arcane_lexicon_core.dart');
    expect(needs, contains('lib/src/model/block.dart'));
    expect(
      needs.where(
        (String name) =>
            name.startsWith('package:') || name.startsWith('lib/src/compiler/'),
      ),
      isEmpty,
    );
    expect(
      _needs('lib/compiler.dart'),
      contains('lib/src/compiler/highlight/highlight.dart'),
    );
  });
}
