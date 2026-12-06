import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/flutter_names.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';

/// Reports checkboxes, radio buttons and switches without an accessible label.
///
/// Text next to a control doesn't label it: screen readers announce the
/// control on its own, as only its state. The label comes from the control's
/// `semanticLabel`, where it has one, from a list tile such as
/// `CheckboxListTile`, or from an ancestor `MergeSemantics` that merges the
/// control with its text, or a labeled `Semantics`.
///
/// WCAG 4.1.2 Name, Role, Value and 1.3.1 Info and Relationships (level A).
class MissingControlLabel extends A11yRule {
  MissingControlLabel()
    : super(
        name: 'missing_control_label',
        description:
            'Checkboxes, radio buttons and switches need an accessible label.',
      );

  static const LintCode code = LintCode(
    'missing_control_label',
    'The {0} has no accessible label, so screen readers announce its state '
        "but not what it's for.",
    correctionMessage: 'Try {1}.',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(selectionControls, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    if (!call.isFlutterClassIn(selectionControls)) {
      return;
    }
    var parameter = controlLabelParameterOf(call);
    if (parameter != null && providesLabel(call.argument(parameter))) {
      return;
    }
    // A control removed from the semantics tree is reported by
    // excluded_interactive_semantics instead.
    if (isLabeledByAncestor(call.node) || isExcludedByAncestor(call.node)) {
      return;
    }
    reportAtOffset(
      call.nameOffset,
      call.nameLength,
      arguments: [call.displayName, _suggestion(call, parameter)],
    );
  }

  /// How to label the control, the most direct way first.
  static String _suggestion(WidgetCall call, String? parameter) {
    var merge =
        'wrapping the ${call.displayName} and its label text in '
        "'MergeSemantics'";
    if (parameter != null) {
      return "adding a '$parameter', or $merge";
    }
    var listTile = selectionControlListTiles[call.className];
    if (listTile != null) {
      return 'using a $listTile, or $merge';
    }
    return merge;
  }
}
