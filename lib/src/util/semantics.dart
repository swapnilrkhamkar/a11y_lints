/// Static reasoning about the semantics that widget subtrees produce.
///
/// All searches are bounded in depth and node count, so their cost stays
/// constant however large a build method is.
library;

import 'package:a11y_lints/src/util/flutter_names.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// How deep the searches look into, or out of, a widget subtree.
const int _maxDepth = 6;

/// How many widget calls a downward search visits at most.
const int _maxVisited = 64;

/// What a widget subtree contributes to the accessible label of a control.
enum LabelKind {
  /// A label is provided, or may be provided at run time.
  labeled,

  /// No label: an icon or image without one, or no content at all.
  unlabeled,

  /// The subtree is built by code the rules can't see into.
  unknown,
}

/// The result of [classifyContent].
final class ContentLabel {
  const ContentLabel(this.kind, [this.unlabeledContent]);

  /// What the content contributes.
  final LabelKind kind;

  /// The icon or image that lacks a label, when [kind] is
  /// [LabelKind.unlabeled] because of one.
  final WidgetCall? unlabeledContent;
}

const ContentLabel _labeled = ContentLabel(LabelKind.labeled);
const ContentLabel _unlabeled = ContentLabel(LabelKind.unlabeled);
const ContentLabel _unknown = ContentLabel(LabelKind.unknown);

/// Returns the label parameter of [call] if it constructs an icon or an image
/// that can carry a label, such as `semanticLabel` for `Icon`.
String? labelParameterOf(WidgetCall call) {
  if (call.isFlutter) {
    return iconLabelParameters[call.className] ??
        imageLabelParameters[call.className];
  }
  if (call.package == svgPackage && call.className == svgPictureClass) {
    return svgLabelParameter;
  }
  return null;
}

/// The label parameter of a selection control such as `Checkbox`, if it has
/// one.
String? controlLabelParameterOf(WidgetCall call) =>
    call.isFlutter ? selectionControlLabelParameters[call.className] : null;

/// Whether [call] constructs an image: Flutter's `Image` and `FadeInImage`,
/// or flutter_svg's `SvgPicture`.
bool isImage(WidgetCall call) =>
    (call.isFlutter && imageLabelParameters.containsKey(call.className)) ||
    (call.package == svgPackage && call.className == svgPictureClass);

/// Whether [call] constructs a widget that the user can activate.
bool isInteractive(WidgetCall call) {
  if (!call.isFlutter) {
    return false;
  }
  if (alwaysInteractive.contains(call.className)) {
    return true;
  }
  return gestureWidgets.contains(call.className) && hasActivationHandler(call);
}

/// Whether [call] is passed a non-null activation callback, such as `onTap`.
bool hasActivationHandler(WidgetCall call) {
  for (var name in activationHandlers) {
    var handler = call.argument(name);
    if (handler != null && handler.unParenthesized is! NullLiteral) {
      return true;
    }
  }
  return false;
}

/// Whether a `Semantics` call provides a label for its subtree.
bool semanticsProvidesLabel(WidgetCall semantics) =>
    providesLabel(semantics.argument('label')) ||
    semantics.hasArgument('attributedLabel') ||
    providesLabel(semantics.argument('tooltip'));

/// Whether a `Tooltip` call provides a label for its subtree.
bool tooltipProvidesLabel(WidgetCall tooltip) =>
    providesLabel(tooltip.argument('message')) ||
    tooltip.hasArgument('richMessage');

/// Classifies the accessible label that the widget [expression] contributes
/// as the content of a control, such as a button's `child` or `icon`.
///
/// An absent [expression] contributes no label.
ContentLabel classifyContent(Expression? expression, [int depth = 0]) {
  if (expression == null) {
    return _unlabeled;
  }
  if (depth > _maxDepth) {
    return _unknown;
  }
  var value = expression.unParenthesized;
  if (value is NullLiteral) {
    return _unlabeled;
  }
  var call = WidgetCall.of(value);
  if (call == null) {
    return _unknown;
  }

  var labelParameter = labelParameterOf(call);
  if (labelParameter != null) {
    if (isImage(call)) {
      var excluded = truthOf(
        call.argument('excludeFromSemantics'),
        ifAbsent: false,
      );
      if (excluded == Truth.yes) {
        // A decorative image contributes nothing, so the control is unlabeled.
        return ContentLabel(LabelKind.unlabeled, call);
      }
      if (excluded == Truth.unknown) {
        return _unknown;
      }
    }
    return providesLabel(call.argument(labelParameter))
        ? _labeled
        : ContentLabel(LabelKind.unlabeled, call);
  }

  if (!call.isFlutter) {
    return _unknown;
  }
  var name = call.className;
  if (textWidgets.contains(name)) {
    return _labeled;
  }
  if (name == 'Semantics') {
    if (semanticsProvidesLabel(call)) {
      return _labeled;
    }
    return classifyContent(call.argument('child'), depth + 1);
  }
  if (name == 'Tooltip') {
    if (tooltipProvidesLabel(call)) {
      return _labeled;
    }
    return classifyContent(call.argument('child'), depth + 1);
  }
  if (name == 'MergeSemantics' || transparentSingleChild.contains(name)) {
    return classifyContent(call.argument('child'), depth + 1);
  }
  return _unknown;
}

/// The widget call that [expression] is passed to, and the name of the
/// argument (`null` for a positional argument).
///
/// Looks through parentheses, conditional branches, and collection elements
/// such as those of a `children` list.
({WidgetCall call, String? argument})? enclosingWidget(Expression expression) {
  AstNode child = expression;
  for (var parent = child.parent; parent != null; parent = child.parent) {
    if (parent is ParenthesizedExpression ||
        parent is ListLiteral ||
        parent is ForElement ||
        parent is NullAwareElement) {
      child = parent;
    } else if (parent is ConditionalExpression &&
        !identical(parent.condition, child)) {
      child = parent;
    } else if (parent is IfElement && !identical(parent.expression, child)) {
      child = parent;
    } else if (parent is NamedArgument) {
      var call = WidgetCall.of(parent.parent?.parent);
      return call == null ? null : (call: call, argument: parent.name.lexeme);
    } else if (parent is ArgumentList) {
      var call = WidgetCall.of(parent.parent);
      return call == null ? null : (call: call, argument: null);
    } else {
      return null;
    }
  }
  return null;
}

/// Whether an ancestor of the widget [node] gives it an accessible label: a
/// labeled `Semantics` or `Tooltip`, or a `MergeSemantics` that merges it with
/// text.
///
/// Only looks through layout widgets that don't add semantics.
bool isLabeledByAncestor(Expression node) {
  Expression current = node;
  for (var depth = 0; depth < _maxDepth; depth++) {
    var enclosing = enclosingWidget(current);
    if (enclosing == null || !_isChildSlot(enclosing.argument)) {
      return false;
    }
    var call = enclosing.call;
    if (!call.isFlutter) {
      return false;
    }
    switch (call.className) {
      case 'Semantics':
        if (semanticsProvidesLabel(call)) {
          return true;
        }
      case 'Tooltip':
        if (tooltipProvidesLabel(call)) {
          return true;
        }
      case 'MergeSemantics':
        return containsText(call.argument('child'));
      case var name
          when !transparentSingleChild.contains(name) &&
              !transparentMultiChild.contains(name):
        return false;
    }
    current = call.node;
  }
  return false;
}

/// Whether an ancestor of the widget [node] removes it from the semantics
/// tree, making a label unnecessary.
bool isExcludedByAncestor(Expression node) {
  Expression current = node;
  for (var depth = 0; depth < _maxDepth; depth++) {
    var enclosing = enclosingWidget(current);
    if (enclosing == null || !_isChildSlot(enclosing.argument)) {
      return false;
    }
    var call = enclosing.call;
    if (!call.isFlutter) {
      return false;
    }
    switch (call.className) {
      case 'ExcludeSemantics':
        var excluding = truthOf(call.argument('excluding'), ifAbsent: true);
        if (excluding != Truth.no) {
          return true;
        }
      case 'Semantics':
        var excludesSemantics = truthOf(
          call.argument('excludeSemantics'),
          ifAbsent: false,
        );
        if (excludesSemantics != Truth.no) {
          return true;
        }
      case var name
          when !transparentSingleChild.contains(name) &&
              !transparentMultiChild.contains(name):
        return false;
    }
    current = call.node;
  }
  return false;
}

/// Whether an ancestor `Semantics` of the widget [node] declares its own
/// `onTap` or `onLongPress` action, standing in for the controls below it.
bool isReplacedBySemanticsAncestor(Expression node) {
  Expression current = node;
  for (var depth = 0; depth < _maxDepth; depth++) {
    var enclosing = enclosingWidget(current);
    if (enclosing == null || !_isChildSlot(enclosing.argument)) {
      return false;
    }
    var call = enclosing.call;
    if (!call.isFlutter) {
      return false;
    }
    if (call.className == 'Semantics') {
      if (call.hasArgument('onTap') || call.hasArgument('onLongPress')) {
        return true;
      }
    } else if (!transparentSingleChild.contains(call.className) &&
        !transparentMultiChild.contains(call.className)) {
      return false;
    }
    current = call.node;
  }
  return false;
}

/// Whether the widget [node] is the content (`child` or `icon`) of an
/// interactive widget, looking through layout widgets.
///
/// The label of such content is the control's label, which the control rules
/// check; the image rule leaves it to them to avoid double reporting.
bool isContentOfInteractive(Expression node) {
  Expression current = node;
  for (var depth = 0; depth < _maxDepth; depth++) {
    var enclosing = enclosingWidget(current);
    if (enclosing == null) {
      return false;
    }
    var call = enclosing.call;
    if (isInteractive(call)) {
      return true;
    }
    if (!call.isFlutter ||
        !_isChildSlot(enclosing.argument) ||
        !(transparentSingleChild.contains(call.className) ||
            call.className == 'Semantics' ||
            call.className == 'Tooltip' ||
            call.className == 'MergeSemantics')) {
      return false;
    }
    current = call.node;
  }
  return false;
}

/// Returns the first interactive widget at or below [root], or `null`.
///
/// Searches the `child` and `children` arguments of any widget, and the slots
/// of list tiles, which is where controls are placed.
WidgetCall? findInteractive(Expression? root) {
  var budget = _maxVisited;
  WidgetCall? visit(Expression? expression, int depth) {
    if (expression == null || depth > _maxDepth || budget-- <= 0) {
      return null;
    }
    var value = expression.unParenthesized;
    if (value is ConditionalExpression) {
      return visit(value.thenExpression, depth) ??
          visit(value.elseExpression, depth);
    }
    var call = WidgetCall.of(value);
    if (call == null) {
      return null;
    }
    if (isInteractive(call)) {
      return call;
    }
    for (var slot in _searchedSlots) {
      var argument = call.argument(slot)?.unParenthesized;
      if (argument is ListLiteral) {
        for (var element in argument.elements) {
          if (element is Expression) {
            var found = visit(element, depth + 1);
            if (found != null) {
              return found;
            }
          }
        }
      } else if (argument != null) {
        var found = visit(argument, depth + 1);
        if (found != null) {
          return found;
        }
      }
    }
    return null;
  }

  return visit(root, 0);
}

/// Whether the subtree at [root] contains a text widget or a labeled
/// `Semantics`, searching the same slots as [findInteractive].
bool containsText(Expression? root) {
  var budget = _maxVisited;
  bool visit(Expression? expression, int depth) {
    if (expression == null || depth > _maxDepth || budget-- <= 0) {
      return false;
    }
    var value = expression.unParenthesized;
    if (value is ConditionalExpression) {
      return visit(value.thenExpression, depth) &&
          visit(value.elseExpression, depth);
    }
    var call = WidgetCall.of(value);
    if (call == null) {
      return false;
    }
    if (call.isFlutter) {
      if (textWidgets.contains(call.className)) {
        return true;
      }
      if (call.className == 'Semantics' && semanticsProvidesLabel(call)) {
        return true;
      }
    }
    for (var slot in _searchedSlots) {
      var argument = call.argument(slot)?.unParenthesized;
      if (argument is ListLiteral) {
        for (var element in argument.elements) {
          if (element is Expression && visit(element, depth + 1)) {
            return true;
          }
        }
      } else if (argument != null && visit(argument, depth + 1)) {
        return true;
      }
    }
    return false;
  }

  return visit(root, 0);
}

const List<String> _searchedSlots = [
  'child',
  'children',
  'title',
  'subtitle',
  'leading',
  'trailing',
];

bool _isChildSlot(String? argument) =>
    argument == 'child' || argument == 'children';
