import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/guard.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports code that stops text from scaling with the user's font size
/// setting.
///
/// WCAG 1.4.4 Resize Text (level AA) asks for text that can grow to 200%.
class RestrictedTextScaling extends A11yRule {
  RestrictedTextScaling()
    : super(
        name: 'restricted_text_scaling',
        description:
            "Text must be able to scale to 200% with the user's font size "
            'setting.',
      );

  static const LintCode code = LintCode(
    'restricted_text_scaling',
    "{0} keeps text from growing to 200% when the user's font size setting "
        'asks for it.',
    correctionMessage: 'Try {1}.',
    severity: DiagnosticSeverity.WARNING,
  );

  /// The text scale that WCAG 1.4.4 requires text to reach.
  static const double requiredScale = 2.0;

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    var visitor = _Visitor(this);
    registry
      ..addDotShorthandConstructorInvocation(this, visitor)
      ..addDotShorthandPropertyAccess(this, visitor)
      ..addInstanceCreationExpression(this, visitor)
      ..addMethodInvocation(this, visitor)
      ..addPrefixedIdentifier(this, visitor)
      ..addPropertyAccess(this, visitor);
  }
}

const String _removeOverride =
    "removing the override so that text follows the user's setting, and "
    'testing layouts at 200% text size';

const String _raiseMaximum =
    "raising 'maxScaleFactor' to at least 2.0, and testing layouts at 200% "
    'text size';

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final RestrictedTextScaling rule;

  static const Set<String> _textScaler = {'TextScaler'};

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) => guard(() => _checkLinear(node));

  @override
  void visitDotShorthandPropertyAccess(DotShorthandPropertyAccess node) =>
      guard(() => _checkNoScaling(node, node.propertyName));

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) =>
      guard(() => _checkLinear(node));

  @override
  void visitMethodInvocation(MethodInvocation node) =>
      guard(() => _checkMethod(node));

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) =>
      guard(() => _checkNoScaling(node, node.identifier));

  @override
  void visitPropertyAccess(PropertyAccess node) =>
      guard(() => _checkNoScaling(node, node.propertyName));

  /// `textScaler: TextScaler.noScaling`.
  void _checkNoScaling(Expression node, SimpleIdentifier name) {
    if (name.name != 'noScaling' ||
        !isClassType(node.staticType, 'TextScaler') ||
        !isNamedArgumentValue(node)) {
      return;
    }
    rule.reportAtNode(
      node,
      arguments: ["'TextScaler.noScaling'", _removeOverride],
    );
  }

  /// `textScaler: TextScaler.linear(1.0)`: a fixed scale that ignores the
  /// user's setting, whatever its value.
  void _checkLinear(Expression node) {
    var call = WidgetCall.of(node, _textScaler);
    if (call == null || !call.isFlutter || call.constructorName != 'linear') {
      return;
    }
    var arguments = call.argumentList.arguments;
    if (arguments.length != 1) {
      return;
    }
    var factor = arguments.first.argumentExpression;
    if (numericValue(factor) == null || !isNamedArgumentValue(node)) {
      return;
    }
    rule.reportAtNode(
      node,
      arguments: [
        "A fixed 'TextScaler.linear(${factor.toSource()})'",
        _removeOverride,
      ],
    );
  }

  void _checkMethod(MethodInvocation node) {
    var method = node.methodName;
    switch (method.name) {
      case 'clamp':
        // textScaler.clamp(maxScaleFactor: 1.3)
        if (_isFlutterMember(method, 'TextScaler')) {
          _checkMaximum(node.argumentList);
        }
      case 'withClampedTextScaling':
        // MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, ...)
        if (_isFlutterMember(method, 'MediaQuery')) {
          _checkMaximum(node.argumentList);
        }
      case 'withNoTextScaling':
        if (_isFlutterMember(method, 'MediaQuery')) {
          var start = node.target?.offset ?? method.offset;
          rule.reportAtOffset(
            start,
            method.end - start,
            arguments: ["'MediaQuery.withNoTextScaling'", _removeOverride],
          );
        }
    }
  }

  void _checkMaximum(ArgumentList arguments) {
    for (var argument in arguments.arguments) {
      if (argument is NamedArgument &&
          argument.name.lexeme == 'maxScaleFactor') {
        var value = argument.argumentExpression;
        var maximum = numericValue(value);
        if (maximum != null && maximum < RestrictedTextScaling.requiredScale) {
          rule.reportAtNode(
            argument,
            arguments: [
              "Limiting 'maxScaleFactor' to ${value.toSource()}",
              _raiseMaximum,
            ],
          );
        }
        return;
      }
    }
  }

  /// Whether [name] refers to a member of the Flutter class [className].
  static bool _isFlutterMember(SimpleIdentifier name, String className) {
    var element = name.element;
    return declaringPackage(element) == flutterPackage &&
        element?.enclosingElement?.name == className;
  }
}
