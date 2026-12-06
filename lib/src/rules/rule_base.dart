/// Shared infrastructure for this plugin's rules.
library;

import 'package:a11y_lints/src/util/guard.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// The base class of this plugin's rules.
///
/// Skips test code: widget tests build controls to exercise them, and
/// reporting there would be noise.
abstract class A11yRule extends AnalysisRule {
  A11yRule({required super.name, required super.description});

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (context.isInTestDirectory) {
      return;
    }
    registerProcessors(registry, context);
  }

  /// Registers the node processors of this rule for non-test code.
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context);
}

/// The base class of this plugin's rules that report more than one message.
///
/// Each message has its own code; all of them share the rule's name, so one
/// setting or `// ignore:` comment covers them. Like [A11yRule], skips test
/// code.
abstract class A11yMultiRule extends MultiAnalysisRule {
  A11yMultiRule({required super.name, required super.description});

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (context.isInTestDirectory) {
      return;
    }
    registerProcessors(registry, context);
  }

  /// Registers the node processors of this rule for non-test code.
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context);
}

/// A visitor that calls [onCall] for each constructor call of a class named in
/// [classNames], including dot shorthands such as `.new(...)`.
///
/// Each call is guarded, so a bug in one rule can't stop the analysis of a
/// file for the others.
final class WidgetCallVisitor extends SimpleAstVisitor<void> {
  WidgetCallVisitor(this.classNames, this.onCall);

  /// The class names to look for. Matching by name is a cheap first filter;
  /// [onCall] checks the declaring package.
  final Set<String> classNames;

  /// Called for each matching constructor call.
  final void Function(WidgetCall call) onCall;

  /// Registers this visitor in [registry] on behalf of [rule].
  void register(RuleVisitorRegistry registry, AbstractAnalysisRule rule) {
    registry
      ..addInstanceCreationExpression(rule, this)
      ..addDotShorthandConstructorInvocation(rule, this);
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) => _visit(node);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) =>
      _visit(node);

  void _visit(Expression node) {
    guard(() {
      var call = WidgetCall.of(node, classNames);
      if (call != null) {
        onCall(call);
      }
    });
  }
}

/// Formats a size for a message: `48` rather than `48.0`, but `40.5` as is.
String formatNumber(double value) =>
    value.isFinite && value == value.truncateToDouble()
    ? value.toInt().toString()
    : value.toString();
