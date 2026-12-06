import 'package:a11y_lints/src/catalog.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';

import 'flutter_stubs.dart';

/// The import that test sources start with.
const String flutterImport = "import 'package:flutter/material.dart';\n\n";

/// A base class for rule tests, with Flutter stubs and helpers to locate
/// expected diagnostics and to apply quick fixes.
abstract class A11yRuleTest extends AnalysisRuleTest {
  /// Creates the rule under test.
  AbstractAnalysisRule createRule();

  @override
  void setUp() {
    rule = createRule();
    addFlutterStubs(this);
    super.setUp();
  }

  /// Asserts that analyzing [code] reports exactly the [expected]
  /// diagnostics of the rule under test.
  Future<void> assertLints(String code, List<At> expected) =>
      assertDiagnostics(code, [
        for (var at in expected)
          lint(
            at.offsetIn(code),
            at.text.length,
            messageContainsAll: [?at.message],
            correctionContains: at.correction,
          ),
      ]);

  /// Applies [fix] to the [index]th diagnostic of the rule under test, in
  /// source order, in the code analyzed by the last `assertDiagnostics` call.
  ///
  /// Returns the fixed code, or `null` if the fix wasn't offered.
  Future<String?> applyFix(FixGenerator fix, {int index = 0}) async {
    var unit = result;
    var codes = rule.diagnosticCodes;
    var diagnostics = [
      for (var diagnostic in unit.diagnostics)
        if (codes.contains(diagnostic.diagnosticCode)) diagnostic,
    ]..sort((a, b) => a.offset.compareTo(b.offset));
    if (index >= diagnostics.length) {
      fail('Expected ${index + 1} diagnostics, found ${diagnostics.length}.');
    }
    var diagnostic = diagnostics[index];

    var library = await unit.session.getResolvedLibrary(unit.path);
    if (library is! ResolvedLibraryResult) {
      fail('Could not resolve the library of ${unit.path}.');
    }
    var context = CorrectionProducerContext.createResolved(
      libraryResult: library,
      unitResult: unit,
      diagnostic: diagnostic,
      selectionOffset: diagnostic.offset,
      selectionLength: diagnostic.length,
    );
    var builder = ChangeBuilder(session: unit.session);
    await fix(context: context).compute(builder);

    var edits = builder.sourceChange.getFileEdit(unit.path)?.edits;
    if (edits == null || edits.isEmpty) {
      return null;
    }
    return SourceEdit.applySequence(unit.content, edits);
  }
}

/// The location of an expected diagnostic: the [occurrence]th (counting from
/// 0) occurrence of [text] in the test code, spanning [text].
final class At {
  At(this.text, {this.occurrence = 0, this.message, this.correction});

  /// The highlighted text.
  final String text;

  /// Which occurrence of [text] is highlighted.
  final int occurrence;

  /// Text that the diagnostic message must contain.
  final Pattern? message;

  /// Text that the diagnostic's correction message must contain.
  final Pattern? correction;

  /// The offset of this location in [code].
  int offsetIn(String code) {
    var offset = -1;
    for (var i = 0; i <= occurrence; i++) {
      offset = code.indexOf(text, offset + 1);
      if (offset < 0) {
        throw ArgumentError.value(
          text,
          'text',
          'occurs fewer than ${occurrence + 1} times in the test code',
        );
      }
    }
    return offset;
  }
}
