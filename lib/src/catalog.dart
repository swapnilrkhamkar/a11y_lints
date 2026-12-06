/// The single source of truth for what this plugin registers.
///
/// Adding a rule means adding one entry here; tests check that every entry has
/// documentation, a README row and consistent names.
library;

import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/fixes/semantics_fixes.dart';
import 'package:a11y_lints/src/fixes/sizing_fixes.dart';
import 'package:a11y_lints/src/rules/excluded_interactive_semantics.dart';
import 'package:a11y_lints/src/rules/hint_text_without_label.dart';
import 'package:a11y_lints/src/rules/locked_orientation.dart';
import 'package:a11y_lints/src/rules/missing_button_label.dart';
import 'package:a11y_lints/src/rules/missing_control_label.dart';
import 'package:a11y_lints/src/rules/missing_gesture_label.dart';
import 'package:a11y_lints/src/rules/missing_image_label.dart';
import 'package:a11y_lints/src/rules/redundant_semantic_role.dart';
import 'package:a11y_lints/src/rules/restricted_text_scaling.dart';
import 'package:a11y_lints/src/rules/shrink_wrapped_tap_target.dart';
import 'package:a11y_lints/src/rules/small_tap_target.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';

/// Creates a quick fix for one occurrence of a diagnostic.
typedef FixGenerator = ResolvedCorrectionProducer Function({
  required CorrectionProducerContext context,
});

/// A rule, whether it is on by default, and its quick fixes.
final class RuleEntry {
  const RuleEntry(
    this.create, {
    required this.enabledByDefault,
    this.fixes = const [],
  });

  /// Creates the rule.
  final AbstractAnalysisRule Function() create;

  /// Whether the rule is registered as a warning, which is enabled by default,
  /// rather than as a lint, which users opt into.
  ///
  /// Rules that are on by default report failures of WCAG level A or AA that
  /// the code shows with certainty. Opt-in rules depend on design intent.
  final bool enabledByDefault;

  /// The quick fixes offered for the rule's diagnostics, most useful first.
  final List<FixGenerator> fixes;
}

/// Every rule of this plugin.
const List<RuleEntry> ruleCatalog = [
  // On by default.
  RuleEntry(
    MissingButtonLabel.new,
    enabledByDefault: true,
    fixes: [AddTooltip.new, AddSemanticLabel.new],
  ),
  RuleEntry(
    MissingImageLabel.new,
    enabledByDefault: true,
    fixes: [AddSemanticLabel.new, MarkImageDecorative.new],
  ),
  RuleEntry(
    MissingGestureLabel.new,
    enabledByDefault: true,
    fixes: [AddSemanticLabel.new],
  ),
  RuleEntry(
    MissingControlLabel.new,
    enabledByDefault: true,
    fixes: [AddSemanticLabel.new],
  ),
  RuleEntry(
    ExcludedInteractiveSemantics.new,
    enabledByDefault: true,
    fixes: [RemoveExcludeSemantics.new, RemoveExcludeSemanticsArgument.new],
  ),
  RuleEntry(
    RestrictedTextScaling.new,
    enabledByDefault: true,
    fixes: [RaiseMaxScaleFactor.new],
  ),
  // Opt-in.
  RuleEntry(
    HintTextWithoutLabel.new,
    enabledByDefault: false,
    fixes: [ConvertHintToLabel.new],
  ),
  RuleEntry(LockedOrientation.new, enabledByDefault: false),
  RuleEntry(
    SmallTapTarget.new,
    enabledByDefault: false,
    fixes: [IncreaseTapTarget.new],
  ),
  RuleEntry(
    ShrinkWrappedTapTarget.new,
    enabledByDefault: false,
    fixes: [UsePaddedTapTarget.new],
  ),
  RuleEntry(
    RedundantSemanticRole.new,
    enabledByDefault: false,
    fixes: [RemoveRedundantRole.new],
  ),
];
