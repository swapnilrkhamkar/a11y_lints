/// Quick fixes for text scaling and tap target sizes.
library;

import 'package:a11y_lints/src/fixes/fix_base.dart';
import 'package:a11y_lints/src/rules/restricted_text_scaling.dart';
import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/tap_targets.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Raises a `maxScaleFactor` below 2.0 to 2.0.
class RaiseMaxScaleFactor extends A11yFix {
  RaiseMaxScaleFactor({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.raiseMaxScaleFactor',
    DartFixKindPriority.standard,
    "Raise 'maxScaleFactor' to 2.0",
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var argument = node.thisOrAncestorOfType<NamedArgument>();
    if (argument == null || argument.name.lexeme != 'maxScaleFactor') {
      return null;
    }
    return [
      Replace(
        range.node(argument.argumentExpression),
        RestrictedTextScaling.requiredScale.toString(),
      ),
    ];
  }
}

/// Raises the too-small literal sizes of a `SizedBox` or a `Container` to the
/// minimum tap target size.
class IncreaseTapTarget extends A11yFix {
  IncreaseTapTarget({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.increaseTapTarget',
    DartFixKindPriority.standard,
    'Increase the size to the minimum tap target',
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var call = diagnosedCall();
    var limit = call == null ? null : analyzeTapTarget(call);
    if (limit == null || limit.raisableValues.isEmpty) {
      return null;
    }
    var minimum = formatNumber(limit.minimum);
    return [
      for (var value in limit.raisableValues)
        Replace(
          range.node(value),
          value is DoubleLiteral ? '$minimum.0' : minimum,
        ),
    ];
  }
}

/// Replaces `MaterialTapTargetSize.shrinkWrap` with
/// `MaterialTapTargetSize.padded`.
class UsePaddedTapTarget extends A11yFix {
  UsePaddedTapTarget({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.usePaddedTapTarget',
    DartFixKindPriority.standard,
    "Use 'MaterialTapTargetSize.padded'",
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var name = switch (node) {
      PrefixedIdentifier(:var identifier) => identifier,
      PropertyAccess(:var propertyName) => propertyName,
      DotShorthandPropertyAccess(:var propertyName) => propertyName,
      _ => null,
    };
    if (name == null || name.name != 'shrinkWrap') {
      return null;
    }
    return [Replace(range.node(name), 'padded')];
  }
}
