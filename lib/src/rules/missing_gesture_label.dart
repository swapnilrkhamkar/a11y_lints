import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';

/// Reports tappable gesture widgets that screen readers can't name: their only
/// content is an unlabeled icon or image, or they have no content to announce
/// at all, such as an empty decorated `Container`.
///
/// WCAG 4.1.2 Name, Role, Value and 1.1.1 Non-text Content (level A).
class MissingGestureLabel extends A11yMultiRule {
  MissingGestureLabel()
    : super(
        name: 'missing_gesture_label',
        description:
            'Tappable widgets built with GestureDetector, InkWell or '
            'InkResponse need an accessible label.',
      );

  /// Reported when the only content is an unlabeled icon or image.
  static const LintCode code = LintCode(
    'missing_gesture_label',
    "The {0}'s only content is an unlabeled {1}, so screen readers can't "
        'say what it does.',
    correctionMessage:
        "Try adding a '{2}' to the {1}, or wrapping the {0} in "
        "'Semantics(label: ..., button: true)'.",
    severity: DiagnosticSeverity.WARNING,
  );

  /// Reported when there is no content to announce at all.
  static const LintCode noContentCode = LintCode(
    'missing_gesture_label',
    "The {0} has no content that screen readers can announce, so they can't "
        'say what it does.',
    correctionMessage:
        "Try wrapping the {0} in 'Semantics(label: ..., button: true)', or "
        "setting 'excludeFromSemantics: true' if another control does the "
        'same thing.',
    uniqueName: 'LintCode.missing_gesture_label_no_content',
    severity: DiagnosticSeverity.WARNING,
  );

  static const Set<String> _gestures = {
    'GestureDetector',
    'InkResponse',
    'InkWell',
  };

  @override
  List<DiagnosticCode> get diagnosticCodes => const [code, noContentCode];

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_gestures, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    if (!call.isFlutterClassIn(_gestures) || !hasActivationHandler(call)) {
      return;
    }
    var content = classifyContent(call.argument('child'));
    if (content.kind != LabelKind.unlabeled || isLabeledByAncestor(call.node)) {
      return;
    }
    var unlabeled = content.unlabeledContent;
    if (unlabeled != null) {
      reportAtOffset(
        call.nameOffset,
        call.nameLength,
        diagnosticCode: code,
        arguments: [
          call.className,
          unlabeled.className,
          labelParameterOf(unlabeled) ?? 'semanticLabel',
        ],
      );
      return;
    }
    // No content at all. A gesture excluded from semantics, such as a tap
    // target that duplicates another control, needs no label.
    var excluded = truthOf(
      call.argument('excludeFromSemantics'),
      ifAbsent: false,
    );
    if (excluded == Truth.no) {
      reportAtOffset(
        call.nameOffset,
        call.nameLength,
        diagnosticCode: noContentCode,
        arguments: [call.className],
      );
    }
  }
}
