import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';

/// Reports `ExcludeSemantics`, and `Semantics(excludeSemantics: true)`, that
/// hide an interactive control from assistive technologies.
///
/// WCAG 4.1.2 Name, Role, Value and 2.1.1 Keyboard (level A).
class ExcludedInteractiveSemantics extends A11yRule {
  ExcludedInteractiveSemantics()
    : super(
        name: 'excluded_interactive_semantics',
        description:
            'Interactive controls must not be removed from the semantics '
            'tree.',
      );

  static const LintCode code = LintCode(
    'excluded_interactive_semantics',
    'The {0} hides the {1} below it from screen readers and other assistive '
        'technologies.',
    correctionMessage: 'Try {2}.',
    severity: DiagnosticSeverity.WARNING,
  );

  static const Set<String> _excluders = {'ExcludeSemantics', 'Semantics'};

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_excluders, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    if (!call.isFlutter) {
      return;
    }
    String correction;
    if (call.className == 'ExcludeSemantics') {
      var excluding = truthOf(call.argument('excluding'), ifAbsent: true);
      if (excluding != Truth.yes) {
        return;
      }
      correction =
          "removing the 'ExcludeSemantics', or wrapping only the decorative "
          'parts in it';
    } else {
      var excluding = truthOf(
        call.argument('excludeSemantics'),
        ifAbsent: false,
      );
      // A Semantics that declares its own actions replaces the control
      // deliberately, which is a valid pattern.
      if (excluding != Truth.yes ||
          call.hasArgument('onTap') ||
          call.hasArgument('onLongPress')) {
        return;
      }
      correction =
          "removing 'excludeSemantics: true', or giving this Semantics the "
          "control's label and an 'onTap' action";
    }
    var hidden = findInteractive(call.argument('child'));
    // An outer Semantics with its own action stands in for the hidden
    // control, which is the purpose of excluding it.
    if (hidden == null || isReplacedBySemanticsAncestor(call.node)) {
      return;
    }
    reportAtOffset(
      call.nameOffset,
      call.nameLength,
      arguments: [call.className, hidden.className, correction],
    );
  }
}
