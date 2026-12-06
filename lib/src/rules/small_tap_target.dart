import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/tap_targets.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';

/// Reports layout widgets that force an interactive child below the minimum
/// tap target size: 48×48, or 44×44 for Cupertino widgets.
///
/// WCAG 2.5.8 Target Size (Minimum) (level AA) and the Android and Apple
/// platform guidelines.
class SmallTapTarget extends A11yRule {
  SmallTapTarget()
    : super(
        name: 'small_tap_target',
        description:
            'Tap targets should be at least 48×48 logical pixels (44×44 for '
            'Cupertino widgets).',
      );

  static const LintCode code = LintCode(
    'small_tap_target',
    'This {0} limits the {1} to {2}, which is smaller than the {3}×{3} '
        'minimum tap target.',
    correctionMessage:
        'Try making it at least {3} logical pixels in each direction, or '
        'removing the size constraint.',
  );

  static const Set<String> _wrappers = {
    'ConstrainedBox',
    'Container',
    'SizedBox',
  };

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    WidgetCallVisitor(_wrappers, _check).register(registry, this);
  }

  void _check(WidgetCall call) {
    var limit = analyzeTapTarget(call);
    if (limit == null) {
      return;
    }
    reportAtOffset(
      call.nameOffset,
      call.nameLength,
      arguments: [
        call.displayName,
        limit.target.className,
        limit.describeSize(),
        formatNumber(limit.minimum),
      ],
    );
  }
}
