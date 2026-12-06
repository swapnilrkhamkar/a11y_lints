import 'dart:io';

import 'package:a11y_lints/src/catalog.dart';
import 'package:analyzer/error/error.dart';
import 'package:test/test.dart';

/// Checks that the rule catalog, the docs and the example stay consistent as
/// rules are added.
void main() {
  var entries = [
    for (var entry in ruleCatalog) (entry: entry, rule: entry.create()),
  ];

  test('rule names are unique snake_case', () {
    var names = [for (var e in entries) e.rule.name];
    expect(names.toSet(), hasLength(names.length));
    for (var name in names) {
      expect(name, matches(RegExp(r'^[a-z]+(_[a-z]+)*$')));
    }
  });

  test('every code is named like its rule and has a unique id', () {
    var uniqueNames = <String>{};
    for (var (:entry, :rule) in entries) {
      expect(rule.diagnosticCodes, isNotEmpty, reason: rule.name);
      for (var code in rule.diagnosticCodes) {
        // Sharing the rule's name lets one setting or ignore comment cover
        // every message of the rule.
        expect(code.lowerCaseName, rule.name);
        expect(
          uniqueNames.add(code.lowerCaseUniqueName),
          isTrue,
          reason: code.lowerCaseUniqueName,
        );
      }
      expect(entry.fixes.toSet(), hasLength(entry.fixes.length));
    }
  });

  test('on-by-default rules are warnings, opt-in rules are infos', () {
    for (var (:entry, :rule) in entries) {
      for (var code in rule.diagnosticCodes) {
        expect(
          code.severity,
          entry.enabledByDefault
              ? DiagnosticSeverity.WARNING
              : DiagnosticSeverity.INFO,
          reason: code.lowerCaseUniqueName,
        );
      }
    }
  });

  test('messages follow the Dart diagnostic message style', () {
    for (var (entry: _, :rule) in entries) {
      for (var code in rule.diagnosticCodes) {
        var reason = code.lowerCaseUniqueName;
        expect(code.problemMessage, endsWith('.'), reason: reason);
        var correction = code.correctionMessage;
        expect(correction, isNotNull, reason: reason);
        expect(correction, startsWith('Try '), reason: reason);
        expect(correction, endsWith('.'), reason: reason);
      }
      expect(rule.description, endsWith('.'), reason: rule.name);
    }
  });

  test('every rule has a documentation page that names its WCAG basis', () {
    for (var (entry: _, :rule) in entries) {
      var page = File('doc/rules/${rule.name}.md');
      expect(page.existsSync(), isTrue, reason: page.path);
      var text = page.readAsStringSync();
      expect(text, contains('# ${rule.name}'), reason: page.path);
      expect(text, contains('WCAG'), reason: page.path);
    }
  });

  test('the README lists every rule', () {
    var readme = File('README.md').readAsStringSync();
    for (var (entry: _, :rule) in entries) {
      expect(readme, contains('`${rule.name}`'), reason: rule.name);
    }
  });

  test('the example enables every opt-in rule', () {
    var options = File('example/analysis_options.yaml').readAsStringSync();
    for (var (:entry, :rule) in entries) {
      if (!entry.enabledByDefault) {
        expect(options, contains('${rule.name}: true'), reason: rule.name);
      }
    }
  });
}
