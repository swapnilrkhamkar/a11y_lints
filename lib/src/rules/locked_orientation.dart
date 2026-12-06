import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/guard.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports `SystemChrome.setPreferredOrientations` calls that lock the app to
/// portrait or to landscape.
///
/// WCAG 1.3.4 Orientation (level AA).
class LockedOrientation extends A11yRule {
  LockedOrientation()
    : super(
        name: 'locked_orientation',
        description:
            'Apps should work in both portrait and landscape orientation.',
      );

  static const LintCode code = LintCode(
    'locked_orientation',
    'The app is locked to {0} orientation, which blocks people whose device is '
        'mounted in the other orientation.',
    correctionMessage:
        'Try supporting both portrait and landscape. If one orientation is '
        'essential, such as for a piano app, ignore this diagnostic.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerProcessors(RuleVisitorRegistry registry, RuleContext context) {
    registry.addMethodInvocation(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final LockedOrientation rule;

  static const Set<String> _orientations = {
    'landscapeLeft',
    'landscapeRight',
    'portraitDown',
    'portraitUp',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) => guard(() {
    var method = node.methodName;
    if (method.name != 'setPreferredOrientations') {
      return;
    }
    var methodElement = method.element;
    if (declaringPackage(methodElement) != flutterPackage ||
        methodElement?.enclosingElement?.name != 'SystemChrome') {
      return;
    }
    var arguments = node.argumentList.arguments;
    if (arguments.length != 1) {
      return;
    }
    var list = arguments.first.argumentExpression.unParenthesized;
    // An empty list restores the platform default: all orientations.
    if (list is! ListLiteral || list.elements.isEmpty) {
      return;
    }
    var portrait = false;
    var landscape = false;
    for (var element in list.elements) {
      // Spreads, ifs, and variables can't be evaluated; stay silent.
      var name = element is Expression ? _orientationName(element) : null;
      if (name == null) {
        return;
      }
      if (name.startsWith('portrait')) {
        portrait = true;
      } else {
        landscape = true;
      }
    }
    if (portrait && landscape) {
      return;
    }
    rule.reportAtNode(list, arguments: [portrait ? 'portrait' : 'landscape']);
  });

  /// The name of the `DeviceOrientation` value that [expression] refers to,
  /// such as `portraitUp`, written as `DeviceOrientation.portraitUp`, as
  /// `services.DeviceOrientation.portraitUp`, or as `.portraitUp`.
  static String? _orientationName(Expression expression) {
    var value = expression.unParenthesized;
    var name = switch (value) {
      PrefixedIdentifier(:var identifier) => identifier.name,
      PropertyAccess(:var propertyName) => propertyName.name,
      DotShorthandPropertyAccess(:var propertyName) => propertyName.name,
      _ => null,
    };
    if (name == null ||
        !_orientations.contains(name) ||
        !isClassType(value.staticType, 'DeviceOrientation')) {
      return null;
    }
    return name;
  }
}
