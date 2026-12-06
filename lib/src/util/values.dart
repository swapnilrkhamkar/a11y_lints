/// Reading statically known values from expressions.
///
/// Every helper distinguishes "known" from "unknown". Rules only report what
/// they can prove from the source; an expression whose value is only known at
/// run time is given the benefit of the doubt.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/constant/value.dart';

/// Whether a boolean argument is statically known to be true or false.
enum Truth {
  /// Known to be `true`.
  yes,

  /// Known to be `false`.
  no,

  /// Only known at run time.
  unknown,
}

/// Returns whether the boolean [expression] is known to be true.
///
/// An absent argument (a `null` [expression]) has the parameter's default
/// value, [ifAbsent].
Truth truthOf(Expression? expression, {required bool ifAbsent}) {
  if (expression == null) {
    return ifAbsent ? Truth.yes : Truth.no;
  }
  var value = expression.unParenthesized;
  if (value is BooleanLiteral) {
    return value.value ? Truth.yes : Truth.no;
  }
  if (value is NullLiteral) {
    // Passing null for a nullable bool parameter means "use the default".
    return ifAbsent ? Truth.yes : Truth.no;
  }
  return switch (_constantValue(value)?.toBoolValue()) {
    true => Truth.yes,
    false => Truth.no,
    null => Truth.unknown,
  };
}

/// Returns the numeric value of [expression] if it is a compile-time
/// constant, such as `48`, `40.0` or a `const` variable, and `null` otherwise.
double? numericValue(Expression? expression) {
  if (expression == null) {
    return null;
  }
  var value = expression.unParenthesized;
  if (value is IntegerLiteral) {
    return value.value?.toDouble();
  }
  if (value is DoubleLiteral) {
    return value.value;
  }
  var constant = _constantValue(value);
  if (constant == null) {
    return null;
  }
  return constant.toDoubleValue() ?? constant.toIntValue()?.toDouble();
}

/// Returns the string value of [expression] if it is a compile-time constant,
/// and `null` otherwise.
String? stringValue(Expression? expression) {
  if (expression == null) {
    return null;
  }
  var value = expression.unParenthesized;
  if (value is StringLiteral) {
    return value.stringValue;
  }
  return _constantValue(value)?.toStringValue();
}

/// Whether [expression], passed for a label parameter, provides a label.
///
/// A missing argument, `null`, and a blank string provide no label. Any other
/// expression is assumed to provide one, since its value is computed at run
/// time.
bool providesLabel(Expression? expression) {
  if (expression == null) {
    return false;
  }
  var value = expression.unParenthesized;
  if (value is NullLiteral) {
    return false;
  }
  if (value is StringLiteral) {
    var text = value.stringValue;
    // An interpolated string has no static value; assume it isn't blank.
    return text == null || text.trim().isNotEmpty;
  }
  if (value is SimpleIdentifier || value is PrefixedIdentifier) {
    var constant = _constantValue(value);
    if (constant != null && constant.isNull) {
      return false;
    }
    var text = constant?.toStringValue();
    if (text != null) {
      return text.trim().isNotEmpty;
    }
  }
  return true;
}

/// Whether [expression] is passed as the value of a named argument, looking
/// through parentheses and the branches of conditional expressions.
///
/// Rules use this to tell configuration (`textScaler: TextScaler.noScaling`)
/// apart from comparisons and switch cases, which are not findings.
bool isNamedArgumentValue(Expression expression) {
  AstNode child = expression;
  for (var parent = child.parent; parent != null; parent = child.parent) {
    if (parent is ParenthesizedExpression) {
      child = parent;
    } else if (parent is ConditionalExpression &&
        !identical(parent.condition, child)) {
      child = parent;
    } else {
      return parent is NamedArgument;
    }
  }
  return false;
}

/// The constant value of [expression], if it has one.
///
/// Constant evaluation is cheap for literals and constant variables, and the
/// analyzer caches it, so it is safe to call on the hot path.
DartObject? _constantValue(Expression expression) =>
    expression.computeConstantValue()?.value;
