import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';

/// Reports input decorations that use hint text as the field's only label.
///
/// WCAG 3.3.2 Labels or Instructions and 1.3.1 Info and Relationships
/// (level A).
class HintTextWithoutLabel extends A11yRule {
  HintTextWithoutLabel()
    : super(
        name: 'hint_text_without_label',
        description: 'Text fields need a persistent label, not only hint text.',
      );

  static const LintCode code = LintCode(
    'hint_text_without_label',
    "The input decoration has '{0}' but no label, and hint text disappears "
        'as soon as the user types.',
    correctionMessage:
        "Try using '{1}' instead, so that the label stays visible and screen "
        'readers announce it.',
  );

  static const Set<String> _decorations = {'InputDecoration'};

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_decorations, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    // InputDecoration.collapsed has no label support by design.
    if (!call.isFlutterClass('InputDecoration') ||
        call.constructorName != null) {
      return;
    }
    if (providesLabel(call.argument('labelText')) ||
        _isNonNull(call.argument('label'))) {
      return;
    }
    var hintText = call.namedArgument('hintText');
    if (hintText != null && providesLabel(hintText.argumentExpression)) {
      reportAtNode(hintText, arguments: ['hintText', 'labelText']);
      return;
    }
    var hint = call.namedArgument('hint');
    if (hint != null && _isNonNull(hint.argumentExpression)) {
      reportAtNode(hint, arguments: ['hint', 'label']);
    }
  }

  static bool _isNonNull(Expression? expression) =>
      expression != null && expression.unParenthesized is! NullLiteral;
}
