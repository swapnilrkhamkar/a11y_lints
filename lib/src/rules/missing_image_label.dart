import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/flutter_names.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';

/// Reports images that are neither labeled nor marked as decorative.
///
/// Flutter exposes such an image to screen readers as an image with an empty
/// label. WCAG 1.1.1 Non-text Content (level A).
class MissingImageLabel extends A11yRule {
  MissingImageLabel()
    : super(
        name: 'missing_image_label',
        description:
            'Images need a semantic label, or must be marked as decorative.',
      );

  static const LintCode code = LintCode(
    'missing_image_label',
    "The {0} has no '{1}', so screen readers announce it as an unlabeled "
        'image.',
    correctionMessage:
        "Try adding a '{1}' that describes the image, or "
        "'excludeFromSemantics: true' if it is decorative.",
    severity: DiagnosticSeverity.WARNING,
  );

  static final Set<String> _images = {
    ...imageLabelParameters.keys,
    svgPictureClass,
  };

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_images, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    if (!isImage(call)) {
      return;
    }
    var excluded = truthOf(
      call.argument('excludeFromSemantics'),
      ifAbsent: false,
    );
    if (excluded != Truth.no) {
      return;
    }
    var parameter = labelParameterOf(call);
    if (parameter == null || providesLabel(call.argument(parameter))) {
      return;
    }
    // The label of a button's or a gesture's icon is the control's label,
    // which missing_button_label and missing_gesture_label check.
    if (isContentOfInteractive(call.node) ||
        isLabeledByAncestor(call.node) ||
        isExcludedByAncestor(call.node)) {
      return;
    }
    reportAtOffset(
      call.nameOffset,
      call.nameLength,
      arguments: [call.displayName, parameter],
    );
  }
}
