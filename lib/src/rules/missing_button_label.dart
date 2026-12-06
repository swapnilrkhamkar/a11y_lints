import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';

/// Reports icon-only buttons that have no accessible label.
///
/// WCAG 1.1.1 Non-text Content and 4.1.2 Name, Role, Value (level A).
class MissingButtonLabel extends A11yRule {
  MissingButtonLabel()
    : super(
        name: 'missing_button_label',
        description:
            'Icon-only buttons need an accessible label, such as a tooltip.',
      );

  static const LintCode code = LintCode(
    'missing_button_label',
    'The {0} has no accessible label, so screen readers announce it only as '
        "'button'.",
    correctionMessage: 'Try {1}.',
    severity: DiagnosticSeverity.WARNING,
  );

  static const Set<String> _buttons = {
    'CupertinoButton',
    'ElevatedButton',
    'FilledButton',
    'FloatingActionButton',
    'IconButton',
    'MaterialButton',
    'OutlinedButton',
    'RawMaterialButton',
    'TextButton',
  };

  /// Constructors whose content is a `child` rather than an `icon` plus a
  /// `label`, such as `FilledButton.tonal` but not `FilledButton.icon`.
  static const Set<String?> _childConstructors = {
    null,
    'filled',
    'tinted',
    'tonal',
  };

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_buttons, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    if (!call.isFlutter) {
      return;
    }
    String correction;
    switch (call.className) {
      case 'IconButton':
        if (providesLabel(call.argument('tooltip'))) {
          return;
        }
        // An icon button has no text; unless its icon is labeled, only a
        // tooltip can name it.
        var icon = classifyContent(call.argument('icon'));
        if (icon.kind == LabelKind.labeled) {
          return;
        }
        correction =
            "adding a 'tooltip', which screen readers announce and which "
            'appears on long press';
      case 'FloatingActionButton':
        if (call.constructorName == 'extended' ||
            providesLabel(call.argument('tooltip'))) {
          return;
        }
        if (classifyContent(call.argument('child')).kind !=
            LabelKind.unlabeled) {
          return;
        }
        correction =
            "adding a 'tooltip', which screen readers announce and which "
            'appears on long press';
      default:
        if (!_childConstructors.contains(call.constructorName)) {
          return;
        }
        var content = classifyContent(call.argument('child'));
        if (content.kind != LabelKind.unlabeled) {
          return;
        }
        var unlabeled = content.unlabeledContent;
        var parameter = unlabeled == null ? null : labelParameterOf(unlabeled);
        correction = unlabeled == null || parameter == null
            ? 'giving it a text child'
            : "adding a '$parameter' to its ${unlabeled.className}";
    }
    if (isLabeledByAncestor(call.node)) {
      return;
    }
    reportAtOffset(
      call.nameOffset,
      call.nameLength,
      arguments: [call.displayName, correction],
    );
  }
}
