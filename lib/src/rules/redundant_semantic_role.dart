import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/flutter_names.dart';
import 'package:a11y_lints/src/util/roles.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';

/// Reports labels that repeat the role that screen readers announce anyway,
/// such as a tooltip of "Close button", which is read as "Close button,
/// button".
///
/// Best practice supporting WCAG 4.1.2 Name, Role, Value.
class RedundantSemanticRole extends A11yRule {
  RedundantSemanticRole()
    : super(
        name: 'redundant_semantic_role',
        description:
            "Labels shouldn't repeat the role that screen readers announce.",
      );

  static const LintCode code = LintCode(
    'redundant_semantic_role',
    "The label '{0}' repeats the role ('{1}') that screen readers already "
        'announce.',
    correctionMessage: "Try removing '{1}' from the label.",
  );

  static final Set<String> _labeled = {
    'FloatingActionButton',
    'IconButton',
    'Semantics',
    ...imageLabelParameters.keys,
    svgPictureClass,
  };

  /// The label arguments to check.
  static final Set<String> _labelArguments = {
    'label',
    'tooltip',
    ...imageLabelParameters.values,
    svgLabelParameter,
  };

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_labeled, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    for (var argument in call.argumentList.arguments) {
      if (argument is! NamedArgument ||
          !_labelArguments.contains(argument.name.lexeme)) {
        continue;
      }
      var role = roleOfLabel(call, argument.name.lexeme);
      var value = argument.argumentExpression.unParenthesized;
      if (role == null || value is! StringLiteral) {
        continue;
      }
      var label = value.stringValue;
      var word = label == null ? null : redundantRoleWord(label, role);
      if (label != null && word != null) {
        reportAtNode(value, arguments: [label.trim(), word]);
      }
    }
  }
}
