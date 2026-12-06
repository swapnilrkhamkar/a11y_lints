/// Static analysis of the size that layout widgets impose on tap targets.
library;

import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// The minimum tap target size of Material and most widgets, in logical
/// pixels (Flutter's `kMinInteractiveDimension`, Android's 48dp).
const double materialMinimumTapTarget = 48;

/// The minimum tap target size of Cupertino widgets, in logical pixels
/// (Flutter's `kMinInteractiveDimensionCupertino`, Apple's 44pt).
const double cupertinoMinimumTapTarget = 44;

/// A layout widget that forces an interactive widget below the minimum tap
/// target size.
final class TapTargetLimit {
  TapTargetLimit._({
    required this.target,
    required this.minimum,
    required this.width,
    required this.height,
    required this.raisableValues,
  });

  /// The interactive widget that is constrained.
  final WidgetCall target;

  /// The minimum tap target size for [target].
  final double minimum;

  /// The width that the layout widget imposes, if it constrains the width.
  final double? width;

  /// The height that the layout widget imposes, if it constrains the height.
  final double? height;

  /// The numeric literals that set a too-small size and that a quick fix can
  /// raise to [minimum].
  final List<Literal> raisableValues;

  /// Describes the imposed size for a message, such as `32×32` or
  /// `a height of 32`.
  String describeSize() {
    var width = this.width;
    var height = this.height;
    if (width != null && height != null) {
      return '${_format(width)}×${_format(height)}';
    }
    if (height != null) {
      return 'a height of ${_format(height)}';
    }
    return 'a width of ${_format(width ?? 0)}';
  }

  static String _format(double value) => value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();
}

/// Single-child widgets that pass their size constraints on to their child.
const Set<String> _passThrough = {
  'Align',
  'Center',
  'Ink',
  'Material',
  'MergeSemantics',
  'Opacity',
  'Padding',
  'Semantics',
  'Tooltip',
};

/// Returns the limit that [wrapper] imposes on an interactive child, or `null`
/// if it doesn't force one below the minimum tap target size.
///
/// Recognizes `SizedBox`, `SizedBox.square`, `SizedBox.shrink`, `Container`
/// with a width, a height or constraints, and `ConstrainedBox`, when their
/// sizes are compile-time constants.
TapTargetLimit? analyzeTapTarget(WidgetCall wrapper) {
  if (!wrapper.isFlutter) {
    return null;
  }
  double? width;
  double? height;
  var sizeArguments = <Expression>[];
  switch ((wrapper.className, wrapper.constructorName)) {
    case ('SizedBox', null):
      (width, height) = _readSize(wrapper, 'width', 'height', sizeArguments);
    case ('Container', null):
      (width, height) = _readSize(wrapper, 'width', 'height', sizeArguments);
      if (width == null && height == null) {
        (width, height) = _constraintsSize(wrapper.argument('constraints'));
      }
    case ('SizedBox', 'square'):
      var dimension = wrapper.argument('dimension');
      width = height = numericValue(dimension);
      if (dimension != null) {
        sizeArguments.add(dimension);
      }
    case ('SizedBox', 'shrink'):
      width = height = 0;
    case ('ConstrainedBox', null):
      (width, height) = _constraintsSize(wrapper.argument('constraints'));
    default:
      return null;
  }
  if (width == null && height == null) {
    return null;
  }
  var target = _interactiveChild(wrapper.argument('child'));
  if (target == null) {
    return null;
  }
  var minimum = target.className.startsWith('Cupertino')
      ? cupertinoMinimumTapTarget
      : materialMinimumTapTarget;
  var tooNarrow = width != null && width < minimum;
  var tooShort = height != null && height < minimum;
  if (!tooNarrow && !tooShort) {
    return null;
  }
  return TapTargetLimit._(
    target: target,
    minimum: minimum,
    width: width,
    height: height,
    raisableValues: [
      for (var argument in sizeArguments)
        if (argument.unParenthesized case Literal literal
            when (literal is IntegerLiteral || literal is DoubleLiteral) &&
                (numericValue(literal) ?? minimum) < minimum)
          literal,
    ],
  );
}

/// Reads the [widthName] and [heightName] arguments of [call], recording the
/// arguments that are passed in [arguments].
(double?, double?) _readSize(
  WidgetCall call,
  String widthName,
  String heightName,
  List<Expression> arguments,
) {
  var width = call.argument(widthName);
  var height = call.argument(heightName);
  if (width != null) {
    arguments.add(width);
  }
  if (height != null) {
    arguments.add(height);
  }
  return (_finite(numericValue(width)), _finite(numericValue(height)));
}

/// The largest size that the `BoxConstraints` [expression] allows.
(double?, double?) _constraintsSize(Expression? expression) {
  var call = WidgetCall.of(expression?.unParenthesized, const {
    'BoxConstraints',
  });
  if (call == null || !call.isFlutter) {
    return (null, null);
  }
  return switch (call.constructorName) {
    null => (
      _finite(numericValue(call.argument('maxWidth'))),
      _finite(numericValue(call.argument('maxHeight'))),
    ),
    'tightFor' => (
      _finite(numericValue(call.argument('width'))),
      _finite(numericValue(call.argument('height'))),
    ),
    _ => (null, null),
  };
}

double? _finite(double? value) =>
    value != null && value.isFinite ? value : null;

/// The interactive widget that [expression] builds, looking through widgets
/// that pass their constraints on, or `null`.
WidgetCall? _interactiveChild(Expression? expression, [int depth = 0]) {
  if (expression == null || depth > 4) {
    return null;
  }
  var call = WidgetCall.of(expression.unParenthesized);
  if (call == null) {
    return null;
  }
  if (isInteractive(call)) {
    return call;
  }
  if (call.isFlutterClassIn(_passThrough)) {
    return _interactiveChild(call.argument('child'), depth + 1);
  }
  return null;
}
