import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/flutter_names.dart';
import 'package:a11y_lints/src/util/guard.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports `MaterialTapTargetSize.shrinkWrap`, which removes the padding that
/// makes Material controls' tap targets 48×48.
///
/// WCAG 2.5.8 Target Size (Minimum) (level AA) and the Android guideline.
class ShrinkWrappedTapTarget extends A11yRule {
  ShrinkWrappedTapTarget()
    : super(
        name: 'shrink_wrapped_tap_target',
        description:
            "Don't shrink-wrap Material tap targets below 48×48 logical "
            'pixels.',
      );

  static const LintCode code = LintCode(
    'shrink_wrapped_tap_target',
    "'MaterialTapTargetSize.shrinkWrap' shrinks tap targets below the 48×48 "
        'minimum.',
    correctionMessage:
        "Try 'MaterialTapTargetSize.padded', which keeps the visual size and "
        'pads the tappable area.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    var visitor = _Visitor(this);
    registry
      ..addDotShorthandPropertyAccess(this, visitor)
      ..addPrefixedIdentifier(this, visitor)
      ..addPropertyAccess(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final ShrinkWrappedTapTarget rule;

  @override
  void visitDotShorthandPropertyAccess(DotShorthandPropertyAccess node) =>
      guard(() => _check(node, node.propertyName));

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) =>
      guard(() => _check(node, node.identifier));

  @override
  void visitPropertyAccess(PropertyAccess node) =>
      guard(() => _check(node, node.propertyName));

  /// Reports the value when it configures a widget or theme, but not when it
  /// is compared or matched, as in `case MaterialTapTargetSize.shrinkWrap:`.
  ///
  /// Selection list tiles such as `CheckboxListTile` are skipped: the whole
  /// tile is the tap target, and Flutter shrink-wraps their control by
  /// default.
  void _check(Expression node, SimpleIdentifier name) {
    if (name.name != 'shrinkWrap' ||
        !isClassType(node.staticType, 'MaterialTapTargetSize') ||
        !isNamedArgumentValue(node) ||
        _configuresSelectionListTile(node)) {
      return;
    }
    rule.reportAtNode(node);
  }

  static bool _configuresSelectionListTile(Expression node) {
    var call = enclosingWidget(node)?.call;
    return call != null && call.isFlutterClassIn(selectionListTiles);
  }
}
