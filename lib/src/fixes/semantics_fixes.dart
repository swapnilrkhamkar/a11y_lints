/// Quick fixes that stop hiding controls from assistive technologies.
library;

import 'package:a11y_lints/src/fixes/fix_base.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Replaces `ExcludeSemantics(child: x)` with `x`.
class RemoveExcludeSemantics extends A11yFix {
  RemoveExcludeSemantics({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.removeExcludeSemantics',
    DartFixKindPriority.standard,
    "Remove the 'ExcludeSemantics' wrapper",
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var call = diagnosedCall();
    if (call == null || !call.isFlutterClass('ExcludeSemantics')) {
      return null;
    }
    var child = call.argument('child');
    if (child == null) {
      return null;
    }
    // Move the child out one level, keeping its relative indentation.
    var text = utils.replaceSourceIndent(
      utils.getNodeText(child),
      utils.getLinePrefix(child.offset),
      utils.getLinePrefix(call.node.offset),
    );
    return [Replace(range.node(call.node), text)];
  }
}

/// Removes `excludeSemantics: true` from a `Semantics`.
class RemoveExcludeSemanticsArgument extends A11yFix {
  RemoveExcludeSemanticsArgument({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.removeExcludeSemanticsArgument',
    DartFixKindPriority.standard,
    "Remove 'excludeSemantics: true'",
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var call = diagnosedCall();
    if (call == null || !call.isFlutterClass('Semantics')) {
      return null;
    }
    var argument = call.namedArgument('excludeSemantics');
    if (argument == null) {
      return null;
    }
    return [Delete(range.nodeInList(call.argumentList.arguments, argument))];
  }
}
