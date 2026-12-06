/// Quick fixes that add, improve or replace accessible labels.
library;

import 'package:a11y_lints/src/fixes/fix_base.dart';
import 'package:a11y_lints/src/util/roles.dart';
import 'package:a11y_lints/src/util/semantics.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

const String _describeAction = 'Describe the action';
const String _describeImage = 'Describe the image';
const String _describeOption = 'Describe the option';

/// Adds a `tooltip` to an `IconButton` or a `FloatingActionButton`.
class AddTooltip extends A11yFix {
  AddTooltip({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.addTooltip',
    DartFixKindPriority.standard + 1,
    "Add a 'tooltip'",
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var call = diagnosedCall();
    if (call == null ||
        !call.isFlutterClassIn(const {'IconButton', 'FloatingActionButton'})) {
      return null;
    }
    // Replace `tooltip: null` or `tooltip: ''` rather than adding another.
    var existing = call.namedArgument('tooltip');
    return [
      if (existing != null)
        planArgumentReplacement(
          existing,
          name: 'tooltip',
          placeholder: _describeAction,
        )
      else
        insertArgument(
          call.argumentList,
          name: 'tooltip',
          placeholder: _describeAction,
        ),
    ];
  }
}

/// Adds a semantic label to an image or a checkbox, or to the icon or image
/// that is the only content of a button or a gesture widget.
class AddSemanticLabel extends A11yFix {
  AddSemanticLabel({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.addSemanticLabel',
    DartFixKindPriority.standard,
    'Add a semantic label',
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var call = diagnosedCall();
    if (call == null) {
      return null;
    }
    var target = call;
    var placeholder = _describeImage;
    if (controlLabelParameterOf(call) != null) {
      // A selection control that takes a label, such as a checkbox.
      placeholder = _describeOption;
    } else if (labelParameterOf(call) == null) {
      // A button or gesture widget: label its unlabeled content.
      var content = classifyContent(
        call.argument('child') ?? call.argument('icon'),
      );
      var unlabeled = content.unlabeledContent;
      if (unlabeled == null) {
        return null;
      }
      target = unlabeled;
      placeholder = _describeAction;
    }
    var parameter = labelParameterOf(target) ?? controlLabelParameterOf(target);
    if (parameter == null) {
      return null;
    }
    // Replace an empty label, or an 'excludeFromSemantics: true' that would
    // hide the new label, rather than adding a conflicting argument.
    var existing =
        target.namedArgument(parameter) ??
        target.namedArgument('excludeFromSemantics');
    return [
      if (existing != null)
        planArgumentReplacement(
          existing,
          name: parameter,
          placeholder: placeholder,
        )
      else
        insertArgument(
          target.argumentList,
          name: parameter,
          placeholder: placeholder,
        ),
    ];
  }
}

/// Marks an image as decorative with `excludeFromSemantics: true`.
class MarkImageDecorative extends A11yFix {
  MarkImageDecorative({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.markImageDecorative',
    DartFixKindPriority.standard - 1,
    "Mark the image as decorative with 'excludeFromSemantics: true'",
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var call = diagnosedCall();
    if (call == null || !isImage(call)) {
      return null;
    }
    var excluded = call.namedArgument('excludeFromSemantics');
    if (excluded != null) {
      // `excludeFromSemantics: false`.
      return [Replace(range.node(excluded.argumentExpression), 'true')];
    }
    var parameter = labelParameterOf(call);
    var emptyLabel = parameter == null ? null : call.namedArgument(parameter);
    return [
      if (emptyLabel != null)
        planArgumentReplacement(
          emptyLabel,
          name: 'excludeFromSemantics',
          value: 'true',
        )
      else
        insertArgument(
          call.argumentList,
          name: 'excludeFromSemantics',
          value: 'true',
        ),
    ];
  }
}

/// Turns `hintText` into `labelText`, or `hint` into `label`.
class ConvertHintToLabel extends A11yFix {
  ConvertHintToLabel({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.convertHintToLabel',
    DartFixKindPriority.standard,
    'Use the hint as a persistent label',
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var argument = node.thisOrAncestorOfType<NamedArgument>();
    if (argument == null) {
      return null;
    }
    var replacement = switch (argument.name.lexeme) {
      'hintText' => 'labelText',
      'hint' => 'label',
      _ => null,
    };
    if (replacement == null) {
      return null;
    }
    return [Replace(range.token(argument.name), replacement)];
  }
}

/// Removes the redundant role from a label, turning "Close button" into
/// "Close".
class RemoveRedundantRole extends A11yFix {
  RemoveRedundantRole({required super.context});

  static const FixKind _kind = FixKind(
    'a11y_lints.fix.removeRedundantRole',
    DartFixKindPriority.standard,
    'Remove the role from the label',
  );

  @override
  FixKind get fixKind => _kind;

  @override
  List<PlannedEdit>? planEdits() {
    var literal = node;
    if (literal is! SimpleStringLiteral) {
      return null;
    }
    var enclosing = enclosingWidget(literal);
    var argument = enclosing?.argument;
    if (enclosing == null || argument == null) {
      return null;
    }
    var role = roleOfLabel(enclosing.call, argument);
    if (role == null) {
      return null;
    }
    var start = literal.contentsOffset;
    var end = literal.contentsEnd;
    var cleaned = removeRoleWord(
      unitResult.content.substring(start, end),
      role,
    );
    if (cleaned == null) {
      return null;
    }
    return [Replace(SourceRange(start, end - start), cleaned)];
  }
}
