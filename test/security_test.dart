import 'dart:io';

import 'package:test/test.dart';

/// Security invariants of the plugin.
///
/// The plugin runs inside the Dart Analysis Server of every developer who
/// enables it, with that developer's permissions. These tests keep it a pure
/// function of the syntax tree: no file system, network, process or native
/// access, no output, and only Dart-team dependencies.
void main() {
  var sources = {
    for (var file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        file.path: file.readAsStringSync(),
  };

  test('finds the plugin sources', () {
    expect(sources, isNotEmpty);
  });

  test('imports no I/O, process, isolate, mirror or native libraries', () {
    const forbidden = [
      'dart:ffi',
      'dart:html',
      'dart:io',
      'dart:isolate',
      'dart:js_interop',
      'dart:mirrors',
      'package:http/',
      'package:web_socket',
    ];
    sources.forEach((path, source) {
      for (var uri in forbidden) {
        expect(source, isNot(contains("'$uri")), reason: '$path uses $uri');
      }
    });
  });

  test('never prints', () {
    sources.forEach((path, source) {
      expect(source, isNot(matches(RegExp(r'\bprint\('))), reason: path);
    });
  });

  test('depends only on packages published by the Dart team', () {
    var pubspec = File('pubspec.yaml').readAsStringSync();
    expect(_dependencyNames(pubspec, 'dependencies'), [
      'analysis_server_plugin',
      'analyzer',
      'analyzer_plugin',
    ]);
  });

  test('constrains every dependency to one major version', () {
    var pubspec = File('pubspec.yaml').readAsStringSync();
    for (var line in pubspec.split('\n')) {
      var match = RegExp(r"^  ([a-z_]+): '?([^']+)'?$").firstMatch(line);
      if (match == null) {
        continue;
      }
      var constraint = match.group(2)!.trim();
      expect(
        constraint == 'any' ||
            constraint.contains('<') ||
            constraint.startsWith('^'),
        isTrue,
        reason: '${match.group(1)} has an unbounded constraint: $constraint',
      );
    }
  });
}

/// The names of the packages in the top-level [section] of a pubspec.
List<String> _dependencyNames(String pubspec, String section) {
  var names = <String>[];
  var inSection = false;
  for (var line in pubspec.split('\n')) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) {
      continue;
    }
    if (!line.startsWith(' ')) {
      inSection = line.trimRight() == '$section:';
      continue;
    }
    var match = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
    if (inSection && match != null) {
      names.add(match.group(1)!);
    }
  }
  return names;
}
